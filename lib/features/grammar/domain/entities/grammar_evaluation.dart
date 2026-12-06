/// Domain entity representing a Grammar sentence evaluation result.
class GrammarEvaluation {
  final bool isCorrect;
  final String originalSentence;
  final String correctedSentence;
  final int score;
  final String errorType;
  final String explanation;
  final String ruleReference;
  final List<String> suggestedExercises;
  final List<String>? correctionSuggestions;
  final List<String>? band8Expressions;

  const GrammarEvaluation({
    required this.isCorrect,
    this.originalSentence = '',
    this.correctedSentence = '',
    this.score = 100,
    this.errorType = 'General',
    this.explanation = '',
    this.ruleReference = '',
    this.suggestedExercises = const [],
    this.correctionSuggestions,
    this.band8Expressions,
  });

  String get feedback => explanation;
  List<String> get corrections =>
      correctionSuggestions ??
      (correctedSentence.trim().isEmpty || correctedSentence == originalSentence
          ? const []
          : [correctedSentence]);
  List<String> get modelExpressions => band8Expressions ?? suggestedExercises;

  factory GrammarEvaluation.fromJson(Map<String, dynamic> json) {
    return GrammarEvaluation(
      isCorrect:
          json['is_correct'] as bool? ?? json['isCorrect'] as bool? ?? false,
      originalSentence:
          json['original_sentence'] as String? ??
          json['originalSentence'] as String? ??
          '',
      correctedSentence:
          json['corrected_sentence'] as String? ??
          json['correctedSentence'] as String? ??
          '',
      score: (json['score'] ?? 0) as int,
      errorType:
          json['error_type'] as String? ??
          json['errorType'] as String? ??
          'General',
      explanation:
          json['explanation'] as String? ?? json['feedback'] as String? ?? '',
      ruleReference:
          json['rule_reference'] as String? ??
          json['ruleReference'] as String? ??
          '',
      suggestedExercises:
          (json['suggested_exercises'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      correctionSuggestions: (json['corrections'] as List<dynamic>?)
          ?.cast<String>(),
      band8Expressions: (json['band_8_expressions'] as List<dynamic>?)
          ?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_correct': isCorrect,
      'original_sentence': originalSentence,
      'corrected_sentence': correctedSentence,
      'score': score,
      'error_type': errorType,
      'explanation': explanation,
      'rule_reference': ruleReference,
      'suggested_exercises': suggestedExercises,
      if (correctionSuggestions != null) 'corrections': correctionSuggestions,
      if (band8Expressions != null) 'band_8_expressions': band8Expressions,
    };
  }
}
