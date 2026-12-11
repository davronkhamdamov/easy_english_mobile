import '../widgets/learning_progress_model.dart';
import '../../../../design_system/components/loading/test_loading_skeleton.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../design_system/design_system.dart';
import '../../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import 'daily_quest_screen.dart';
import '../../../practice/presentation/screens/practice_screen.dart';
import '../../../practice/presentation/screens/practice_tests_list_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../profile/data/datasources/chatgpt_connection_remote_data_source.dart';
import '../../../sentence_builder/presentation/screens/sentence_builder_screen.dart';
import '../../../speaking/presentation/screens/speaking_screen.dart';
import '../../../word_bank/di/word_bank_di.dart';
import '../../../word_bank/domain/repositories/word_bank_repository.dart';
import '../../../word_bank/presentation/screens/flashcard_review_screen.dart';
import '../../../word_bank/presentation/screens/vocabulary_screen.dart';
import '../../../word_bank/presentation/screens/word_bank_screen.dart';
import '../../../youtube_listening/presentation/screens/youtube_listening_screen.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../data/datasources/skill_progress_remote_datasource.dart';
import '../../domain/entities/daily_quest.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/skill_progress.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../screens/yearly_activity_screen.dart';
import 'skill_progress_screen.dart';
import '../widgets/daily_quests_streak_card.dart';
import '../widgets/new_dashboard_header_widget.dart';
import '../widgets/quick_actions_grid_widget.dart';
import '../widgets/skill_activity_progress_card_widget.dart';

/// Easy IELTS student dashboard with a shared bottom navigation bar.
class DashboardScreen extends StatefulWidget {
  final DashboardRepository? repository;
  final WordBankRepository? wordBankRepository;
  final ChatGptConnectionRemoteDataSource? chatGptConnection;
  final int initialIndex;

  const DashboardScreen({
    super.key,
    this.repository,
    this.wordBankRepository,
    this.chatGptConnection,
    this.initialIndex = 0,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with WidgetsBindingObserver {
  late final DashboardRepository _repository;
  late final WordBankRepository _wordBankRepository;
  late final _chatGptConnection =
      widget.chatGptConnection ?? ChatGptConnectionRemoteDataSource();
  bool? _chatGptLinked;
  bool _checkingChatGptLink = false;
  DailyQuestData? _dailyQuestData;
  bool _questLoading = true;
  bool _questLoadFailed = false;
  DashboardStats? _dashboardStats;
  int? _wordBankCount;
  int? _reviewDueCount;
  WidgetBuilder? _pausedPractice;
  late int _currentIndex;

  static const _allDestinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.assignment_outlined),
      selectedIcon: Icon(Icons.assignment_rounded),
      label: 'Practice',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book_rounded),
      label: 'Vocabulary',
    ),
    NavigationDestination(
      icon: Icon(Icons.science_outlined),
      selectedIcon: Icon(Icons.science_rounded),
      label: 'Experiment',
    ),
    NavigationDestination(
      icon: Icon(Icons.headphones_outlined),
      selectedIcon: Icon(Icons.headphones_rounded),
      label: 'YouListen',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  ];

  static const _visibleTabIndices = [0, 1, 2, if (!kReleaseMode) 3, 4, 5];
  static final _destinations = [
    for (final index in _visibleTabIndices) _allDestinations[index],
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _repository = widget.repository ?? DashboardRepositoryImpl();
    _wordBankRepository =
        widget.wordBankRepository ?? WordBankDI.createRepository();
    final initialIndex = widget.initialIndex;
    _currentIndex = _visibleTabIndices.contains(initialIndex)
        ? initialIndex
        : 0;

    _loadDailyQuest();
    _loadDashboardStats();
    _loadWordBankCount();
    _loadReviewDueCount();
    _loadChatGptLinkStatus();
  }

