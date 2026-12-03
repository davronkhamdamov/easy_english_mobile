import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/ielts_test_models.dart';

class IeltsMatchingAnswer extends StatelessWidget {
  const IeltsMatchingAnswer({
    super.key,
    required this.question,
    required this.selections,
    required this.submitted,
    required this.onMatch,
  });

  final IeltsTestQuestion question;
  final Map<String, String> selections;
  final bool submitted;
  final void Function(String item, String option) onMatch;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return question.type == IeltsQuestionType.matchingHeadings
        ? _buildHeadings(context, isDark)
        : _buildFeatures(context, isDark);
  }

  Widget _buildHeadings(BuildContext context, bool isDark) {
    final catalog = question.headingsCatalog ?? {};
    final items = question.headingMatchItems ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Catalog box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.lightSurfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'List of Available Headings:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 8),
              ...catalog.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key}. ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Section by section heading picker
        ...items.map((item) {
          final selectedHeading = selections[item.paragraphId];
          final isCorrect = selectedHeading == item.correctHeadingId;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.pureWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: submitted
                    ? (isCorrect ? AppColors.success : AppColors.danger)
                    : (selectedHeading != null
                          ? Theme.of(context).colorScheme.primary
                          : (isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.paragraphLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButton<String>(
                  value: selectedHeading,
                  isExpanded: true,
                  hint: const Text(
                    'Select Heading',
                    style: TextStyle(fontSize: 13),
                  ),
                  underline: const SizedBox(),
                  disabledHint: Text(
                    selectedHeading != null
                        ? 'Heading $selectedHeading: ${catalog[selectedHeading]}'
                        : 'None',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12.5,
                      color: isCorrect ? AppColors.success : AppColors.danger,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  onChanged: submitted
                      ? null
                      : (val) {
                          if (val != null) {
                            onMatch(item.paragraphId, val);
                          }
                        },
                  items: catalog.keys.map((k) {
                    return DropdownMenuItem<String>(
                      value: k,
                      child: Text(
                        '$k. ${catalog[k]}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFeatures(BuildContext context, bool isDark) {
    final catalog = question.featuresCatalog ?? {};
    final items = question.featureMatchItems ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Features legend box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.lightSurfaceVariant,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Researchers / Category Options:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 6),
              ...catalog.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 2.0),
                  child: Text(
                    '${entry.key}: ${entry.value}',
                    style: const TextStyle(fontSize: 12.5),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),

        ...items.map((item) {
          final selectedOption = selections[item.statement];
          final isCorrect = selectedOption == item.correctOptionKey;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.pureWhite,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: submitted
                    ? (isCorrect ? AppColors.success : AppColors.danger)
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.statement,
                  style: const TextStyle(fontSize: 13.5, height: 1.3),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: catalog.keys.map((key) {
                    final isChoiceSelected = selectedOption == key;

                    final theme = Theme.of(context);
                    final primaryColor = theme.colorScheme.primary;

                    return ChoiceChip(
                      label: Text('$key: ${catalog[key]}'),
                      selected: isChoiceSelected,
                      selectedColor: primaryColor,
                      labelStyle: TextStyle(
                        color: isChoiceSelected
                            ? (isDark
                                  ? AppColors.pitchBlack
                                  : AppColors.pureWhite)
                            : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary),
                        fontWeight: isChoiceSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: submitted
                          ? null
                          : (val) {
                              if (val) {
                                onMatch(item.statement, key);
                              }
                            },
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
