part of 'tokens_page.dart';

extension _DSTokensPageColors on _DSTokensPageState {
  Widget _buildColorPalette(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final palette = widget.themeController.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Color Token Swatches',
          style: AppTypography.h2.copyWith(color: primaryText),
        ),
        AppSpacing.gapVerticalSm,
        Text(
          'Click any color tile to copy its HEX value.',
          style: AppTypography.bodyMd.copyWith(color: secondaryText),
        ),
        AppSpacing.gapVerticalLg,
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: (isDark ? palette.darkPrimary : palette.primary)
                      .withValues(alpha: isDark ? .15 : .1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Icon(
                  Icons.palette_outlined,
                  size: 22,
                  color: isDark ? palette.darkPrimary : palette.primary,
                ),
              ),
              AppSpacing.gapHorizontalMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          palette.name,
                          style: AppTypography.h3.copyWith(
                            color: primaryText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        AppSpacing.gapHorizontalSm,
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs + 2,
                            vertical: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.lightSurfaceVariant,
                            borderRadius: BorderRadius.circular(AppSpacing.xs),
                          ),
                          child: Text(
                            palette.badge,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      palette.description,
                      style: AppTypography.caption.copyWith(
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              DSButton(
                text: 'Switch Palette',
                size: DSButtonSize.sm,
                variant: DSButtonVariant.outline,
                onPressed: () => ColorPaletteSelectorSheet.show(context),
              ),
            ],
          ),
        ),
        AppSpacing.gapVerticalLg,
        _buildSwatchSection(
          context,
          'Brand Accent Tokens',
          _brandSwatches,
          primaryText,
        ),
        AppSpacing.gapVerticalLg,
        _buildSwatchSection(
          context,
          'Status & Feedback Tokens',
          _statusSwatches,
          primaryText,
        ),
        AppSpacing.gapVerticalLg,
        _buildSwatchSection(
          context,
          'Surface & Border Tokens (${isDark ? 'Dark Theme Active' : 'Light Theme Active'})',
          isDark ? _darkSurfaceSwatches : _lightSurfaceSwatches,
          primaryText,
        ),
      ],
    );
  }

  Widget _buildSwatchSection(
    BuildContext context,
    String title,
    List<_ColorToken> tokens,
    Color titleColor,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: AppTypography.h3.copyWith(color: titleColor)),
      AppSpacing.gapVerticalMd,
      Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: tokens
            .map((token) => _buildColorSwatch(context, token))
            .toList(),
      ),
    ],
  );

  Widget _buildColorSwatch(BuildContext context, _ColorToken token) =>
      GestureDetector(
        onTap: () => DSSnackbar.show(
          context,
          message: 'Copied ${token.name} (${token.hex}) to clipboard',
          variant: DSSnackbarVariant.info,
        ),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            width: 170,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: token.color,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: AppColors.pitchBlack.withValues(alpha: .12),
              ),
              boxShadow: AppShadows.sm(false),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  token.name,
                  style: AppTypography.label.copyWith(
                    fontSize: 13,
                    color: token.useDarkText
                        ? AppColors.pitchBlack
                        : AppColors.pureWhite,
                  ),
                ),
                AppSpacing.gapVerticalMd,
                Text(
                  token.hex,
                  style: AppTypography.caption.copyWith(
                    fontFamily: 'monospace',
                    color:
                        (token.useDarkText
                                ? AppColors.pitchBlack
                                : AppColors.pureWhite)
                            .withValues(alpha: token.useDarkText ? .54 : .7),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _ColorToken {
  const _ColorToken(
    this.name,
    this.color,
    this.hex, {
    this.useDarkText = false,
  });
  final String name;
  final Color color;
  final String hex;
  final bool useDarkText;
}

const _brandSwatches = [
  _ColorToken('Primary', AppColors.primary, '#6366F1'),
  _ColorToken('Primary Hover', AppColors.primaryHover, '#4F46E5'),
  _ColorToken(
    'Primary Light',
    AppColors.primaryLight,
    '#EEF2FF',
    useDarkText: true,
  ),
  _ColorToken('Secondary', AppColors.secondary, '#0EA5E9'),
  _ColorToken(
    'Secondary Light',
    AppColors.secondaryLight,
    '#E0F2FE',
    useDarkText: true,
  ),
];
const _statusSwatches = [
  _ColorToken('Success', AppColors.success, '#10B981'),
  _ColorToken(
    'Success Light',
    AppColors.successLight,
    '#ECFDF5',
    useDarkText: true,
  ),
  _ColorToken('Warning', AppColors.warning, '#F59E0B'),
  _ColorToken(
    'Warning Light',
    AppColors.warningLight,
    '#FFFBEB',
    useDarkText: true,
  ),
  _ColorToken('Danger', AppColors.danger, '#EF4444'),
  _ColorToken('Danger Hover', AppColors.dangerHover, '#DC2626'),
  _ColorToken(
    'Danger Light',
    AppColors.dangerLight,
    '#FEF2F2',
    useDarkText: true,
  ),
];
const _darkSurfaceSwatches = [
  _ColorToken('Dark Background', AppColors.darkBackground, '#0B0F19'),
  _ColorToken('Dark Surface', AppColors.darkSurface, '#151D2A'),
  _ColorToken('Dark Surface Variant', AppColors.darkSurfaceVariant, '#1E293B'),
  _ColorToken('Dark Border', AppColors.darkBorder, '#2A364F'),
  _ColorToken('Dark Text Primary', AppColors.darkTextPrimary, '#F8FAFC'),
  _ColorToken('Dark Text Secondary', AppColors.darkTextSecondary, '#94A3B8'),
];
const _lightSurfaceSwatches = [
  _ColorToken(
    'Light Background',
    AppColors.lightBackground,
    '#F8FAFC',
    useDarkText: true,
  ),
  _ColorToken(
    'Light Surface',
    AppColors.lightSurface,
    '#FFFFFF',
    useDarkText: true,
  ),
  _ColorToken(
    'Light Surface Variant',
    AppColors.lightSurfaceVariant,
    '#F1F5F9',
    useDarkText: true,
  ),
  _ColorToken(
    'Light Border',
    AppColors.lightBorder,
    '#E2E8F0',
    useDarkText: true,
  ),
  _ColorToken(
    'Light Text Primary',
    AppColors.lightTextPrimary,
    '#0F172A',
    useDarkText: true,
  ),
  _ColorToken(
    'Light Text Secondary',
    AppColors.lightTextSecondary,
    '#475569',
    useDarkText: true,
  ),
];
