part of 'input_page.dart';

extension _DSInputPageSpecs on _DSInputPageState {
  Widget _buildSpecs(BuildContext context) {
    final isDark = widget.themeController.isDarkMode;

    const props = [
      _InputProperty(
        'label',
        'String?',
        'null',
        'Top label text for the input field.',
      ),
      _InputProperty(
        'placeholder',
        'String?',
        'null',
        'Hint placeholder text displayed when empty.',
      ),
      _InputProperty(
        'helperText',
        'String?',
        'null',
        'Subtext instruction below the input field.',
      ),
      _InputProperty(
        'errorText',
        'String?',
        'null',
        'Error message text. When provided, field turns red with focus glow.',
      ),
      _InputProperty(
        'type',
        'DSInputType',
        'text',
        'Input variant: text, password, email, search.',
      ),
      _InputProperty(
        'disabled',
        'bool',
        'false',
        'Disables text editing and applies muted surface colors.',
      ),
      _InputProperty(
        'leftIcon',
        'Widget?',
        'auto',
        'Custom icon prefix widget (auto-inferred for email/search/password).',
      ),
      _InputProperty(
        'rightIcon',
        'Widget?',
        'auto',
        'Custom icon suffix widget (auto-inferred for password toggle & search clear).',
      ),
      _InputProperty(
        'controller',
        'TextEditingController?',
        'null',
        'Optional external TextEditingController.',
      ),
      _InputProperty(
        'onChanged',
        'ValueChanged<String>?',
        'null',
        'Callback invoked whenever text changes.',
      ),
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
              _InputSpecsHeader(isDark: isDark),
              ...props.map(
                (property) =>
                    _InputPropertyRow(property: property, isDark: isDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InputSpecsHeader extends StatelessWidget {
  const _InputSpecsHeader({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    color: isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant,
    child: const Row(
      children: [
        _InputSpecsHeaderCell(label: 'PROPERTY', flex: 2),
        _InputSpecsHeaderCell(label: 'TYPE', flex: 2),
        _InputSpecsHeaderCell(label: 'DEFAULT', flex: 2),
        _InputSpecsHeaderCell(label: 'DESCRIPTION', flex: 4),
      ],
    ),
  );
}

class _InputSpecsHeaderCell extends StatelessWidget {
  const _InputSpecsHeaderCell({required this.label, required this.flex});

  final String label;
  final int flex;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Text(
      label,
      style: AppTypography.label.copyWith(color: AppColors.primary),
    ),
  );
}

class _InputPropertyRow extends StatelessWidget {
  const _InputPropertyRow({required this.property, required this.isDark});

  final _InputProperty property;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Container(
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
        _InputPropertyCell(
          value: property.name,
          flex: 2,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        _InputPropertyCell(
          value: property.type,
          flex: 2,
          style: TextStyle(
            color: isDark ? AppColors.secondary : AppColors.primaryHover,
            fontFamily: 'monospace',
          ),
        ),
        _InputPropertyCell(
          value: property.defaultValue,
          flex: 2,
          style: const TextStyle(
            fontFamily: 'monospace',
            color: AppColors.mutedGrey,
          ),
        ),
        _InputPropertyCell(
          value: property.description,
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

class _InputPropertyCell extends StatelessWidget {
  const _InputPropertyCell({
    required this.value,
    required this.flex,
    required this.style,
  });

  final String value;
  final int flex;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: flex,
    child: Text(value, style: style),
  );
}

class _InputProperty {
  const _InputProperty(
    this.name,
    this.type,
    this.defaultValue,
    this.description,
  );

  final String name;
  final String type;
  final String defaultValue;
  final String description;
}
