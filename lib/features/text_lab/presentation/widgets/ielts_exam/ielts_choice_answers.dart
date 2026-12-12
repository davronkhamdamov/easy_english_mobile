import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../design_system/components/choice/ds_choice_option_tile.dart';
import '../../../domain/entities/ielts_test_models.dart';

class IeltsSingleChoiceAnswer extends StatelessWidget {
  const IeltsSingleChoiceAnswer({
    super.key,
    required this.question,
    required this.selectedOption,
    required this.submitted,
    required this.onSelected,
  });

  final IeltsTestQuestion question;
  final String? selectedOption;
  final bool submitted;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return question.type == IeltsQuestionType.multipleChoiceSingle
        ? _buildMultipleChoice()
        : _buildGivenChoices(context);
  }

  Widget _buildMultipleChoice() {
    return Column(
      children: [
        for (final (index, rawOption) in question.options.indexed)
          _buildOption(index, IeltsChoiceOption.parse(rawOption)),
      ],
    );
  }

  Widget _buildOption(int index, IeltsChoiceOption option) {
    final isSelected = selectedOption == option.value;
    final isCorrect = question.correctAnswer == option.value;
    return DSChoiceOptionTile(
      index: index,
      label: option.label?.toUpperCase(),
      text: option.text,
      isSelected: isSelected,
      result: switch ((submitted, isCorrect, isSelected)) {
        (true, true, _) => DSChoiceOptionResult.correct,
        (true, false, true) => DSChoiceOptionResult.incorrect,
        _ => null,
      },
      onTap: submitted ? null : () => onSelected(option.value),
    );
  }

  Widget _buildGivenChoices(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final isYesNo = question.type == IeltsQuestionType.yesNoNotGiven;
    final options = isYesNo
        ? ['YES', 'NO', 'NOT GIVEN']
        : ['TRUE', 'FALSE', 'NOT GIVEN'];

    return Row(
      children: options.map((opt) {
        final isSelected = selectedOption == opt;
        final isCorrect = question.correctAnswer == opt;

        Color borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
        Color bgCol = isDark
            ? AppColors.darkSurfaceVariant
            : AppColors.pureWhite;
        Color textCol = isDark
            ? AppColors.darkTextPrimary
            : AppColors.lightTextPrimary;

        if (submitted) {
          if (isCorrect) {
            borderCol = AppColors.success;
            bgCol = AppColors.success.withValues(alpha: 0.15);
            textCol = AppColors.success;
          } else if (isSelected && !isCorrect) {
            borderCol = AppColors.danger;
            bgCol = AppColors.danger.withValues(alpha: 0.15);
            textCol = AppColors.danger;
          }
        } else if (isSelected) {
          borderCol = primaryColor;
          bgCol = primaryColor.withValues(alpha: 0.12);
          textCol = primaryColor;
        }

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: InkWell(
              onTap: submitted ? null : () => onSelected(opt),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bgCol,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: borderCol,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  opt,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    color: textCol,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class IeltsMultiChoiceAnswer extends StatelessWidget {
  const IeltsMultiChoiceAnswer({
    super.key,
    required this.question,
    required this.selectedOptions,
    required this.submitted,
    required this.onToggle,
  });

  final IeltsTestQuestion question;
  final Set<String> selectedOptions;
  final bool submitted;
  final void Function(String option, int maxPicks) onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final expectedSet = Set<String>.from(question.correctAnswer as List);
    final maxPicks = expectedSet.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            'Chosen ${selectedOptions.length} of $maxPicks required options',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: selectedOptions.length == maxPicks
                  ? AppColors.success
                  : primaryColor,
            ),
          ),
        ),
        for (final (index, rawOption) in question.options.indexed)
          _buildOption(index, IeltsChoiceOption.parse(rawOption), expectedSet),
      ],
    );
  }

  Widget _buildOption(
    int index,
    IeltsChoiceOption option,
    Set<String> expected,
  ) {
    final isSelected = selectedOptions.contains(option.value);
    final isCorrect = expected.contains(option.value);
    return DSChoiceOptionTile(
      index: index,
      label: option.label?.toUpperCase(),
      text: option.text,
      isSelected: isSelected,
      result: switch ((submitted, isCorrect, isSelected)) {
        (true, true, true) => DSChoiceOptionResult.correct,
        (true, true, false) => DSChoiceOptionResult.missed,
        (true, false, true) => DSChoiceOptionResult.incorrect,
        _ => null,
      },
      onTap: submitted ? null : () => onToggle(option.value, expected.length),
    );
  }
}
