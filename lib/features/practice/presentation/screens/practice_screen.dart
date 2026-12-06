import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/datasources/ielts_practice_test_remote_datasource.dart';
import '../../domain/entities/ielts_practice_test.dart';
import '../../../grammar/presentation/providers/grammar_provider.dart';
import '../../../grammar/data/repositories/grammar_repository_impl.dart';
import '../../../grammar/domain/entities/grammar_topic.dart';
import '../../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import '../../../grammar/presentation/widgets/general_lessons_carousel_widget.dart';
import '../../../dashboard/presentation/widgets/essential_vocabularies_section_widget.dart';
import '../../../dashboard/presentation/widgets/grammar_banner_carousel_widget.dart';
import '../widgets/ielts_exam_tests_section_widget.dart';
import 'vocabulary_roadmap_screen.dart';

/// Practice Screen featuring Grammar Roadmap, IELTS vocabulary and practice tests.
/// Styled using the global ThemeData and AppColors design tokens.
/// Supports pull-to-refresh to dynamically refresh grammar topics and practice data.
class PracticeScreen extends StatefulWidget {
  final GrammarProvider? grammarProvider;
  final Future<void> Function()? onRefresh;
  final ScrollController? scrollController;
  final ValueChanged<WidgetBuilder?>? onPracticePaused;

  const PracticeScreen({
    super.key,
    this.grammarProvider,
    this.onRefresh,
    this.scrollController,
    this.onPracticePaused,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late GrammarProvider _grammarProvider;
  bool _isLocalGrammarProvider = false;
  List<IeltsPracticeTest> _practiceTests = [];
  Future<void>? _practiceTestsLoad;
  bool _practiceTestsLoadFailed = false;
  List<GrammarTopic> _vocabularyTopics = [];

  @override
  void initState() {
    super.initState();
    if (widget.grammarProvider != null) {
      _grammarProvider = widget.grammarProvider!;
    } else {
      _grammarProvider = GrammarProvider();
      _isLocalGrammarProvider = true;
    }
    _practiceTestsLoad = _fetchPracticeTests();
    _loadVocabularyTopics();
  }

  @override
  void didUpdateWidget(covariant PracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.grammarProvider != null &&
        widget.grammarProvider != oldWidget.grammarProvider) {
      if (_isLocalGrammarProvider) {
        _grammarProvider.dispose();
        _isLocalGrammarProvider = false;
      }
      _grammarProvider = widget.grammarProvider!;
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    if (_isLocalGrammarProvider) {
      _grammarProvider.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    if (widget.onRefresh != null) {
      await widget.onRefresh!();
      return;
    }

    await Future.wait([
      _grammarProvider.loadRoadmap(force: true),
      _loadPracticeTests(),
      _loadVocabularyTopics(),
    ]);

    if (mounted &&
        _grammarProvider.errorMessage != null &&
        _grammarProvider.topics.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to refresh practice topics: ${_grammarProvider.errorMessage}',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _loadPracticeTests() {
    final pendingLoad = _practiceTestsLoad;
    if (pendingLoad != null) return pendingLoad;

    final load = _fetchPracticeTests();
    setState(() {
      _practiceTestsLoad = load;
      _practiceTestsLoadFailed = false;
    });
    return load;
  }

  Future<void> _fetchPracticeTests() async {
    try {
      final tests = await IeltsPracticeTestRemoteDataSource().fetchTests();
      if (mounted) setState(() => _practiceTests = tests);
    } catch (_) {
      if (mounted) setState(() => _practiceTestsLoadFailed = true);
    } finally {
      if (mounted) setState(() => _practiceTestsLoad = null);
    }
  }

  Future<void> _loadVocabularyTopics() async {
    try {
      final topics = await GrammarRepositoryImpl().getTopicsByType(
        'vocabulary',
      );
      if (mounted) setState(() => _vocabularyTopics = topics);
    } catch (_) {
      // The roadmap screen provides the retry/error state.
    }
  }

  void _navigateTo(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Practice',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: -0.4,
          ),
        ),
        centerTitle: false,
        backgroundColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          key: const Key('practice_screen_refresh_indicator'),
          onRefresh: _handleRefresh,
          color: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surface,
          displacement: 40,
          edgeOffset: 0,
          child: SingleChildScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 12, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. App Store Inspired Grammar Featured Hero Carousel
                GrammarBannerCarouselWidget(
                  horizontalPadding: 16,
                  provider: _grammarProvider,
                  onSeeAllTap: () => _navigateTo(
                    context,
                    GrammarRoadmapScreen(provider: _grammarProvider),
                  ),
                ),
                const SizedBox(height: 24),

                // General writing, speaking, and custom lesson categories.
                const GeneralLessonsCarouselWidget(horizontalPadding: 16),
                const SizedBox(height: 24),

                // 3. Vocabularies Section (Structured topics with rich markdown lessons)
                EssentialVocabulariesSectionWidget(
                  topics: _vocabularyTopics,
                  horizontalPadding: 16,
                  onSeeAllTap: () =>
                      _navigateTo(context, const VocabularyRoadmapScreen()),
                ),
                const SizedBox(height: 24),

                IeltsExamTestsSectionWidget(
                  testItems: _practiceTests,
                  onPracticePaused: widget.onPracticePaused,
                  isLoading: _practiceTestsLoad != null,
                  onRetry: _practiceTestsLoadFailed ? _loadPracticeTests : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
