import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../../data/repositories/placement_repository_impl.dart';
import '../../domain/entities/diagnostic_session.dart';
import '../../domain/entities/estimated_band_score.dart';
import '../../domain/entities/placement_question.dart';
import '../../domain/entities/placement_result.dart';
import '../../domain/entities/study_plan_recommendation.dart';
import '../../domain/usecases/fetch_placement_questions.dart';
import '../../domain/usecases/submit_placement_test.dart';
import '../state/placement_test_state.dart';

class PlacementTestProvider extends ChangeNotifier {
  final FetchPlacementQuestionsUseCase _fetchQuestionsUseCase;
  final SubmitPlacementTestUseCase _submitTestUseCase;

  PlacementTestState _state = const PlacementTestState();
  Timer? _timer;
  bool _isPlayingAudio = false;
  double _audioProgress = 0.0;
  AudioPlayer? _audioPlayer;
  final List<StreamSubscription<dynamic>> _audioSubscriptions = [];
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;
  bool _audioBusy = false;
  bool _disposed = false;
  String? _audioQuestionId;
  DateTime _sessionStartedAt = DateTime.now();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  PlacementTestProvider({
    FetchPlacementQuestionsUseCase? fetchQuestionsUseCase,
    SubmitPlacementTestUseCase? submitTestUseCase,
    List<PlacementQuestion>? initialQuestions,
  }) : _fetchQuestionsUseCase =
           fetchQuestionsUseCase ??
           FetchPlacementQuestionsUseCase(PlacementRepositoryImpl()),
       _submitTestUseCase =
           submitTestUseCase ??
           SubmitPlacementTestUseCase(PlacementRepositoryImpl()) {
    if (initialQuestions != null && initialQuestions.isNotEmpty) {
      _state = _state.copyWith(questions: initialQuestions);
      _startTimer();
    } else {
      loadQuestions();
    }
  }

  PlacementTestState get state => _state;
  bool get isLoading => _state.isLoading;
  List<PlacementQuestion> get questions => _state.questions;
  int get currentIndex => _state.currentIndex;
  Map<String, int> get userAnswers => _state.userAnswers;
  bool get isSubmitting => _state.isSubmitting;
  PlacementResult? get result => _state.result;
  String? get errorMessage => _state.errorMessage;
  bool get isPlayingAudio => _isPlayingAudio;
  double get audioProgress => _audioProgress;
  Duration get audioDuration => _audioDuration;
  Duration get audioPosition => _audioPosition;

  DiagnosticSession get session => DiagnosticSession(
    id: 'session_${_sessionStartedAt.millisecondsSinceEpoch}',
    startTime: _sessionStartedAt,
    durationSeconds: 600,
    questions: _state.questions,
    userAnswers: Map.from(_state.userAnswers),
    currentQuestionIndex: _state.currentIndex,
    isCompleted: _state.result != null,
    remainingSeconds: (600 - _state.elapsedSeconds).clamp(0, 600),
  );
  EstimatedBandScore? get calculatedScore => _state.result != null
      ? EstimatedBandScore(
          overallBand: _state.result!.estimatedIeltsBand,
          grammarBand: _state.result!.estimatedIeltsBand,
          vocabularyBand: _state.result!.estimatedIeltsBand,
          readingBand: _state.result!.estimatedIeltsBand,
          listeningBand: _state.result!.estimatedIeltsBand,
          cefrEquivalent: 'CEFR ${_state.result!.estimatedCefrLevel}',
          skillBreakdown: _state.result!.sectionScores.map(
            (k, v) => MapEntry(k, v.score / 10.0),
          ),
          strengths: const ['Completed Diagnostic Assessment'],
          weaknesses: _state.result!.weakAreas,
        )
      : null;
  StudyPlanRecommendation? get studyPlan => _state.result != null
      ? StudyPlanRecommendation.generate(
          bandScore: calculatedScore!,
          targetBand: _state.result!.targetBandScore,
        )
      : null;

  void initDiagnosticSession([List<PlacementQuestion>? customQuestions]) {
    if (customQuestions != null && customQuestions.isNotEmpty) {
      _resetAudio();
      _sessionStartedAt = DateTime.now();
      _state = PlacementTestState(questions: customQuestions);
      _startTimer();
      notifyListeners();
    } else {
      loadQuestions();
    }
  }

