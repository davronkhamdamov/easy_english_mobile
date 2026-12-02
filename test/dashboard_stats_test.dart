import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/features/dashboard/domain/entities/dashboard_stats.dart';

void main() {
  group('DashboardStats', () {
    test('parses real dashboard values and sparse daily activity', () {
      final stats = DashboardStats.fromJson({
        'mastered_grammar_count': 8,
        'mastered_words_count': 34,
        'learning_time_week_seconds': 3720,
        'activity_year': 2026,
        'daily_activity': [
          {'date': '2026-11-23', 'duration_seconds': 1800, 'activity_count': 2},
        ],
      });

      expect(stats.learnedGrammarCount, 8);
      expect(stats.learnedVocabularyCount, 34);
      expect(stats.learningTimeWeekSeconds, 3720);
      expect(stats.activityYear, 2026);
      expect(stats.dailyActivity.single.intensityLevel, 3);
    });

    test(
      'assigns five activity levels and treats missing activity as inactive',
      () {
        const durations = [0, 60, 900, 1800, 3600];
        final levels = durations.map((duration) {
          return DailyLearningActivity(
            date: DateTime(2026, 1, 1),
            durationSeconds: duration,
            activityCount: duration == 0 ? 0 : 1,
          ).intensityLevel;
        }).toList();

        expect(levels, [0, 1, 2, 3, 4]);
      },
    );
  });
}
