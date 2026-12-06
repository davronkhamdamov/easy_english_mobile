import 'package:flutter/foundation.dart';
import '../../../grammar/domain/entities/grammar_evaluation.dart';
import '../../../grammar/domain/usecases/evaluate_grammar.dart';
import '../../data/datasources/sentence_builder_remote_data_source.dart';
import '../../../practice/domain/entities/practice_history.dart';
import '../../domain/entities/sentence_builder_prompt.dart';

/// State management provider for Sentence Builder feature.
class SentenceBuilderProvider extends ChangeNotifier {
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  final EvaluateGrammar _evaluateGrammar;
  final SentenceBuilderRemoteDataSource _remote;
  SentenceBuilderPrompt? _prompt;
  bool isLoadingPrompt = false;
  String? promptError;

  bool _isEvaluating = false;
  GrammarEvaluation? _evaluation;
  String? _errorMessage;
  List<String>? _wordBankMatches;

  SentenceBuilderProvider({
    String? initialWord,
    String? initialPrompt,
    EvaluateGrammar? evaluateGrammar,
    SentenceBuilderRemoteDataSource? remote,
  }) : _evaluateGrammar = evaluateGrammar ?? EvaluateGrammar(),
       _remote = remote ?? SentenceBuilderRemoteDataSource() {
    if (initialWord != null && initialWord.trim().isNotEmpty) {
      _setTargetWord(initialWord, initialPrompt);
    }
  }

  SentenceBuilderPrompt? get prompt => _prompt;
  String get targetWord => _prompt?.word ?? '';
  String get promptInstructions => _prompt?.instructions ?? '';
  bool get isEvaluating => _isEvaluating;
  GrammarEvaluation? get evaluation => _evaluation;
  String? get errorMessage => _errorMessage;
  List<String>? get wordBankMatches => _wordBankMatches;

  Future<PracticeHistoryPage> loadHistory(int offset) =>
      _remote.fetchHistory(offset);

  void useSelectedWords(List<String> words) {
    final instructions = words.length > 1
        ? 'Write one sentence using all of these words: '
              '${words.map((word) => '“$word”').join(', ')}. '
              'Check each word individually and identify any missing or incorrectly used words.'
        : null;
    _setTargetWord(words.first, instructions);
    clearResults();
  }

  void _setTargetWord(String word, String? instructions) {
    _prompt = SentenceBuilderPrompt(
      wordId: '',
      word: word,
      instructions: instructions ?? 'Write a sentence using "$word".',
    );
  }

  void clearResults() {
    _evaluation = null;
    _wordBankMatches = null;
    notifyListeners();
  }

  Future<bool> loadPrompt({bool next = false}) async {
    if (_disposed || isLoadingPrompt || _isEvaluating) return false;
    isLoadingPrompt = true;
    promptError = null;
    notifyListeners();
    try {
      final prompt = await _remote.fetchPrompt(
        afterWordId: next ? _prompt?.wordId : null,
      );
      if (_disposed) return false;
      if (prompt == null) {
        promptError = 'No Sentence Builder exercises are available yet.';
        return false;
      }
      _prompt = prompt;
      if (next) _evaluation = null;
      return true;
    } catch (_) {
      promptError = 'Could not load the exercise. Please try again.';
      return false;
    } finally {
      isLoadingPrompt = false;
      notifyListeners();
    }
  }

  Future<String> createLaunchPrompt(
    String wordId, {
    List<String> selectedWords = const [],
  }) => _remote.createLaunchPrompt(wordId, selectedWords: selectedWords);

  /// Submits sentence for AI grammar and vocabulary evaluation.
  Future<GrammarEvaluation?> submitSentence(
    String sentence, {
    bool freeWriting = false,
  }) async {
    final text = sentence.trim();
    if (_disposed ||
        _isEvaluating ||
        (!freeWriting && (isLoadingPrompt || _prompt == null)) ||
        text.isEmpty ||
        text.length > 1000) {
      return null;
    }

    _isEvaluating = true;
    _errorMessage = null;
    _evaluation = null;
    _wordBankMatches = null;
    notifyListeners();

    try {
      final freeResult = freeWriting
          ? await _remote.checkFreeSentence(text)
          : null;
      final result =
          freeResult?.evaluation ??
          await _evaluateGrammar.call(
            sentence: text,
            targetWord: targetWord,
            prompt: promptInstructions,
          );

      if (_disposed) return null;
      _isEvaluating = false;
      _evaluation = result;
      _wordBankMatches = freeResult?.words;
      notifyListeners();
      return result;
    } catch (e) {
      if (_disposed) return null;
      _isEvaluating = false;
      _errorMessage = 'Unable to check your sentence. Please try again.';
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
