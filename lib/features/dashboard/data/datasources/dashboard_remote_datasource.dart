import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/network/api_client.dart';
import '../models/achievement_motivation_model.dart';
import '../models/daily_quest_model.dart';
import '../models/learning_path_model.dart';

abstract class DashboardRemoteDataSource {
  Future<LearningPathResponseModel> fetchLearningPathToday();
  Future<AchievementMotivationOverviewModel> fetchMotivationOverview();
  Future<bool> activateStreakFreeze();
  Future<DailyQuestResponseModel> fetchDailyQuestToday();
  Future<DailyQuestResponseModel> completeDailyQuest();
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  final ApiClient _apiClient;

  ApiClient get apiClient => _apiClient;

  DashboardRemoteDataSourceImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  @override
  Future<LearningPathResponseModel> fetchLearningPathToday() async {
    try {
      final response = await _apiClient.get('/api/v1/learning-path/today');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return LearningPathResponseModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('[DashboardRemoteDataSource] fetchLearningPathToday remote call failed: $e, using local fallback.');
    }
    return _buildLocalFallbackLearningPath();
  }

  LearningPathResponseModel _buildLocalFallbackLearningPath() {
    return LearningPathResponseModel(
      todayPlan: DailyPlanModel(
        date: DateTime.now().toIso8601String().split('T')[0],
        focusSkill: 'Writing Task 2 & Grammar Remediation',
        dailyGoalMinutes: 30,
        tasks: const [
          DailyTaskModel(
            id: 'task_today_vocab',
            moduleType: 'vocabulary',
            title: 'Spaced Repetition Flashcards',
            description: 'Review 15 C1/C2 academic vocabulary flashcards.',
            durationMinutes: 10,
            targetObjective: 'Maintain >85% recall accuracy',
            isCompleted: false,
            actionRoute: '/word_bank',
          ),
          DailyTaskModel(
            id: 'task_today_grammar',
            moduleType: 'grammar',
            title: 'Grammar Focus: Conditionals & Inversion',
            description:
                'Complete interactive exercises targeting 3rd and mixed conditionals.',
            durationMinutes: 10,
            targetObjective: 'Scoring >=80% on targeted exercises',
            isCompleted: false,
            actionRoute: '/grammar',
          ),
          DailyTaskModel(
            id: 'task_today_writing',
            moduleType: 'writing',
            title: 'IELTS Writing Task 2 Practice',
            description:
                'Draft an academic essay response & evaluate with AI Band Examiner.',
            durationMinutes: 10,
            targetObjective: 'Targeting Band 7.5 Cohesion & Vocabulary',
            isCompleted: false,
            actionRoute: '/writing',
          ),
          DailyTaskModel(
            id: 'task_today_sentence',
            moduleType: 'sentence_builder',
            title: 'Sentence Builder Prompt',
            description:
                'Construct advanced complex sentences using active target vocabulary.',
            durationMinutes: 5,
            targetObjective: 'Use passive voice and conditional clauses',
            isCompleted: false,
            actionRoute: '/sentence_builder',
          ),
        ],
        totalEstimatedMinutes: 35,
        completedTasksCount: 0,
        totalTasksCount: 4,
        completionPercentage: 0.0,
      ),
      tomorrowPlan: DailyPlanModel(
        date: DateTime.now()
            .add(const Duration(days: 1))
            .toIso8601String()
            .split('T')[0],
        focusSkill: 'Speaking Fluency & Reading Comprehension',
        dailyGoalMinutes: 30,
        tasks: const [
          DailyTaskModel(
            id: 'task_tom_vocab',
            moduleType: 'vocabulary',
            title: 'C1 Academic Collocations',
            description:
                'Learn 10 new high-frequency IELTS academic collocations.',
            durationMinutes: 10,
            targetObjective: 'Memorize collocations with contextual examples',
            isCompleted: false,
            actionRoute: '/word_bank',
          ),
          DailyTaskModel(
            id: 'task_tom_speaking',
            moduleType: 'speaking',
            title: 'Speaking Part 2 AI Cue Card',
            description:
                'Record 2-minute response & get instant AI pronunciation and lexical feedback.',
            durationMinutes: 10,
            targetObjective: 'Achieve Band 7.5 fluency & minimal pause time',
            isCompleted: false,
            actionRoute: '/speaking',
          ),
          DailyTaskModel(
            id: 'task_tom_reading',
            moduleType: 'reading',
            title: 'Academic Reading Passage',
            description:
                'Solve passage exercises focusing on True/False/Not Given statement differentiation.',
            durationMinutes: 15,
            targetObjective: 'Complete passage under 18 minutes',
            isCompleted: false,
            actionRoute: '/reading',
          ),
        ],
        totalEstimatedMinutes: 35,
        completedTasksCount: 0,
        totalTasksCount: 3,
        completionPercentage: 0.0,
      ),
    );
  }

