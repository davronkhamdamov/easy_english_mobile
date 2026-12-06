import '../../domain/entities/grammar_evaluation.dart';
import '../../domain/entities/grammar_mistake_record.dart';
import '../../domain/entities/grammar_topic.dart';
import '../../domain/entities/grammar_lesson_category.dart';
import '../../domain/repositories/grammar_repository.dart';
import '../datasources/grammar_remote_datasource.dart';

class GrammarRepositoryImpl implements GrammarRepository {
  final GrammarRemoteDataSource _remoteDataSource;

  GrammarRepositoryImpl({GrammarRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? GrammarRemoteDataSourceImpl();

  @override
  Future<GrammarEvaluation> evaluateGrammar({
    required String sentence,
    String? targetWord,
    String? prompt,
  }) async {
    final model = await _remoteDataSource.evaluateSentence(
      sentence: sentence,
      targetWord: targetWord,
      prompt: prompt,
    );
    return model.toEntity();
  }

  @override
  Future<List<GrammarTopic>> getGrammarRoadmap() async {
    final models = await _remoteDataSource.fetchRoadmapTopics();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<GrammarTopic>> getTopicsByType(String type) async {
    final models = await _remoteDataSource.fetchTopicsByType(type);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<GrammarLessonCategory>> getLessonCategories() =>
      _remoteDataSource.fetchLessonCategories();

  @override
  Future<GrammarTopic> getGrammarTopic(String id) async {
    final model = await _remoteDataSource.fetchTopic(id);
    return model.toEntity();
  }

  @override
  Future<List<GrammarMistakeRecord>> getGrammarMistakes() async {
    final models = await _remoteDataSource.fetchMistakeRecords();
    return models.map((m) => m.toEntity()).toList();
  }
}
