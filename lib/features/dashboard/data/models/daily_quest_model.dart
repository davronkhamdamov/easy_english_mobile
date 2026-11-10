import '../../domain/entities/daily_quest.dart';
import 'achievement_motivation_model.dart';

class DailyQuestModel {
  final String id;
  final String date;
  final String questType;
  final String title;
  final String subtitle;
  final String targetId;
  final String actionRoute;
  final bool isCompleted;
  final String? completedAt;

  const DailyQuestModel({
    required this.id,
    required this.date,
    required this.questType,
    required this.title,
    required this.subtitle,
    required this.targetId,
    required this.actionRoute,
    required this.isCompleted,
    this.completedAt,
  });

  factory DailyQuestModel.fromJson(Map<String, dynamic> json) {
    return DailyQuestModel(
      id: json['id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      questType: json['quest_type']?.toString() ?? 'reading',
      title: json['title']?.toString() ?? '1 Reading Test',
      subtitle: json['subtitle']?.toString() ?? 'Academic Passage • ~15 mins',
      targetId: json['target_id']?.toString() ?? '',
      actionRoute: json['action_route']?.toString() ?? '/reading',
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'quest_type': questType,
      'title': title,
      'subtitle': subtitle,
      'target_id': targetId,
      'action_route': actionRoute,
      'is_completed': isCompleted,
      'completed_at': completedAt,
    };
  }
}

class DailyQuestResponseModel {
  final DailyQuestModel quest;
  final StreakInfoModel streak;

  const DailyQuestResponseModel({
    required this.quest,
    required this.streak,
  });

  factory DailyQuestResponseModel.fromJson(Map<String, dynamic> json) {
    final questMap = (json['quest'] as Map<String, dynamic>?) ?? {};
    final streakMap = (json['streak'] as Map<String, dynamic>?) ?? {};

    return DailyQuestResponseModel(
      quest: DailyQuestModel.fromJson(questMap),
      streak: StreakInfoModel.fromJson(streakMap),
    );
  }

  DailyQuestData toEntity() {
    return DailyQuestData(
      id: quest.id,
      date: quest.date,
      questType: quest.questType,
      title: quest.title,
      subtitle: quest.subtitle,
      actionRoute: quest.actionRoute,
      isCompleted: quest.isCompleted,
      completedAt: quest.completedAt,
      streakInfo: streak.toEntity(),
    );
  }
}
