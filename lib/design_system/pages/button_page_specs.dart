part of 'button_page.dart';

extension _DSButtonPageSpecs on _DSButtonPageState {
  Widget _buildSpecs(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final props = [
      {
        'name': 'text',
        'type': 'String',
        'default': 'required',
        'desc': 'Button text label display.',
      },
      {
        'name': 'onPressed',
        'type': 'VoidCallback?',
        'default': 'null',
        'desc': 'Callback function when clicked. If null, button is disabled.',
      },
      {
        'name': 'variant',
        'type': 'DSButtonVariant',
        'default': 'primary',
        'desc': 'Visual variant: primary, secondary, outline, ghost, danger.',
      },
      {
        'name': 'size',
        'type': 'DSButtonSize',
        'default': 'md',
        'desc':
            'Button sizing height & padding: sm (36px), md (44px), lg (52px).',
      },
      {
        'name': 'isLoading',
        'type': 'bool',
        'default': 'false',
        'desc': 'Shows inline progress spinner and disables interactions.',
      },
      {
        'name': 'disabled',
        'type': 'bool',
        'default': 'false',
        'desc':
            'Disables click events and applies muted background/text colors.',
      },
      {
        'name': 'leftIcon',
        'type': 'Widget?',
        'default': 'null',
        'desc': 'Optional icon widget rendered left of the text.',
      },
      {
        'name': 'rightIcon',
        'type': 'Widget?',
        'default': 'null',
        'desc': 'Optional icon widget rendered right of the text.',
      },
      {
        'name': 'fullWidth',
        'type': 'bool',
        'default': 'false',
        'desc': 'If true, button stretches to fill available horizontal width.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'API Reference & Properties',
          style: AppTypography.h2.copyWith(
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        AppSpacing.gapVerticalMd,
        DSCard(
          variant: DSCardVariant.elevated,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                color: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.lightSurfaceVariant,
                child: Row(
                  children: ['PROPERTY', 'TYPE', 'DEFAULT', 'DESCRIPTION']
                      .asMap()
                      .entries
                      .map(
                        (entry) => Expanded(
                          flex: entry.key == 3 ? 4 : 2,
                          child: Text(
                            entry.value,
                            style: AppTypography.label.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              ...props.map(
                (property) => _PropertyRow(property: property, isDark: isDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({required this.property, required this.isDark});

  final Map<String, String> property;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              property['name']!,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              property['type']!,
              style: TextStyle(
                color: isDark ? AppColors.secondary : AppColors.primaryHover,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              property['default']!,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: AppColors.mutedGrey,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              property['desc']!,
              style: AppTypography.bodySm.copyWith(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
