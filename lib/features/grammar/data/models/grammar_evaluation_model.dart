import '../../domain/entities/grammar_evaluation.dart';

class GrammarEvaluationModel extends GrammarEvaluation {
  const GrammarEvaluationModel({
    required super.isCorrect,
    super.originalSentence = '',
    super.correctedSentence = '',
    super.score = 100,
    super.errorType = 'General',
    super.explanation = '',
    super.ruleReference = '',
    super.suggestedExercises = const [],
    super.correctionSuggestions,
    super.band8Expressions,
  });

  factory GrammarEvaluationModel.fromJson(Map<String, dynamic> json) =>
      GrammarEvaluationModel.fromEntity(GrammarEvaluation.fromJson(json));

  factory GrammarEvaluationModel.fromEntity(GrammarEvaluation entity) {
    return GrammarEvaluationModel(
      isCorrect: entity.isCorrect,
      originalSentence: entity.originalSentence,
      correctedSentence: entity.correctedSentence,
      score: entity.score,
      errorType: entity.errorType,
      explanation: entity.explanation,
      ruleReference: entity.ruleReference,
      suggestedExercises: entity.suggestedExercises,
      correctionSuggestions: entity.correctionSuggestions,
      band8Expressions: entity.band8Expressions,
    );
  }

  GrammarEvaluation toEntity() => this;
}
