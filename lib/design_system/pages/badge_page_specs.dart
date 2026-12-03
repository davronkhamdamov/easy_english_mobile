part of 'badge_page.dart';

extension _DSBadgePageSpecs on _DSBadgePageState {
  Widget _buildSpecs(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;
    final props = [
      {
        'name': 'label',
        'type': 'String',
        'default': 'required',
        'desc': 'Pill text label display.',
      },
      {
        'name': 'variant',
        'type': 'DSBadgeVariant',
        'default': 'primary',
        'desc':
            'Color token theme: primary, success, warning, danger, neutral.',
      },
      {
        'name': 'isOutlined',
        'type': 'bool',
        'default': 'false',
        'desc': 'If true, renders with transparent background and thin border.',
      },
      {
        'name': 'icon',
        'type': 'Widget?',
        'default': 'null',
        'desc': 'Optional icon widget leading the text label.',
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
                child: const _BadgeSpecsHeader(),
              ),
              ...props.map(
                (property) => _BadgeSpecRow(property: property, isDark: isDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BadgeSpecsHeader extends StatelessWidget {
  const _BadgeSpecsHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _BadgeSpecHeading('PROPERTY', flex: 2),
        _BadgeSpecHeading('TYPE', flex: 2),
        _BadgeSpecHeading('DEFAULT', flex: 2),
        _BadgeSpecHeading('DESCRIPTION', flex: 4),
      ],
    );
  }
}

class _BadgeSpecHeading extends StatelessWidget {
  final String label;
  final int flex;

  const _BadgeSpecHeading(this.label, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: AppTypography.label.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _BadgeSpecRow extends StatelessWidget {
  final Map<String, String> property;
  final bool isDark;

  const _BadgeSpecRow({required this.property, required this.isDark});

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
          _BadgeSpecCell(
            property['name']!,
            flex: 2,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
          _BadgeSpecCell(
            property['type']!,
            flex: 2,
            style: TextStyle(
              color: isDark ? AppColors.secondary : AppColors.primaryHover,
              fontFamily: 'monospace',
            ),
          ),
          _BadgeSpecCell(
            property['default']!,
            flex: 2,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: AppColors.mutedGrey,
            ),
          ),
          _BadgeSpecCell(
            property['desc']!,
            flex: 4,
            style: AppTypography.bodySm.copyWith(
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

class _BadgeSpecCell extends StatelessWidget {
  final String text;
  final int flex;
  final TextStyle style;

  const _BadgeSpecCell(this.text, {required this.flex, required this.style});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(text, style: style),
    );
  }
}