  @override
  Future<AchievementMotivationOverviewModel> fetchMotivationOverview() async {
    try {
      final response = await _apiClient.get('/api/v1/motivation/overview');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AchievementMotivationOverviewModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('[DashboardRemoteDataSource] fetchMotivationOverview remote call failed: $e, using local fallback.');
    }
    return _buildLocalFallbackMotivation();
  }

  AchievementMotivationOverviewModel _buildLocalFallbackMotivation() {
    final todayDate = DateTime.now();
    final todayWeekday = todayDate.weekday; // 1 = Mon, 7 = Sun
    final daysNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final weeklyBreakdown = List.generate(7, (index) {
      final dNumber = index + 1;
      final startOfWeek = todayDate.subtract(Duration(days: todayWeekday - 1));
      final d = startOfWeek.add(Duration(days: index));
      final isToday = dNumber == todayWeekday;
      final isFuture = dNumber > todayWeekday;

      return DayStreakInfoModel(
        day: daysNames[index],
        date: d.toIso8601String().split('T')[0],
        isActive: false,
        isToday: isToday,
        isFuture: isFuture,
        isFrozen: false,
      );
    });

    return AchievementMotivationOverviewModel(
      streakInfo: StreakInfoModel(
        streakCount: 0,
        isActiveToday: false,
        lastActiveDate: null,
        streakFreezeCount: 1,
        streakFreezeAvailable: true,
        lastFreezeUsedDate: null,
        freezeProtectedYesterday: false,
        weeklyBreakdown: weeklyBreakdown,
        weeklyActiveDaysCount: 0,
      ),
      unlockedBadges: const [],
      lockedBadges: const [],
      motivationalCards: const [],
    );
  }

  @override
  Future<bool> activateStreakFreeze() async {
    try {
      final response = await _apiClient.post('/api/v1/daily-quest/freeze', {});
      if (response.statusCode == 200) {
        return true;
      }
    } catch (e) {
      debugPrint('[DashboardRemoteDataSource] activateStreakFreeze remote call failed: $e, using local fallback.');
      return true;
    }
    return false;
  }

  @override
  Future<DailyQuestResponseModel> fetchDailyQuestToday() async {
    try {
      final response = await _apiClient.get('/api/v1/daily-quest/today');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return DailyQuestResponseModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('[DashboardRemoteDataSource] fetchDailyQuestToday remote call failed: $e, using local fallback.');
    }
    return _buildLocalFallbackQuest();
  }

  @override
  Future<DailyQuestResponseModel> completeDailyQuest() async {
    try {
      final response = await _apiClient.post('/api/v1/daily-quest/complete', {});
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return DailyQuestResponseModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('[DashboardRemoteDataSource] completeDailyQuest remote call failed: $e, using local fallback.');
    }
    return _buildLocalFallbackQuest(isCompleted: true);
  }

  DailyQuestResponseModel _buildLocalFallbackQuest({bool isCompleted = false}) {
    final now = DateTime.now();
    final isListeningDay = now.day.isEven;
    final todayWeekday = now.weekday; // 1 = Monday, 7 = Sunday
    final daysNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final weeklyBreakdown = List.generate(7, (index) {
      final dNumber = index + 1;
      final isToday = dNumber == todayWeekday;
      final isFuture = dNumber > todayWeekday;
      final isActive = isToday && isCompleted;

      return DayStreakInfoModel(
        day: daysNames[index],
        date: now.subtract(Duration(days: todayWeekday - dNumber)).toIso8601String().split('T')[0],
        isActive: isActive,
        isToday: isToday,
        isFuture: isFuture,
        isFrozen: false,
      );
    });

    return DailyQuestResponseModel(
      quest: DailyQuestModel(
        id: 'local_${now.toIso8601String().split('T')[0]}',
        date: now.toIso8601String().split('T')[0],
        questType: isListeningDay ? 'listening' : 'reading',
        title: isListeningDay ? '1 Listening Test' : '1 Reading Test',
        subtitle: isListeningDay ? 'Section 1 Practice • ~12 mins' : 'Academic Passage • ~15 mins',
        targetId: '',
        actionRoute: isListeningDay ? '/listening' : '/reading',
        isCompleted: isCompleted,
      ),
      streak: StreakInfoModel(
        streakCount: isCompleted ? 1 : 0,
        isActiveToday: isCompleted,
        lastActiveDate: isCompleted ? now.toIso8601String().split('T')[0] : null,
        streakFreezeCount: 1,
        streakFreezeAvailable: true,
        lastFreezeUsedDate: null,
        freezeProtectedYesterday: false,
        weeklyBreakdown: weeklyBreakdown,
        weeklyActiveDaysCount: isCompleted ? 1 : 0,
      ),
    );
  }
}