  Future<void> loadQuestions() async {
    if (_disposed || _state.isLoading || _state.isSubmitting) return;
    _timer?.cancel();
    _resetAudio();
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();
    try {
      final qList = await _fetchQuestionsUseCase();
      if (_disposed) return;
      _sessionStartedAt = DateTime.now();
      _state = PlacementTestState(questions: qList);
      if (qList.isNotEmpty) _startTimer();
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load your placement test. Please try again.',
      );
    } finally {
      notifyListeners();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _state = _state.copyWith(
        elapsedSeconds: (_state.elapsedSeconds + 1).clamp(0, 600),
      );
      notifyListeners();
      if (_state.elapsedSeconds >= 600) {
        _timer?.cancel();
        unawaited(submitTest());
      }
    });
  }

  void selectOption(int index) {
    if (_state.isSubmitting || _state.result != null) return;
    final q = _state.currentQuestion;
    if (q == null || index < 0 || index >= q.options.length) return;
    final updated = Map<String, int>.from(_state.userAnswers)..[q.id] = index;
    _state = _state.copyWith(userAnswers: updated);
    notifyListeners();
  }

  void nextQuestion() {
    if (_state.currentIndex < _state.questions.length - 1) {
      _state = _state.copyWith(currentIndex: _state.currentIndex + 1);
      _resetAudio();
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_state.currentIndex > 0) {
      _state = _state.copyWith(currentIndex: _state.currentIndex - 1);
      _resetAudio();
      notifyListeners();
    }
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < _state.questions.length) {
      _state = _state.copyWith(currentIndex: index);
      _resetAudio();
      notifyListeners();
    }
  }

  AudioPlayer _getAudioPlayer() {
    if (_audioPlayer != null) return _audioPlayer!;
    final player = AudioPlayer();
    _audioPlayer = player;
    _audioSubscriptions.addAll([
      player.onDurationChanged.listen((duration) {
        _audioDuration = duration;
        notifyListeners();
      }),
      player.onPositionChanged.listen((position) {
        _audioPosition = position;
        _audioProgress = _audioDuration.inMilliseconds > 0
            ? (position.inMilliseconds / _audioDuration.inMilliseconds).clamp(
                0.0,
                1.0,
              )
            : 0.0;
        notifyListeners();
      }),
      player.onPlayerStateChanged.listen((state) {
        _isPlayingAudio = state == PlayerState.playing;
        notifyListeners();
      }),
      player.onPlayerComplete.listen((_) {
        _isPlayingAudio = false;
        _audioQuestionId = null;
        notifyListeners();
      }),
    ]);
    return player;
  }

  Future<void> toggleAudioPlay() async {
    final question = _state.currentQuestion;
    final url = question?.audioUrl;
    if (_disposed || _audioBusy || url == null || url.isEmpty) return;
    _audioBusy = true;
    try {
      final player = _getAudioPlayer();
      if (_isPlayingAudio) {
        await player.pause();
      } else if (_audioQuestionId == question!.id) {
        await player.resume();
      } else {
        _audioQuestionId = question.id;
        await player.play(UrlSource(url));
      }
      if (_disposed || _state.currentQuestion?.id != question?.id) {
        await player.stop();
      }
    } catch (_) {
      _audioQuestionId = null;
      _isPlayingAudio = false;
      _state = _state.copyWith(
        errorMessage: 'Unable to play this recording. Please try again.',
      );
      notifyListeners();
    } finally {
      _audioBusy = false;
    }
  }

  void _resetAudio() {
    _isPlayingAudio = false;
    _audioProgress = 0.0;
    _audioDuration = Duration.zero;
    _audioPosition = Duration.zero;
    _audioQuestionId = null;
    final player = _audioPlayer;
    if (player != null) unawaited(player.stop().catchError((Object _) {}));
  }

  Future<void> submitTest() async {
    if (_disposed ||
        _state.isSubmitting ||
        _state.result != null ||
        _state.questions.isEmpty) {
      return;
    }
    _resetAudio();
    _state = _state.copyWith(isSubmitting: true, clearError: true);
    notifyListeners();
    try {
      final res = await _submitTestUseCase(
        answers: _state.userAnswers,
        totalTimeSeconds: _state.elapsedSeconds,
      );
      if (_disposed) return;
      _timer?.cancel();
      _state = _state.copyWith(isSubmitting: false, result: res);
    } catch (e) {
      _state = _state.copyWith(
        isSubmitting: false,
        errorMessage:
            'Unable to submit your test. Your answers are saved here. Please try again.',
      );
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _disposed = true;
    for (final subscription in _audioSubscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_audioPlayer?.dispose());
    super.dispose();
  }
}
