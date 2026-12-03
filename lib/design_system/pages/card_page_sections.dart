part of 'card_page.dart';

extension _DSCardPageSections on _DSCardPageState {
  Widget _buildMatrixRow(
    BuildContext context, {
    required String title,
    required String badge,
    required DSCardVariant variant,
    required String description,
  }) {
    final isDark = widget.themeController.isDarkMode;

    return DSCard(
      variant: variant,
      onTap: () {},
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: AppTypography.h3.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
          DSBadge(label: badge, variant: DSBadgeVariant.primary),
        ],
      ),
      body: Text(
        description,
        style: AppTypography.bodyMd.copyWith(
          color: isDark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          DSButton(
            text: 'Investigate',
            variant: DSButtonVariant.ghost,
            size: DSButtonSize.sm,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildCodeSnippet(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final code =
        '''
DSCard(
  variant: DSCardVariant.${_selectedVariant.name},
  ${_isClickable ? "onTap: () {\n    // Handle tap\n  }," : ""}
  header: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text('$_cardTitle'),
      const DSBadge(label: 'PART 2'),
    ],
  ),
  body: Text('$_cardBody'),
  footer: DSButton(
    text: 'Action',
    onPressed: () {},
  ),
)
''';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Generated Flutter Code',
              style: AppTypography.h2.copyWith(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            DSButton(
              text: 'Copy Code',
              variant: DSButtonVariant.outline,
              size: DSButtonSize.sm,
              leftIcon: const Icon(Icons.copy_rounded, size: 14),
              onPressed: () => DSSnackbar.show(
                context,
                message: 'Card code copied to clipboard!',
                variant: DSSnackbarVariant.success,
              ),
            ),
          ],
        ),
        AppSpacing.gapVerticalMd,
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface
                : AppColors.darkSurfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: SelectableText(
            code,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: AppColors.accentSky,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
