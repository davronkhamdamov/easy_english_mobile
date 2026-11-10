import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum DSBadgeVariant { primary, success, warning, danger, neutral }

class DSBadge extends StatelessWidget {
  final String label;
  final Widget? icon;
  final DSBadgeVariant variant;
  final bool isOutlined;
  final bool isSmall;

  const DSBadge({
    super.key,
    required this.label,
    this.icon,
    this.variant = DSBadgeVariant.primary,
    this.isOutlined = false,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;
    Color border = AppColors.transparent;

    switch (variant) {
      case DSBadgeVariant.primary:
        bg = AppColors.primaryLight;
        fg = AppColors.primary;
        break;
      case DSBadgeVariant.success:
        bg = AppColors.successLight;
        fg = AppColors.success;
        break;
      case DSBadgeVariant.warning:
        bg = AppColors.warningLight;
        fg = AppColors.warning;
        break;
      case DSBadgeVariant.danger:
        bg = AppColors.dangerLight;
        fg = AppColors.danger;
        break;
      case DSBadgeVariant.neutral:
        bg = isDark
            ? AppColors.darkSurfaceVariant
            : AppColors.lightSurfaceVariant;
        fg = isDark
            ? AppColors.darkTextSecondary
            : AppColors.lightTextSecondary;
        break;
    }

    if (isOutlined) {
      border = fg.withValues(alpha: 0.4);
      bg = AppColors.transparent;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 5.0 : AppSpacing.sm,
        vertical: isSmall ? 1.0 : AppSpacing.xs - 1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: border != AppColors.transparent
            ? Border.all(color: border, width: isSmall ? 0.9 : 1.2)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconTheme(
              data: IconThemeData(size: isSmall ? 10 : 12, color: fg),
              child: icon!,
            ),
            SizedBox(width: isSmall ? 3 : 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: isSmall ? 9.5 : 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
