import '../widgets/learning_progress_model.dart';
import '../../../../design_system/components/loading/test_loading_skeleton.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../design_system/design_system.dart';
import '../../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import 'daily_quest_screen.dart';
import '../../../practice/presentation/screens/practice_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../word_bank/presentation/screens/vocabulary_screen.dart';
import '../../../word_bank/presentation/screens/word_bank_screen.dart';
import '../../../youtube_listening/presentation/screens/youtube_listening_screen.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/entities/daily_quest.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../screens/yearly_activity_screen.dart';
import '../widgets/daily_quests_streak_card.dart';
import '../widgets/dashboard_stat_cards_widget.dart';
import '../widgets/new_dashboard_header_widget.dart';
import '../widgets/skill_activity_progress_card_widget.dart';

/// Easy IELTS Student Dashboard featuring platform-native bottom navigation.
///
/// On iOS, navigation uses the native iOS 26 Liquid Glass tab bar
/// (via [IOS26LiquidGlassNavigationBar]). On Android, a Material 3
/// [NavigationBar] is used.
class DashboardScreen extends StatefulWidget {
  final DashboardRepository? repository;
  final int initialIndex;

  const DashboardScreen({super.key, this.repository, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardRepository _repository;
  DailyQuestData? _dailyQuestData;
  bool _questLoading = true;
  bool _questLoadFailed = false;
  DashboardStats? _dashboardStats;
  late int _currentIndex;

  /// Scroll controller for the active screen — forwarded to native for
  /// tab-bar minimise-on-scroll.
  final ScrollController _dashboardScrollController = ScrollController();

  /// Bottom inset from the native tab bar (updated dynamically).
  double _nativeTabBarInset = 100;

  /// iOS 26 native tab items (SF Symbols).
  static const _ios26NavItems = [
    IOS26NavigationItem(
      id: 'home',
      sfSymbolName: 'house',
      selectedSfSymbolName: 'house.fill',
      label: 'Home',
    ),
    IOS26NavigationItem(
      id: 'practice',
      sfSymbolName: 'doc.text',
      selectedSfSymbolName: 'doc.text.fill',
      label: 'Practice',
    ),
    IOS26NavigationItem(
      id: 'vocabulary',
      sfSymbolName: 'character.book.closed',
      selectedSfSymbolName: 'character.book.closed.fill',
      label: 'Vocabulary',
    ),
    IOS26NavigationItem(
      id: 'textlab',
      sfSymbolName: 'quote.bubble',
      selectedSfSymbolName: 'quote.bubble.fill',
      label: 'Text Lab',
    ),
    IOS26NavigationItem(
      id: 'youlisten',
      sfSymbolName: 'headphones',
      selectedSfSymbolName: 'headphones',
      label: 'YouListen',
    ),
    IOS26NavigationItem(
      id: 'profile',
      sfSymbolName: 'person',
      selectedSfSymbolName: 'person.fill',
      label: 'Profile',
    ),
  ];

  /// Android Material navigation items.
  final List<FloatingNavItem> _androidNavItems = const [
    FloatingNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    FloatingNavItem(
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
      label: 'Practice',
    ),
    FloatingNavItem(
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
      label: 'Vocabulary',
    ),
    FloatingNavItem(
      icon: Icons.text_snippet_outlined,
      activeIcon: Icons.text_snippet_rounded,
      label: 'Text Lab',
    ),
    FloatingNavItem(
      icon: Icons.headphones_outlined,
      activeIcon: Icons.headphones_rounded,
      label: 'YouListen',
    ),
    FloatingNavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? DashboardRepositoryImpl();
    _currentIndex =
        widget.initialIndex < _ios26NavItems.length ? widget.initialIndex : 0;

    _loadDailyQuest();
    _loadDashboardStats();

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      _setupNativeTabBarListener();
    }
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
      final stats = await _repository.fetchDashboardStats();
      if (mounted) setState(() => _dashboardStats = stats);
    } catch (_) {
      // Keep placeholders instead of presenting fabricated progress values.
    }
  }

  void _setupNativeTabBarListener() {
    // Listen for tab-bar geometry changes to update bottom padding
    IOS26NavigationPlatform.instance.onTabBarFrameChanged = (geo) {
      if (mounted) {
        setState(() => _nativeTabBarInset = geo.height);
      }
    };
    // Request initial geometry
    IOS26NavigationPlatform.instance.getTabBarFrame().then((geo) {
      if (mounted && geo != null) {
        setState(() => _nativeTabBarInset = geo.height);
      }
    });
  }

  @override
  void dispose() {
    _dashboardScrollController.dispose();
    super.dispose();
  }

  Widget _buildBody({required bool isIOS}) {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardCanvasContent(isIOS: isIOS);
      case 1:
        return const PracticeScreen();
      case 2:
        return const VocabularyScreen();
      case 3:
        return const InteractiveTextPlaygroundScreen();
      case 4:
        return Padding(
          padding: EdgeInsets.only(bottom: isIOS ? _nativeTabBarInset : 0),
          child: const YoutubeListeningScreen(showBackButton: false),
        );
      case 5:
        return _buildProfileContent();
      default:
        return _buildDashboardCanvasContent(isIOS: isIOS);
    }
  }

  Widget _buildDashboardCanvasContent({required bool isIOS}) {
    final theme = Theme.of(context);
    // On iOS, bottom padding is dynamically informed by the native tab bar.
    final bottomPad = isIOS ? _nativeTabBarInset + 16 : 16.0;

    return SafeArea(
      bottom: false, // Let content extend behind the glass tab bar
      child: RefreshIndicator(
        color: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surface,
        onRefresh: () async {
          await Future.wait([_loadDailyQuest(), _loadDashboardStats()]);
          if (mounted) setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: isIOS ? _dashboardScrollController : null,
          padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Profile avatar & name, "Hello, NAME", & notification bell
            const NewDashboardHeaderWidget(),
            const SizedBox(height: 16),

            if (kDebugMode) ...[
              LearningProgressModel(stats: _dashboardStats),
              const SizedBox(height: 14),
            ],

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

            // Compact mastery totals below the daily quest.
            DashboardStatCardsWidget(
              grammarCount: _dashboardStats?.learnedGrammarCount.toString() ?? '—',
              grammarUnit: 'topics',
              grammarTitle: 'Learned Grammar',
              grammarSubtitle: 'Mastered topics',
              vocabCount: _dashboardStats?.learnedVocabularyCount.toString() ?? '—',
              vocabUnit: 'words',
              vocabTitle: 'Learned Vocabularies',
              vocabSubtitle: 'Mastered words',
              onGrammarTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const GrammarRoadmapScreen()),
                );
              },
              onVocabTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const WordBankScreen()),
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
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return const ProfileScreen();
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;

    if (isIOS) {
      // ── iOS: Native Liquid Glass tab bar floating over content ──
      return Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey<int>(_currentIndex),
                  child: _buildBody(isIOS: true),
                ),
              ),
            ),
            IOS26LiquidGlassNavigationBar(
              items: _ios26NavItems,
              selectedIndex: _currentIndex,
              onSelected: (index) => setState(() => _currentIndex = index),
              onGeometryChanged: (geo) {
                if (mounted) setState(() => _nativeTabBarInset = geo.height);
              },
            ),
          ],
        ),
      );
    }

    // ── Android: Material 3 NavigationBar ──
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _buildBody(isIOS: false),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) =>
            setState(() => _currentIndex = index),
        destinations: _androidNavItems.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.activeIcon ?? item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}
