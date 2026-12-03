import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../demos/grammar_diagnostics_demo.dart';
import '../demos/ielts_reading_demo.dart';
import '../demos/listening_demo.dart';
import '../demos/rich_markdown_demo.dart';
import '../demos/sentence_builder_demo.dart';
import '../demos/speaking_demo.dart';
import '../demos/sponsored_ads_demo.dart';
import '../demos/word_lookup_demo.dart';
import '../demos/writing_task1_demo.dart';
import '../demos/writing_task2_demo.dart';
import '../lab_category.dart';

/// Hosts inline previews, including the passage reader used by the activity hub.
class LabCategoryDetailScreen extends StatefulWidget {
  final LabCategory category;
  final VoidCallback? onBack;

  const LabCategoryDetailScreen({
    super.key,
    required this.category,
    this.onBack,
  });

  @override
  State<LabCategoryDetailScreen> createState() =>
      _LabCategoryDetailScreenState();
}

// Keep demo state on the detail route so changing categories preserves answers,
// editor text, and the word lookup history shared by several previews.
class _LabCategoryDetailScreenState extends State<LabCategoryDetailScreen>
    with
        SponsoredAdsDemo<LabCategoryDetailScreen>,
        ListeningDemo<LabCategoryDetailScreen>,
        GrammarDiagnosticsDemo<LabCategoryDetailScreen>,
        SpeakingDemo<LabCategoryDetailScreen>,
        WritingTask2Demo<LabCategoryDetailScreen>,
        WritingTask1Demo<LabCategoryDetailScreen>,
        IeltsReadingDemo<LabCategoryDetailScreen>,
        SentenceBuilderDemo<LabCategoryDetailScreen>,
        RichMarkdownDemo<LabCategoryDetailScreen>,
        WordLookupDemo<LabCategoryDetailScreen> {
  int _savedCount = 0;

  @override
  void initState() {
    super.initState();
    _savedCount = WordLookupDictionaryService().savedWordsCount;
  }

  void _onWordSaved(WordLookupInfo info, bool isSaved) {
    setState(() {
      _savedCount = isSaved
          ? _savedCount + 1
          : (_savedCount > 0 ? _savedCount - 1 : 0);
    });
  }

  void _navigateToScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: widget.category.accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.category.icon,
                color: widget.category.accentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.category.label,
                style: AppTypography.h3.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (widget.onBack != null) {
              widget.onBack!();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        elevation: 0,
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        actions: [
          if (widget.category.standaloneScreen != null) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: DSButton(
                text: 'Launch Tool →',
                variant: DSButtonVariant.ghost,
                size: DSButtonSize.sm,
                onPressed: () =>
                    _navigateToScreen(widget.category.standaloneScreen!),
              ),
            ),
          ] else if (widget.category == LabCategory.lookupWords) ...[
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bookmark_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Saved: $_savedCount',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCategoryHeader(
              title: widget.category.title,
              subtitle: widget.category.subtitle,
              category: widget.category,
              badgeText: widget.category.badgeText,
              isDark: isDark,
              onOpenFull: widget.category.standaloneScreen != null
                  ? () => _navigateToScreen(widget.category.standaloneScreen!)
                  : null,
            ),
            const SizedBox(height: 16),
            _buildCategoryBody(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBody(bool isDark) {
    switch (widget.category) {
      case LabCategory.all:
      case LabCategory.lookupWords:
        return buildWordLookupDemo(isDark, onWordSaved: _onWordSaved);
      case LabCategory.ieltsTestingLab:
        return buildIeltsReadingDemo(
          isDark,
          onWordTap: recordWordLookup,
          onWordSaved: _onWordSaved,
          navigateToScreen: _navigateToScreen,
        );
      case LabCategory.writingTask1Lab:
        return buildWritingTask1Demo(
          isDark,
          navigateToScreen: _navigateToScreen,
        );
      case LabCategory.writingLab:
        return buildWritingTask2Demo(
          isDark,
          navigateToScreen: _navigateToScreen,
        );
      case LabCategory.richMarkdown:
        return buildRichMarkdownDemo(
          isDark,
          onWordTap: recordWordLookup,
          onWordSaved: _onWordSaved,
          navigateToScreen: _navigateToScreen,
        );
      case LabCategory.sentenceBuilder:
        return buildSentenceBuilderDemo(isDark);
      case LabCategory.speakingLab:
        return buildSpeakingDemo(isDark);
      case LabCategory.grammarDiagnostics:
        return buildGrammarDiagnosticsDemo(isDark);
      case LabCategory.listeningLab:
        return buildListeningDemo(
          isDark,
          onWordTap: recordWordLookup,
          onWordSaved: _onWordSaved,
        );
      case LabCategory.sponsoredAds:
        return buildSponsoredAdsDemo(isDark);
    }
  }

  Widget _buildCategoryHeader({
    required String title,
    required String subtitle,
    required LabCategory category,
    required String badgeText,
    required bool isDark,
    VoidCallback? onOpenFull,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(category.icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: AppTypography.h2.copyWith(
                  fontSize: 17,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (onOpenFull != null) ...[
              DSButton(
                text: 'Launch Tool →',
                variant: DSButtonVariant.ghost,
                size: DSButtonSize.sm,
                onPressed: onOpenFull,
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12.5,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
