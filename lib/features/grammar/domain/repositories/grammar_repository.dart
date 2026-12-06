import '../entities/grammar_evaluation.dart';
import '../entities/grammar_mistake_record.dart';
import '../entities/grammar_topic.dart';
import '../entities/grammar_lesson_category.dart';

abstract class GrammarRepository {
  Future<GrammarEvaluation> evaluateGrammar({
    required String sentence,
    String? targetWord,
    String? prompt,
  });
  Future<List<GrammarTopic>> getGrammarRoadmap();
  Future<List<GrammarTopic>> getTopicsByType(String type);
  Future<List<GrammarLessonCategory>> getLessonCategories();
  Future<GrammarTopic> getGrammarTopic(String id);
  Future<List<GrammarMistakeRecord>> getGrammarMistakes();
}
