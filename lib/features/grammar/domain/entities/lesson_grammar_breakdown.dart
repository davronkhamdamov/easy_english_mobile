typedef GrammarDirective = ({String id, int line, int start, int end});

class LessonGrammarBreakdown {
  const LessonGrammarBreakdown({
    required this.id,
    required this.version,
    required this.title,
    required this.topic,
    required this.level,
    required this.sentence,
    required this.translation,
    required this.shortExplanation,
    required this.detailedExplanation,
    required this.structure,
    required this.sentenceFeatures,
    required this.tokens,
    required this.constituents,
    required this.timeline,
    required this.transformations,
    this.quiz,
  });

  final String id;
  final int version;
  final String title;
  final String topic;
  final String level;
  final String sentence;
  final String translation;
  final String shortExplanation;
  final String detailedExplanation;
  final String structure;
  final Map<String, String> sentenceFeatures;
  final List<GrammarAnnotation> tokens;
  final List<GrammarAnnotation> constituents;
  final List<GrammarTimelineEvent> timeline;
  final List<GrammarTransformation> transformations;
  final GrammarBreakdownQuiz? quiz;

  GrammarAnnotation? get firstAnnotation =>
      tokens.where((token) => token.isSelectable).firstOrNull ??
      constituents.firstOrNull;

  /// Use the widest authored group starting at each token, leaving ungrouped
  /// words in sentence order. All groups remain available for selection.
  Iterable<GrammarAnnotation> get structureParts sync* {
    final groupsByStart = <int, GrammarAnnotation>{};
    for (final group in constituents) {
      final previous = groupsByStart[group.start];
      if (previous == null || previous.end < group.end) {
        groupsByStart[group.start] = group;
      }
    }
    var end = 0;
    for (final token in tokens) {
      if (token.start < end) continue;
      final part = groupsByStart[token.start] ?? token;
      if (part.partOfSpeech == 'punctuation' && !part.isSelectable) continue;
      yield part;
      end = part.end;
    }
  }
}

class GrammarAnnotation {
  const GrammarAnnotation({
    required this.id,
    required this.text,
    required this.start,
    required this.end,
    required this.role,
    required this.partOfSpeech,
    required this.highlightCategory,
    required this.shortExplanation,
    required this.detailedExplanation,
    required this.relatedRule,
    required this.morphology,
    required this.examples,
  });

  final String id;
  final String text;

  // The model converts the API's code point offsets to Dart string offsets.
  final int start;
  final int end;
  final String role;
  final String partOfSpeech;
  final String highlightCategory;
  final String shortExplanation;
  final String detailedExplanation;
  final String relatedRule;
  final Map<String, String> morphology;
  final List<String> examples;

  bool get isSelectable =>
      role.isNotEmpty ||
      highlightCategory.isNotEmpty ||
      (partOfSpeech.isNotEmpty && partOfSpeech != 'punctuation') ||
      shortExplanation.isNotEmpty ||
      detailedExplanation.isNotEmpty ||
      relatedRule.isNotEmpty ||
      morphology.isNotEmpty ||
      examples.isNotEmpty;
}

typedef GrammarTimelineEvent = ({
  int position,
  String label,
  String description,
});

typedef GrammarTransformation = ({String label, String sentence});

class GrammarBreakdownQuiz {
  const GrammarBreakdownQuiz({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}
