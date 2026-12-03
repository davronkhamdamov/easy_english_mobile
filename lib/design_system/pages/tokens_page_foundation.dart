part of 'tokens_page.dart';

extension _DSTokensPageFoundation on _DSTokensPageState {
  Widget _buildTypographyScale(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final mutedText = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;
    final tokens = <_TypographyToken>[
      _TypographyToken('Display', '32px', 'Bold', AppTypography.display),
      _TypographyToken('H1 Title', '24px', 'W700', AppTypography.h1),
      _TypographyToken('H2 Title', '20px', 'W600', AppTypography.h2),
      _TypographyToken('H3 Title', '18px', 'W600', AppTypography.h3),
      _TypographyToken('Body Large', '18px', 'Regular', AppTypography.bodyLg),
      _TypographyToken('Body Medium', '16px', 'Regular', AppTypography.bodyMd),
      _TypographyToken('Body Small', '14px', 'Regular', AppTypography.bodySm),
      _TypographyToken('Caption', '12px', 'Regular', AppTypography.caption),
      _TypographyToken('Label', '14px', 'W600', AppTypography.label),
      _TypographyToken('Button', '14px', 'W600', AppTypography.button),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Typography Scale Inspector',
          style: AppTypography.h2.copyWith(color: primaryText),
        ),
        AppSpacing.gapVerticalSm,
        Text(
          'Preview typography hierarchy with custom sample text.',
          style: AppTypography.bodyMd.copyWith(
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        AppSpacing.gapVerticalLg,
        DSInput(
          label: 'Custom Sample Text',
          controller: TextEditingController(text: _sampleTypographyText),
          onChanged: _updateSampleTypographyText,
        ),
        AppSpacing.gapVerticalLg,
        DSCard(
          variant: DSCardVariant.elevated,
          padding: EdgeInsets.zero,
          child: Column(
            children: tokens
                .map(
                  (token) => _buildTypographyRow(
                    token,
                    primaryText,
                    mutedText,
                    isDark,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTypographyRow(
    _TypographyToken token,
    Color primaryText,
    Color mutedText,
    bool isDark,
  ) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        SizedBox(
          width: 140,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                token.name,
                style: AppTypography.label.copyWith(color: AppColors.primary),
              ),
              Text(
                '${token.size} • ${token.weight}',
                style: AppTypography.caption.copyWith(color: mutedText),
              ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            _sampleTypographyText,
            style: token.style.copyWith(color: primaryText),
          ),
        ),
      ],
    ),
  );

  Widget _buildSpacingAndRadii(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    const spacings = [
      _DimensionToken('xxs', 2),
      _DimensionToken('xs', 4),
      _DimensionToken('sm', 8),
      _DimensionToken('md', 16),
      _DimensionToken('lg', 24),
      _DimensionToken('xl', 32),
      _DimensionToken('xxl', 48),
    ];
    const radii = [
      _DimensionToken('radiusSm', 6),
      _DimensionToken('radiusMd', 12),
      _DimensionToken('radiusLg', 18),
      _DimensionToken('radiusXl', 24),
      _DimensionToken('radiusFull', 999),
    ];
    final headingColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spacing Tokens Scale',
          style: AppTypography.h2.copyWith(color: headingColor),
        ),
        AppSpacing.gapVerticalMd,
        DSCard(
          variant: DSCardVariant.elevated,
          child: Column(children: spacings.map(_buildSpacingRow).toList()),
        ),
        AppSpacing.gapVerticalLg,
        Text(
          'Border Radius Tokens Scale',
          style: AppTypography.h2.copyWith(color: headingColor),
        ),
        AppSpacing.gapVerticalMd,
        DSCard(
          variant: DSCardVariant.elevated,
          child: Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: radii.map(_buildRadiusToken).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSpacingRow(_DimensionToken token) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            token.name,
            style: AppTypography.label.copyWith(fontFamily: 'monospace'),
          ),
        ),
        SizedBox(
          width: 80,
          child: Text(
            token.label,
            style: AppTypography.caption.copyWith(
              color: AppColors.mutedGrey,
              fontFamily: 'monospace',
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              height: AppSpacing.md,
              width: token.value,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSpacing.xxs),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildRadiusToken(_DimensionToken token) => Column(
    children: [
      Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(
            token.value > 100 ? 35 : token.value,
          ),
        ),
      ),
      AppSpacing.gapVerticalXs,
      Text(token.name, style: AppTypography.label.copyWith(fontSize: 12)),
      Text(
        token.label,
        style: AppTypography.caption.copyWith(
          color: AppColors.mutedGrey,
          fontSize: 11,
        ),
      ),
    ],
  );

  Widget _buildShadowsAndAnimations(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final headingColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shadows & Elevation Scale',
          style: AppTypography.h2.copyWith(color: headingColor),
        ),
        AppSpacing.gapVerticalMd,
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            _buildShadowBox(isDark, 'Shadow SM', AppShadows.sm(isDark)),
            _buildShadowBox(isDark, 'Shadow MD', AppShadows.md(isDark)),
            _buildShadowBox(isDark, 'Shadow LG', AppShadows.lg(isDark)),
            _buildShadowBox(
              isDark,
              'Primary Glow',
              AppShadows.glow(AppColors.primary, blurRadius: 16),
            ),
            _buildShadowBox(
              isDark,
              'Danger Glow',
              AppShadows.glow(AppColors.danger, blurRadius: 16),
            ),
          ],
        ),
        AppSpacing.gapVerticalLg,
        Text(
          'Micro-Animations Timings & Curves',
          style: AppTypography.h2.copyWith(color: headingColor),
        ),
        AppSpacing.gapVerticalMd,
        DSCard(
          variant: DSCardVariant.elevated,
          child: Column(
            children: const [
              _AnimationTokenRow(
                'fast',
                '150 ms',
                'Curves.easeOutCubic',
                'Instant hover scale & button tap feedback',
              ),
              Divider(),
              _AnimationTokenRow(
                'normal',
                '300 ms',
                'Curves.easeInOutCubic',
                'Color transitions & expansion panels',
              ),
              Divider(),
              _AnimationTokenRow(
                'slow',
                '500 ms',
                'Curves.easeOutBack',
                'Modal entry spring animations & page transitions',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShadowBox(bool isDark, String name, List<BoxShadow> shadows) =>
      Container(
        width: 140,
        height: 100,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          boxShadow: shadows,
        ),
        child: Center(
          child: Text(
            name,
            style: AppTypography.label.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
              fontSize: 12,
            ),
          ),
        ),
      );
}

class _TypographyToken {
  const _TypographyToken(this.name, this.size, this.weight, this.style);
  final String name;
  final String size;
  final String weight;
  final TextStyle style;
}

class _DimensionToken {
  const _DimensionToken(this.name, this.value);
  final String name;
  final double value;
  String get label => '${value.toStringAsFixed(1)} px';
}

class _AnimationTokenRow extends StatelessWidget {
  const _AnimationTokenRow(this.name, this.duration, this.curve, this.useCase);
  final String name;
  final String duration;
  final String curve;
  final String useCase;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            name,
            style: AppTypography.label.copyWith(fontFamily: 'monospace'),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            duration,
            style: AppTypography.caption.copyWith(
              color: AppColors.primary,
              fontFamily: 'monospace',
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            curve,
            style: AppTypography.caption.copyWith(
              color: AppColors.mutedGrey,
              fontFamily: 'monospace',
            ),
          ),
        ),
        Expanded(flex: 4, child: Text(useCase, style: AppTypography.caption)),
      ],
    ),
  );
}
