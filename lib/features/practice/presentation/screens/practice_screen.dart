import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../grammar/presentation/providers/grammar_provider.dart';
import '../../../grammar/presentation/screens/grammar_roadmap_screen.dart';
import '../../../word_bank/presentation/screens/word_bank_screen.dart';
import '../../../dashboard/presentation/widgets/essential_vocabularies_section_widget.dart';
import '../../../dashboard/presentation/widgets/grammar_banner_carousel_widget.dart';
import '../../../youtube_listening/presentation/screens/youtube_listening_screen.dart';
import '../../../youtube_listening/presentation/widgets/youtube_listening_feature_card.dart';
import '../widgets/polysemy_featured_banner_widget.dart';

/// Practice Screen featuring Grammar Roadmap, IELTS Multi-Meaning Vocabularies & YouListen Video Pronunciation.
/// Styled using the global ThemeData and AppColors design tokens.
/// Supports pull-to-refresh to dynamically refresh grammar topics and practice data.
class PracticeScreen extends StatefulWidget {
  final GrammarProvider? grammarProvider;
  final Future<void> Function()? onRefresh;
  final ScrollController? scrollController;

  const PracticeScreen({
    super.key,
    this.grammarProvider,
    this.onRefresh,
    this.scrollController,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late GrammarProvider _grammarProvider;
  bool _isLocalGrammarProvider = false;

  @override
  void initState() {
    super.initState();
    if (widget.grammarProvider != null) {
      _grammarProvider = widget.grammarProvider!;
    } else {
      _grammarProvider = GrammarProvider();
      _isLocalGrammarProvider = true;
    }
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

    await _grammarProvider.loadRoadmap();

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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. App Store Inspired Grammar Featured Hero Carousel
                GrammarBannerCarouselWidget(
                  provider: _grammarProvider,
                  onSeeAllTap: () => _navigateTo(
                    context,
                    GrammarRoadmapScreen(provider: _grammarProvider),
                  ),
                ),
                const SizedBox(height: 24),

                // 2. IELTS Multi-Meaning Vocabulary Practice (Top 100 & 200 MCQ Context Tests)
                const PolysemyFeaturedBannerWidget(),
                const SizedBox(height: 24),

                // 3. App Store Inspired Essential Vocabularies Section
                EssentialVocabulariesSectionWidget(
                  onSeeAllTap: () =>
                      _navigateTo(context, const WordBankScreen()),
                ),
                const SizedBox(height: 24),

                // 4. YouListen YouTube Video & Pronunciation Listening Feature
                YoutubeListeningFeatureCard(
                  onTap: () =>
                      _navigateTo(context, const YoutubeListeningScreen()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
