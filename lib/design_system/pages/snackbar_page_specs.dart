import 'package:flutter/material.dart';

import '../design_system.dart';

/// Documents the properties of [DSSnackbar] for the design-system showcase.
class DSSnackbarApiSpecs extends StatelessWidget {
  const DSSnackbarApiSpecs({super.key, required this.isDark});

  final bool isDark;

  static const _properties = [
    _SnackbarProperty(
      name: 'context',
      type: 'BuildContext',
      defaultValue: 'required',
      description: 'BuildContext used to locate nearest ScaffoldMessenger.',
    ),
    _SnackbarProperty(
      name: 'message',
      type: 'String',
      defaultValue: 'required',
      description: 'Body message text displayed inside toast.',
    ),
    _SnackbarProperty(
      name: 'title',
      type: 'String?',
      defaultValue: 'null',
      description: 'Optional bold title displayed above message text.',
    ),
    _SnackbarProperty(
      name: 'variant',
      type: 'DSSnackbarVariant',
      defaultValue: 'info',
      description: 'Notification variant: success, warning, danger, info.',
    ),
    _SnackbarProperty(
      name: 'duration',
      type: 'Duration',
      defaultValue: '4 seconds',
      description: 'Display time before toast automatically dismisses.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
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
              _SnackbarPropertyHeader(isDark: isDark),
              ..._properties.map(
                (property) =>
                    _SnackbarPropertyRow(property: property, isDark: isDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SnackbarPropertyHeader extends StatelessWidget {
  const _SnackbarPropertyHeader({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: isDark
          ? AppColors.darkSurfaceVariant
          : AppColors.lightSurfaceVariant,
      child: const Row(
        children: [
          _HeaderCell('PROPERTY', flex: 2),
          _HeaderCell('TYPE', flex: 2),
          _HeaderCell('DEFAULT', flex: 2),
          _HeaderCell('DESCRIPTION', flex: 4),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.label, {required this.flex});

  final String label;
  final int flex;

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

class _SnackbarPropertyRow extends StatelessWidget {
  const _SnackbarPropertyRow({required this.property, required this.isDark});

  final _SnackbarProperty property;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final secondaryTextColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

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
              property.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              property.type,
              style: TextStyle(
                color: isDark ? AppColors.secondary : AppColors.primaryHover,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              property.defaultValue,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: AppColors.mutedGrey,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              property.description,
              style: AppTypography.bodySm.copyWith(color: secondaryTextColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _SnackbarProperty {
  const _SnackbarProperty({
    required this.name,
    required this.type,
    required this.defaultValue,
    required this.description,
  });

  final String name;
  final String type;
  final String defaultValue;
  final String description;
}
