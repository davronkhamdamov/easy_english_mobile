import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../design_system/components/badge/ds_badge.dart';
import '../../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../../domain/entities/ielts_test_models.dart';

class IeltsPassagePage extends StatelessWidget {
  const IeltsPassagePage({
    super.key,
    required this.test,
    required this.fontSize,
    required this.onWordSaved,
  });

  final IeltsArticleTestData test;
  final double fontSize;
  final void Function(WordLookupInfo info, bool isSaved) onWordSaved;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final markdownTheme = isDark
        ? DSRichMarkdownThemeData.dark(baseFontSize: fontSize)
        : DSRichMarkdownThemeData.light(baseFontSize: fontSize);

    return SingleChildScrollView(
      key: const ValueKey('ielts_passage_scroll_view'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Article Header Card
          _buildArticleHeaderCard(context, isDark),
          const SizedBox(height: 20),

          // Render Rich Markdown Passage
          DSRichMarkdown(
            test.markdownContent,
            themeData: markdownTheme,
            enableInteractiveWordLookup: true,
            showLineNumbers: false,
            onWordSaved: onWordSaved,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildArticleHeaderCard(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.darkSurfaceVariant, AppColors.darkSurface]
              : [AppColors.lightSurfaceVariant, AppColors.lightSurface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: primaryColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              DSBadge(label: test.category, variant: DSBadgeVariant.neutral),
              const Spacer(),
              Icon(
                Icons.schedule_rounded,
                size: 15,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${test.recommendedMinutes} min test',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            test.title,
            style: AppTypography.h2.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            test.subtitle,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
