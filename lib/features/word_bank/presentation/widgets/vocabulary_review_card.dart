import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../state/word_bank_state.dart';

class VocabularyReviewCard extends StatelessWidget {
  const VocabularyReviewCard({
    super.key,
    required this.state,
    required this.isDark,
    required this.palette,
    required this.onStartReview,
  });

  final WordBankState state;
  final bool isDark;
  final AppColorPalette palette;
  final VoidCallback onStartReview;

  @override
  Widget build(BuildContext context) {
    final hasDue = state.dueTodayCount > 0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? palette.darkSurface : palette.lightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? palette.darkBorder : palette.lightBorder,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.style_rounded,
                size: 20,
                color: isDark ? palette.darkPrimary : palette.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Vocabulary Review',
                  style: AppTypography.h3.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: isDark
                        ? palette.darkTextPrimary
                        : palette.lightTextPrimary,
                  ),
                ),
              ),
              DSBadge(
                label: '${state.masteredCount} MASTERED',
                variant: DSBadgeVariant.success,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatPill(
                label: 'Total Words',
                value: '${state.totalWordsCount}',
              ),
              const SizedBox(width: 8),
              _buildStatPill(
                label: 'Due Today',
                value: '${state.dueTodayCount}',
                highlight: hasDue,
              ),
              const SizedBox(width: 8),
              _buildStatPill(
                label: 'Retention',
                value: state.totalWordsCount > 0
                    ? '${((state.masteredCount / state.totalWordsCount) * 100).toInt()}%'
                    : '100%',
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: DSButton(
              text: hasDue
                  ? 'Review Due Cards (${state.dueTodayCount})'
                  : 'No cards due',
              variant: hasDue
                  ? DSButtonVariant.primary
                  : DSButtonVariant.outline,
              leftIcon: const Icon(Icons.play_arrow_rounded, size: 18),
              onPressed: hasDue ? onStartReview : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill({
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: isDark
              ? palette.darkSurfaceVariant
              : palette.lightSurfaceVariant,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: highlight
                ? (isDark ? palette.darkPrimary : palette.primary)
                : (isDark ? palette.darkBorder : palette.lightBorder),
            width: highlight ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: highlight
                    ? (isDark ? palette.darkPrimary : palette.primary)
                    : (isDark
                          ? palette.darkTextPrimary
                          : palette.lightTextPrimary),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? palette.darkTextSecondary
                    : palette.lightTextSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
