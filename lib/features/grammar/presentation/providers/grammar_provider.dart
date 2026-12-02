import 'package:flutter/foundation.dart';
import '../../data/repositories/grammar_repository_impl.dart';
import '../../domain/entities/grammar_evaluation.dart';
import '../../domain/entities/grammar_mistake_record.dart';
import '../../domain/entities/grammar_topic.dart';
import '../../domain/repositories/grammar_repository.dart';
import '../../domain/usecases/evaluate_grammar.dart';
import '../../domain/usecases/get_grammar_mistakes.dart';
import '../../domain/usecases/get_grammar_roadmap.dart';
import '../state/grammar_state.dart';

class GrammarProvider extends ChangeNotifier {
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

  final GrammarRepository _repository;
  late final FetchGrammarRoadmapUseCase _getGrammarRoadmap;
  late final FetchGrammarMistakesUseCase _getGrammarMistakes;
  late final EvaluateGrammarSentenceUseCase _evaluateGrammar;

  GrammarState _state = const GrammarState();
  final Map<String, GrammarTopic> _topicDetails = {};
  final Map<String, Future<GrammarTopic>> _topicRequests = {};

  GrammarProvider({
    GrammarRepository? repository,
    FetchGrammarRoadmapUseCase? getGrammarRoadmap,
    FetchGrammarMistakesUseCase? getGrammarMistakes,
    EvaluateGrammarSentenceUseCase? evaluateGrammar,
  }) : _repository = repository ?? GrammarRepositoryImpl() {
    _getGrammarRoadmap =
        getGrammarRoadmap ?? GetGrammarRoadmap(repository: _repository);
    _getGrammarMistakes =
        getGrammarMistakes ?? GetGrammarMistakes(repository: _repository);
    _evaluateGrammar =
        evaluateGrammar ?? EvaluateGrammar(repository: _repository);
  }

  GrammarState get state => _state;
  String get selectedCefrLevel => _state.selectedCefrLevel;
  List<GrammarTopic> get topics => _state.topics;
  List<GrammarMistakeRecord> get mistakes => _state.mistakes;
  GrammarEvaluation? get currentEvaluation => _state.currentEvaluation;
  bool get isLoading => _state.isLoading;
  bool get isEvaluating => _state.isEvaluating;
  String? get errorMessage => _state.errorMessage;

  List<GrammarTopic> get filteredTopics {
    return _state.topics
        .where(
          (t) =>
              t.cefrLevel.toUpperCase() ==
              _state.selectedCefrLevel.toUpperCase(),
        )
        .toList();
  }

  void selectCefrLevel(String level) {
    if (_state.selectedCefrLevel != level) {
      _state = _state.copyWith(selectedCefrLevel: level);
      notifyListeners();
    }
  }

  Future<void> loadRoadmap({bool force = false}) async {
    if (_disposed || _state.isLoading) return;
    if (!force && _state.topics.isNotEmpty) return;
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    try {
      final loadedTopics = await _getGrammarRoadmap();
      _state = _state.copyWith(isLoading: false, topics: loadedTopics);
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load your grammar content. Please try again.',
      );
    }
    notifyListeners();
  }

  Future<GrammarTopic> loadTopicDetails(String id) {
    final cached = _topicDetails[id];
    if (cached != null) return Future.value(cached);
    final request = _topicRequests.putIfAbsent(id, () async {
      final topic = await _repository.getGrammarTopic(id);
      _topicDetails[id] = topic;
      return topic;
    });
    return request.whenComplete(() {
      _topicRequests.remove(id);
    });
  }

  Future<void> loadMistakes() async {
    if (_disposed || _state.isLoading) return;
    _state = _state.copyWith(isLoading: true, clearError: true);
    notifyListeners();

    try {
      final loadedMistakes = await _getGrammarMistakes();
      _state = _state.copyWith(isLoading: false, mistakes: loadedMistakes);
    } catch (e) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load your grammar content. Please try again.',
      );
    }
    notifyListeners();
  }

  Future<GrammarEvaluation?> evaluateSentence({
    required String sentence,
    String? targetWord,
  }) async {
    if (_disposed || _state.isEvaluating || sentence.trim().isEmpty) {
      return null;
    }
    _state = _state.copyWith(
      isEvaluating: true,
      clearError: true,
      clearEvaluation: true,
    );
    notifyListeners();

    try {
      final eval = await _evaluateGrammar(
        sentence: sentence,
        targetWord: targetWord,
      );
      _state = _state.copyWith(isEvaluating: false, currentEvaluation: eval);
      notifyListeners();
      return eval;
    } catch (e) {
      _state = _state.copyWith(
        isEvaluating: false,
        errorMessage: 'Unable to check your sentence. Please try again.',
      );
      notifyListeners();
      return null;
    }
  }

  void clearEvaluation() {
    _state = _state.copyWith(clearEvaluation: true);
    notifyListeners();
  }
}