  Future<void> _loadChatGptLinkStatus() async {
    if (_checkingChatGptLink) return;
    _checkingChatGptLink = true;
    try {
      final linked = await _chatGptConnection.isLinked();
      if (mounted && linked != _chatGptLinked) {
        setState(() => _chatGptLinked = linked);
      }
    } catch (_) {
      // Keep the last verified status if the connection check fails.
    } finally {
      _checkingChatGptLink = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadChatGptLinkStatus();
  }

  Future<void> _loadDailyQuest() async {
    if (mounted) setState(() { _questLoading = true; _questLoadFailed = false; });
    try {
      final data = await _repository.fetchDailyQuestToday();
      if (mounted) {
        setState(() {
          _dailyQuestData = data;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _questLoadFailed = true);
    } finally {
      if (mounted) setState(() => _questLoading = false);
    }
  }

  Future<void> _openDailyQuest() async {
    final quest = _dailyQuestData;
    if (quest == null || quest.paperId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Daily quest is unavailable. Please refresh and try again.')),
      );
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DailyQuestScreen(quest: quest),
    ));
    if (mounted) await Future.wait([_loadDailyQuest(), _loadDashboardStats()]);
  }

  Future<void> _loadDashboardStats() async {
    try {
      await _refreshSkillProgress();
    } catch (_) {
      // Keep placeholders instead of presenting fabricated progress values.
    }
  }

  Future<SkillProgress?> _refreshSkillProgress() async {
    final stats = await _repository.fetchDashboardStats();
    if (mounted) setState(() => _dashboardStats = stats);
    return stats.skillProgress;
  }

  Future<void> _openSkillProgress() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SkillProgressScreen(
        initialProgress: _dashboardStats?.skillProgress,
        loadProgress: _refreshSkillProgress,
        recordBand: SkillProgressRemoteDataSource().recordBand,
      ),
    ));
    if (mounted) await _loadDashboardStats();
  }

  Future<void> _loadWordBankCount() async {
    try {
      final items = await _wordBankRepository.getWordBankItems();
      if (mounted) setState(() => _wordBankCount = items.length);
    } catch (_) {
      // Keep the last known count when the Word Bank is unavailable.
    }
  }

  Future<void> _loadReviewDueCount() async {
    try {
      final due = await _wordBankRepository.getDueFlashcards();
      if (mounted) setState(() => _reviewDueCount = due.length);
    } catch (_) {
      // Keep the last known count when the review queue is unavailable.
    }
  }

  void _savePausedPractice(WidgetBuilder? exercise) {
    _pausedPractice = exercise;
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
    if (index == 0) {
      _loadChatGptLinkStatus();
      _loadDashboardStats();
      _loadWordBankCount();
      _loadReviewDueCount();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardCanvasContent();
      case 1:
        return PracticeScreen(onPracticePaused: _savePausedPractice);
      case 2:
        return const VocabularyScreen();
      case 3:
        return const InteractiveTextPlaygroundScreen();
      case 4:
        return const YoutubeListeningScreen(showBackButton: false);
      case 5:
        return _buildProfileContent();
      default:
        return _buildDashboardCanvasContent();
    }
  }

  Widget _buildDashboardCanvasContent() {
    final theme = Theme.of(context);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surface,
        onRefresh: () async {
          await Future.wait([
            _loadDailyQuest(),
            _loadDashboardStats(),
            _loadWordBankCount(),
            _loadReviewDueCount(),
            _loadChatGptLinkStatus(),
          ]);
          if (mounted) setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Profile avatar & name, "Hello, NAME", & notification bell
            const NewDashboardHeaderWidget(),
            const SizedBox(height: 16),
            if (_chatGptLinked == false) ...[
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.link),
                  title: const Text('Link ChatGPT to save practice reports'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _selectTab(5),
                ),
              ),
              const SizedBox(height: 14),
            ],

            LearningProgressModel(
              progress: _dashboardStats?.skillProgress,
              onTap: _openSkillProgress,
            ),
            const SizedBox(height: 14),

            // Dedicated Daily Quests & Daily Streak Card
            if (_questLoading)
              const TestLoadingSkeleton(compact: true)
            else if (_questLoadFailed || _dailyQuestData == null)
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  const Text('Could not load daily quest.'),
                  TextButton(onPressed: _loadDailyQuest, child: const Text('Retry')),
                ]),
              ))
            else DailyQuestsStreakCard(
              streakCount: _dailyQuestData?.streakInfo.streakCount ?? 0,
              isStreakActiveToday: _dailyQuestData?.streakInfo.isActiveToday ?? false,
              streakFreezeCount: _dailyQuestData?.streakInfo.streakFreezeCount ?? 0,
              weeklyDays: _dailyQuestData?.streakInfo.weeklyBreakdown,
              isCompleted: _dailyQuestData?.isCompleted ?? false,
              questTitle: _dailyQuestData?.title,
              questSubtitle: _dailyQuestData?.subtitle,
              testType: _dailyQuestData != null
                  ? (_dailyQuestData!.questType == 'listening'
                      ? DailyTestQuestType.listening
                      : DailyTestQuestType.reading)
                  : null,
              onReadingTap: _openDailyQuest,
              onListeningTap: _openDailyQuest,
              onStreakTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => YearlyActivityScreen(
                      year: '${_dashboardStats?.activityYear ?? DateTime.now().year}',
                      dailyActivity: _dashboardStats?.dailyActivity ?? const [],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),

            // Card 2: Activity Matrix Progress Card
            SkillActivityProgressCardWidget(
              title: 'Learning activity',
              dailyActivity: _dashboardStats?.dailyActivity ?? const [],
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => YearlyActivityScreen(
                      year:
                          '${_dashboardStats?.activityYear ?? DateTime.now().year}',
                      dailyActivity:
                          _dashboardStats?.dailyActivity ?? const [],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            QuickActionsGridWidget(
              maxLabelLines: 2,
              modules: [
                const QuickActionModuleData(
                  key: 'sentence',
                  label: 'Sentence Builder',
                  icon: Icons.extension_outlined,
                ),
                QuickActionModuleData(
                  key: 'word_bank',
                  label: 'Word Bank',
                  icon: Icons.style_outlined,
                  count: _wordBankCount?.toString() ?? '—',
                ),
                QuickActionModuleData(
                  key: 'learned_words',
                  label: 'Learned Words',
                  icon: Icons.menu_book_outlined,
                  count:
                      _dashboardStats?.learnedVocabularyCount.toString() ?? '—',
                ),
                QuickActionModuleData(
                  key: 'learned_grammar',
                  label: 'Learned Grammar',
                  icon: Icons.spellcheck_rounded,
                  count: _dashboardStats?.learnedGrammarCount.toString() ?? '—',
                ),
                QuickActionModuleData(
                  key: 'review_due',
                  label: 'Review Due',
                  icon: Icons.reviews_outlined,
                  count: _reviewDueCount?.toString() ?? '—',
                ),
                const QuickActionModuleData(
                  key: 'continue_practice',
                  label: 'Continue Practice',
                  icon: Icons.play_arrow_rounded,
                ),
                const QuickActionModuleData(
                  key: 'speaking_part_1',
                  label: 'Speaking Part 1',
                  icon: Icons.mic_none_rounded,
                ),
              ],
              onModuleTap: (key) async {
                final screen = switch (key) {
                  'sentence' => const SentenceBuilderScreen(),
                  'word_bank' || 'learned_words' =>
                    WordBankScreen(repository: _wordBankRepository),
                  'learned_grammar' => const GrammarRoadmapScreen(),
                  'review_due' =>
                    FlashcardReviewScreen(repository: _wordBankRepository),
                  'continue_practice' =>
                    _pausedPractice?.call(context) ??
                        PracticeTestsListScreen(
                          onPracticePaused: _savePausedPractice,
                        ),
                  'speaking_part_1' => const SpeakingScreen(),
                  _ => null,
                };
                if (screen != null) {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => screen),
                  );
                  if (!mounted) return;
                  await Future.wait([
                    _loadDashboardStats(),
                    _loadWordBankCount(),
                    _loadReviewDueCount(),
                  ]);
                }
              },
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return ProfileScreen(chatGptLinked: _chatGptLinked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _buildBody(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _visibleTabIndices.indexOf(_currentIndex),
        onDestinationSelected: (index) => _selectTab(_visibleTabIndices[index]),
        destinations: _destinations,
        labelTextStyle: theme.platform == TargetPlatform.iOS
            ? WidgetStateProperty.resolveWith(
                (states) => theme.textTheme.labelMedium?.copyWith(
                  fontSize: 11,
                  letterSpacing: 0,
                  color: states.contains(WidgetState.selected)
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                ),
              )
            : null,
      ),
    );
  }
}
