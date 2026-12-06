enum ProgressSkill {
  listening('Listening'),
  reading('Reading'),
  writing('Writing'),
  speaking('Speaking'),
  grammar('Grammar'),
  vocabulary('Vocabulary');

  const ProgressSkill(this.label);

  final String label;

  bool get canRecordBand => this == writing || this == speaking;
}

class SkillAssessment {
  const SkillAssessment({
    this.band,
    this.foundation = false,
    this.recorded = false,
  });

  factory SkillAssessment.fromJson(Map<String, dynamic> json) {
    final band = (json['band'] as num?)?.toDouble();
    return SkillAssessment(
      band: band != null && band >= 1 && band <= 9 ? band : null,
      foundation: json['foundation'] == true,
      recorded: json['recorded'] == true,
    );
  }

  final double? band;
  final bool foundation;
  final bool recorded;
}

typedef GrammarLevelProgress = ({int completed, int total});

class VocabularySkillProgress {
  const VocabularySkillProgress({
    this.learnedWords = 0,
    this.correctContextAnswers = 0,
    this.wordsUsedCorrectly = 0,
  });

  factory VocabularySkillProgress.fromJson(Map<String, dynamic> json) =>
      VocabularySkillProgress(
        learnedWords: json['learned_words'] as int? ?? 0,
        correctContextAnswers: json['correct_context_answers'] as int? ?? 0,
        wordsUsedCorrectly: json['words_used_correctly'] as int? ?? 0,
      );

  static const learnedWordsPerLayer = [10, 25, 50, 100, 200, 500];

  final int learnedWords;
  final int correctContextAnswers;
  final int wordsUsedCorrectly;

  int get layers => learnedWordsPerLayer
      .takeWhile((threshold) => learnedWords >= threshold)
      .length;
}

class SkillProgress {
  const SkillProgress({
    this.assessments = const {},
    this.grammar = const {},
    this.vocabulary = const VocabularySkillProgress(),
  });

  static const levelsPerSkill = 6;
  static const grammarLevels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  static const bandThresholds = [4, 5, 6, 7, 8];
  static int get totalLayers => levelsPerSkill * ProgressSkill.values.length;

  final Map<ProgressSkill, SkillAssessment> assessments;
  final Map<String, GrammarLevelProgress> grammar;
  final VocabularySkillProgress vocabulary;

  factory SkillProgress.fromJson(Map<String, dynamic> json) {
    final skills = json['skills'] as Map<String, dynamic>? ?? const {};
    final roadmap = json['grammar'] as Map<String, dynamic>? ?? const {};
    return SkillProgress(
      vocabulary: VocabularySkillProgress.fromJson(
        json['vocabulary'] as Map<String, dynamic>? ?? const {},
      ),
      assessments: {
        for (final skill in ProgressSkill.values)
          if (skills[skill.name] case final Map<String, dynamic> assessment)
            skill: SkillAssessment.fromJson(assessment),
      },
      grammar: {
        for (final level in grammarLevels)
          if (roadmap[level] case final Map<String, dynamic> topics)
            level: (
              completed: topics['completed'] as int? ?? 0,
              total: topics['total'] as int? ?? 0,
            ),
      },
    );
  }

  int layersFor(ProgressSkill skill) {
    if (skill == ProgressSkill.vocabulary) return vocabulary.layers;
    if (skill == ProgressSkill.grammar) {
      return grammarLevels.takeWhile((level) {
        final topics = grammar[level];
        return topics != null &&
            topics.total > 0 &&
            topics.completed >= topics.total;
      }).length;
    }
    final assessment = assessments[skill];
    final band = assessment?.band;
    if (band == null) return assessment?.foundation == true ? 1 : 0;
    return 1 + bandThresholds.where((threshold) => band >= threshold).length;
  }

  int get completedLayers =>
      ProgressSkill.values.fold(0, (total, skill) => total + layersFor(skill));

  int get overallLayers => completedLayers ~/ ProgressSkill.values.length;
}
