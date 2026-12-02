import 'achievement_motivation.dart';

/// Domain entity representing a user's assigned daily quest and streak info for the day.
class DailyQuestData {
  final String id;
  final String date;
  final String questType; // 'reading' or 'listening'
  final String title;
  final String subtitle;
  final String actionRoute;
  final String targetId;
  final String paperId;
  final bool isCompleted;
  final String? completedAt;
  final StreakInfo streakInfo;

  const DailyQuestData({
    required this.id,
    required this.date,
    required this.questType,
    required this.title,
    required this.subtitle,
    required this.actionRoute,
    this.targetId = '',
    this.paperId = '',
    required this.isCompleted,
    this.completedAt,
    required this.streakInfo,
  });
}
