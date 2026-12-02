import '../entities/achievement_motivation.dart';
import '../entities/dashboard_stats.dart';
import '../entities/daily_quest.dart';
import '../entities/learning_path.dart';

abstract class DashboardRepository {
  Future<DashboardStats> fetchDashboardStats();
  Future<LearningPathResponse> getLearningPathToday();
  Future<AchievementMotivationOverview> getMotivationOverview();
  Future<bool> activateStreakFreeze();
  Future<DailyQuestData> fetchDailyQuestToday();
  Future<DailyQuestData> completeDailyQuest();
}
