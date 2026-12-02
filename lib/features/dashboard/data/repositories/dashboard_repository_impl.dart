import '../../domain/entities/achievement_motivation.dart';
import '../../domain/entities/daily_quest.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/learning_path.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _remoteDataSource;

  DashboardRepositoryImpl({DashboardRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? DashboardRemoteDataSourceImpl();

  @override
  Future<DashboardStats> fetchDashboardStats() =>
      _remoteDataSource.fetchDashboardStats();

  @override
  Future<LearningPathResponse> getLearningPathToday() async {
    final model = await _remoteDataSource.fetchLearningPathToday();
    return model.toEntity();
  }

  @override
  Future<AchievementMotivationOverview> getMotivationOverview() async {
    final model = await _remoteDataSource.fetchMotivationOverview();
    return model.toEntity();
  }

  @override
  Future<bool> activateStreakFreeze() {
    return _remoteDataSource.activateStreakFreeze();
  }

  @override
  Future<DailyQuestData> fetchDailyQuestToday() async {
    final model = await _remoteDataSource.fetchDailyQuestToday();
    return model.toEntity();
  }

  @override
  Future<DailyQuestData> completeDailyQuest() async {
    final model = await _remoteDataSource.completeDailyQuest();
    return model.toEntity();
  }
}
