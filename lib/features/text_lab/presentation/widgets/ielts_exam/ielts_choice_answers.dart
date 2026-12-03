import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return question.type == IeltsQuestionType.multipleChoiceSingle
        ? _buildMultipleChoice(context, isDark)
        : _buildGivenChoices(context, isDark);
  }

  Widget _buildMultipleChoice(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Column(
      children: question.options.map((optionString) {
        final optionLetter = optionString.split(':').first.trim();
        final isSelected = selectedOption == optionLetter;
        final isCorrect = question.correctAnswer == optionLetter;

        Color borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
        Color bgCol = isDark
            ? AppColors.darkSurfaceVariant
            : AppColors.pureWhite;

        if (submitted) {
          if (isCorrect) {
            borderCol = AppColors.success;
            bgCol = AppColors.success.withValues(alpha: 0.12);
          } else if (isSelected && !isCorrect) {
            borderCol = AppColors.danger;
            bgCol = AppColors.danger.withValues(alpha: 0.12);
          }
        } else if (isSelected) {
          borderCol = primaryColor;
          bgCol = primaryColor.withValues(alpha: 0.12);
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: submitted ? null : () => onSelected(optionLetter),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: bgCol,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: borderCol,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? primaryColor
                          : (isDark
                                ? AppColors.pureWhite.withValues(alpha: 0.12)
                                : AppColors.pitchBlack.withValues(alpha: 0.05)),
                    ),
                    child: Text(
                      optionLetter,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? (isDark
                                  ? AppColors.pitchBlack
                                  : AppColors.pureWhite)
                            : (isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      optionString,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                  if (submitted) ...[
                    if (isCorrect)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.success,
                        size: 20,
                      )
                    else if (isSelected)
                      const Icon(
                        Icons.cancel_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGivenChoices(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
        ...question.options.map((optionString) {
          final optionLetter = optionString.split(':').first.trim();
          final isSelected = selectedOptions.contains(optionLetter);
          final isCorrect = expectedSet.contains(optionLetter);

          Color borderCol = isDark
              ? AppColors.darkBorder
              : AppColors.lightBorder;
          Color bgCol = isDark
              ? AppColors.darkSurfaceVariant
              : AppColors.pureWhite;

          if (submitted) {
            if (isCorrect && isSelected) {
              borderCol = AppColors.success;
              bgCol = AppColors.success.withValues(alpha: 0.12);
            } else if (isCorrect && !isSelected) {
              borderCol = AppColors.warning;
              bgCol = AppColors.warning.withValues(alpha: 0.08);
            } else if (isSelected && !isCorrect) {
              borderCol = AppColors.danger;
              bgCol = AppColors.danger.withValues(alpha: 0.12);
            }
          } else if (isSelected) {
            borderCol = primaryColor;
            bgCol = primaryColor.withValues(alpha: 0.12);
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: submitted ? null : () => onToggle(optionLetter, maxPicks),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgCol,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: borderCol,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      color: isSelected ? primaryColor : AppColors.mutedGrey,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        optionString,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.35,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
