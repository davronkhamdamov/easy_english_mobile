import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../domain/entities/speaking_evaluation.dart';
import '../../domain/entities/speaking_prompt.dart';
import '../../domain/usecases/evaluate_speaking.dart';
import '../../domain/usecases/fetch_speaking_prompts.dart';
import '../../domain/usecases/transcribe_speaking_audio.dart';
import '../state/speaking_state.dart';

class SpeakingProvider extends ChangeNotifier {
  final FetchSpeakingPrompts _fetchSpeakingPrompts;
  final TranscribeSpeakingAudio _transcribeSpeakingAudio;
  final EvaluateSpeaking _evaluateSpeaking;
  final AudioRecorder _audioRecorder;
  SpeakingState _state = const SpeakingState();
  Timer? _timer;
  bool _disposed = false;
  bool _startingRecording = false;
  bool _stoppingRecording = false;
  int _practiceGeneration = 0;
  int _loadGeneration = 0;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  SpeakingProvider({
    required FetchSpeakingPrompts fetchSpeakingPrompts,
    required TranscribeSpeakingAudio transcribeSpeakingAudio,
    required EvaluateSpeaking evaluateSpeaking,
    AudioRecorder? audioRecorder,
  }) : _fetchSpeakingPrompts = fetchSpeakingPrompts,
       _transcribeSpeakingAudio = transcribeSpeakingAudio,
       _evaluateSpeaking = evaluateSpeaking,
       _audioRecorder = audioRecorder ?? AudioRecorder();

  SpeakingState get state => _state;
  List<SpeakingPrompt> get prompts => _state.prompts;
  bool get isLoading => _state.isLoading;
  String? get errorMessage => _state.errorMessage;

  @override
  void dispose() {
    _disposed = true;
    _practiceGeneration++;
    _timer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> loadPrompts({int? part}) async {
    final generation = ++_loadGeneration;
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();
    try {
      final fetched = await _fetchSpeakingPrompts(part: part);
      if (_disposed || generation != _loadGeneration) return;
      final targetPart = part ?? _state.selectedPart;
      final matchingPrompts = fetched.where((prompt) => prompt.part == targetPart);
      final current = matchingPrompts.isEmpty ? null : matchingPrompts.first;
      _state = _state.copyWith(
        isLoading: false,
        prompts: fetched,
        currentPrompt: current,
        clearCurrentPrompt: current == null,
        clearError: true,
      );
    } catch (e) {
      if (_disposed || generation != _loadGeneration) return;
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Could not load speaking topics. Please try again.',
      );
    }
    notifyListeners();
  }

  void useExamPrompt(SpeakingPrompt prompt) {
    final prompts = [
      ..._state.prompts.where((item) => item.id != prompt.id),
      prompt,
    ];
    _state = _state.copyWith(
      selectedPart: prompt.part,
      prompts: prompts,
      currentPrompt: prompt,
      clearError: true,
    );
    notifyListeners();
  }

  void useExamPrompts(List<SpeakingPrompt> examPrompts) {
    if (examPrompts.isEmpty) return;
    final promptsByPart = {for (final prompt in examPrompts) prompt.part: prompt};
    final prompts = [
      ..._state.prompts.where((prompt) => !promptsByPart.containsKey(prompt.part)),
      ...promptsByPart.values,
    ];
    final selectedPart = promptsByPart.containsKey(_state.selectedPart)
        ? _state.selectedPart
        : promptsByPart.keys.first;
    _state = _state.copyWith(
      selectedPart: selectedPart,
      prompts: prompts,
      currentPrompt: promptsByPart[selectedPart],
      clearError: true,
    );
    notifyListeners();
  }

  Future<void> switchPart(int part) async {
    if (_startingRecording || _stoppingRecording) return;
    _practiceGeneration++;
    _timer?.cancel();
    if (_state.practiceState == PracticeState.recording) {
      try {
        await _audioRecorder.stop();
      } catch (_) {
        // Reset the practice even if the recorder has already stopped.
      }
      if (_disposed) return;
    }
    final prompt = _state.prompts.cast<SpeakingPrompt?>().firstWhere(
      (p) => p?.part == part,
      orElse: () => null,
    );
    _state = _state.copyWith(
      selectedPart: part,
      currentPrompt: prompt,
      clearCurrentPrompt: prompt == null,
      practiceState: PracticeState.idle,
      recordingDuration: 0,
      prepDuration: 0,
      clearAudio: true,
      clearEvaluation: true,
      transcript: '',
      isEvaluating: false,
      isTranscribing: false,
      clearError: true,
    );
    notifyListeners();
    if (prompt == null) await loadPrompts(part: part);
  }

