import 'skill_progress.dart';

class DailyLearningActivity {
  final DateTime date;
  final int durationSeconds;
  final int activityCount;

  const DailyLearningActivity({
    required this.date,
    required this.durationSeconds,
    required this.activityCount,
  });

  int get intensityLevel {
    if (activityCount == 0) return 0;
    if (durationSeconds >= 3600) return 4;
    if (durationSeconds >= 1800) return 3;
    if (durationSeconds >= 900) return 2;
    return 1;
  }
}

class DashboardStats {
  final int learnedGrammarCount;
  final int learnedVocabularyCount;
  final int learningTimeWeekSeconds;
  final int activityYear;
  final List<DailyLearningActivity> dailyActivity;
  final SkillProgress? skillProgress;

  const DashboardStats({
    required this.learnedGrammarCount,
    required this.learnedVocabularyCount,
    required this.learningTimeWeekSeconds,
    required this.activityYear,
    required this.dailyActivity,
    this.skillProgress,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final rows = json['daily_activity'] as List<dynamic>? ?? const [];
    return DashboardStats(
      learnedGrammarCount: json['mastered_grammar_count'] as int? ?? 0,
      learnedVocabularyCount: json['mastered_words_count'] as int? ?? 0,
      learningTimeWeekSeconds: json['learning_time_week_seconds'] as int? ?? 0,
      activityYear: json['activity_year'] as int? ?? DateTime.now().year,
      skillProgress: switch (json['skill_progress']) {
        final Map<String, dynamic> progress => SkillProgress.fromJson(progress),
        _ => null,
      },
      dailyActivity: rows
          .whereType<Map>()
          .map((row) {
            final map = Map<String, dynamic>.from(row);
            return DailyLearningActivity(
              date: DateTime.parse(map['date'] as String),
              durationSeconds: map['duration_seconds'] as int? ?? 0,
              activityCount: map['activity_count'] as int? ?? 0,
            );
          })
          .toList(growable: false),
    );
  }
}
