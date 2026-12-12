import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

enum DSChoiceOptionResult { correct, incorrect, missed }

class DSChoiceOptionTile extends StatelessWidget {
  const DSChoiceOptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.isSelected,
    this.label,
    this.result,
    this.onTap,
  });

  final int index;
  final String text;
  final bool isSelected;
  final String? label;
  final DSChoiceOptionResult? result;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final (accent, badgeTextColor, icon) = switch (result) {
      DSChoiceOptionResult.correct => (
        AppColors.success,
        AppColors.pureWhite,
        Icons.check_rounded,
      ),
      DSChoiceOptionResult.incorrect => (
        AppColors.danger,
        AppColors.pureWhite,
        Icons.close_rounded,
      ),
      DSChoiceOptionResult.missed => (
        AppColors.warning,
        AppColors.pitchBlack,
        Icons.priority_high_rounded,
      ),
      null => (
        isSelected ? theme.colorScheme.primary : null,
        theme.colorScheme.onPrimary,
        null,
      ),
    };
    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final surface = isDark ? AppColors.darkSurfaceVariant : AppColors.pureWhite;
    final badgeBackground = isDark
        ? AppColors.pureWhite.withValues(alpha: 0.08)
        : AppColors.pitchBlack.withValues(alpha: 0.05);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: isSelected,
        child: Material(
          color: accent == null
              ? surface
              : Color.alphaBlend(accent.withValues(alpha: 0.12), surface),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: accent ?? border,
              width: isSelected || result == DSChoiceOptionResult.correct
                  ? 1.8
                  : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent ?? badgeBackground,
                    ),
                    child: icon == null
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label ?? String.fromCharCode(0x41 + index),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: accent == null
                                    ? textColor
                                    : badgeTextColor,
                              ),
                            ),
                          )
                        : Icon(icon, color: badgeTextColor, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: textColor,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