  void startPreparation() {
    if (_disposed || _state.currentPrompt == null || _startingRecording) return;
    final prepSecs = _state.currentPrompt?.prepTimeSeconds ?? 60;
    _state = _state.copyWith(
      practiceState: PracticeState.preparing,
      prepDuration: prepSecs > 0 ? prepSecs : 60,
    );
    notifyListeners();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_state.prepDuration <= 1) {
        t.cancel();
        startRecording();
      } else {
        _state = _state.copyWith(prepDuration: _state.prepDuration - 1);
        notifyListeners();
      }
    });
  }

  Future<void> startRecording() async {
    if (_disposed || _startingRecording || _stoppingRecording ||
        _state.practiceState == PracticeState.recording || _state.currentPrompt == null) {
      return;
    }
    _startingRecording = true;
    final generation = ++_practiceGeneration;
    _timer?.cancel();
    _state = _state.copyWith(
      practiceState: PracticeState.recording,
      recordingDuration: 0,
      clearAudio: true,
      clearEvaluation: true,
      transcript: '',
    );
    notifyListeners();
    try {
      if (!await _audioRecorder.hasPermission()) {
        if (_disposed) return;
        _state = _state.copyWith(practiceState: PracticeState.idle,
          errorMessage: 'Allow microphone access in your device settings to record your answer.');
        notifyListeners();
        return;
      }
      if (_disposed || generation != _practiceGeneration) return;
      {
        final tempDir = await getTemporaryDirectory();
        if (_disposed || generation != _practiceGeneration) return;
        final path =
            '${tempDir.path}/speak_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc, numChannels: 1),
          path: path,
        );
        if (_disposed || generation != _practiceGeneration) return;
        _state = _state.copyWith(audioPath: path, clearError: true);
      }
    } catch (e) {
      if (!_disposed) {
        _state = _state.copyWith(practiceState: PracticeState.idle,
          errorMessage: 'Could not start recording. Please try again.');
        notifyListeners();
      }
      return;
    } finally {
      _startingRecording = false;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final maxSecs = _state.currentPrompt?.speakTimeSeconds ?? 120;
      final nextSec = _state.recordingDuration + 1;
      _state = _state.copyWith(recordingDuration: nextSec);
      notifyListeners();
      if (nextSec >= maxSecs) stopRecording();
    });
  }

  Future<void> stopRecording() async {
    if (_disposed || _startingRecording || _stoppingRecording ||
        _state.practiceState != PracticeState.recording) {
      return;
    }
    _stoppingRecording = true;
    final generation = _practiceGeneration;
    _timer?.cancel();
    String? finalPath = _state.audioPath;
    try {
      if (await _audioRecorder.isRecording()) {
        finalPath = await _audioRecorder.stop() ?? finalPath;
      }
    } catch (e) {
      finalPath = null;
    } finally {
      _stoppingRecording = false;
    }
    if (_disposed || generation != _practiceGeneration) return;
    _state = _state.copyWith(
      practiceState: PracticeState.recorded,
      audioPath: finalPath,
      isTranscribing: true,
    );
    notifyListeners();
    if (finalPath != null && File(finalPath).existsSync()) {
      try {
        final text = await _transcribeSpeakingAudio(finalPath);
        if (_disposed || generation != _practiceGeneration) return;
        _state = _state.copyWith(transcript: text, isTranscribing: false);
      } catch (e) {
        if (_disposed || generation != _practiceGeneration) return;
        _state = _state.copyWith(isTranscribing: false,
          errorMessage: 'Could not transcribe your answer. Type it below or record again.');
      }
    } else {
      _state = _state.copyWith(isTranscribing: false);
    }
    notifyListeners();
  }

  Future<SpeakingAIEvaluation?> evaluate({String? overrideTranscript}) async {
    if (_disposed || _state.isEvaluating || _state.isTranscribing) return null;
    final generation = _practiceGeneration;
    final textToEval = overrideTranscript ?? _state.transcript;
    if (textToEval.trim().isEmpty) return null;
    _state = _state.copyWith(
      practiceState: PracticeState.evaluating,
      isEvaluating: true,
      clearError: true,
    );
    notifyListeners();
    try {
      final eval = await _evaluateSpeaking(
        audioFilePath: _state.audioPath,
        transcript: textToEval,
        part: _state.selectedPart,
        prompt: _state.currentPrompt?.title ?? '',
      );
      if (_disposed || generation != _practiceGeneration) return null;
      _state = _state.copyWith(
        practiceState: PracticeState.evaluated,
        isEvaluating: false,
        evaluationResult: eval,
      );
      notifyListeners();
      return eval;
    } catch (e) {
      if (_disposed || generation != _practiceGeneration) return null;
      _state = _state.copyWith(
        practiceState: PracticeState.recorded,
        isEvaluating: false,
        errorMessage:
            'Could not evaluate your answer. Please try again.',
      );
      notifyListeners();
      return null;
    }
  }

  void updateTranscript(String newText) {
    _state = _state.copyWith(transcript: newText);
    notifyListeners();
  }

  Future<void> resetPractice() async {
    if (_startingRecording || _stoppingRecording) return;
    _practiceGeneration++;
    _timer?.cancel();
    if (_state.practiceState == PracticeState.recording) {
      try {
        await _audioRecorder.stop();
      } catch (_) {
        // Reset the practice even if the recorder has already stopped.
      }
      if (_disposed) return;
    }
    _state = _state.copyWith(
      practiceState: PracticeState.idle,
      recordingDuration: 0,
      prepDuration: 0,
      clearAudio: true,
      clearEvaluation: true,
      transcript: '',
      isTranscribing: false,
      isEvaluating: false,
      clearError: true,
    );
    notifyListeners();
  }
}
