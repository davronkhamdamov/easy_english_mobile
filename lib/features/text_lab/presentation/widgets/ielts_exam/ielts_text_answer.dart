import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/entities/ielts_test_models.dart';

class IeltsTextAnswer extends StatelessWidget {
  const IeltsTextAnswer({
    super.key,
    required this.question,
    required this.controller,
    required this.submitted,
    required this.onChanged,
  });

  final IeltsTestQuestion question;
  final TextEditingController? controller;
  final bool submitted;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userVal = (controller?.text ?? '').trim().toLowerCase();
    final acceptable = [
      (question.correctAnswer as String).trim().toLowerCase(),
      ...question.acceptableAnswers.map((a) => a.trim().toLowerCase()),
    ];
    final isCorrect = acceptable.contains(userVal);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (question.maxWords != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Text(
              'Constraint: NO MORE THAN ${question.maxWords} WORDS',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
          ),
        TextField(
          controller: controller,
          enabled: !submitted,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: 'Type your answer here...',
            hintStyle: TextStyle(
              color: isDark
                  ? AppColors.darkTextMuted
                  : AppColors.lightTextMuted,
            ),
            filled: true,
            fillColor: isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.pureWhite,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 1.5,
              ),
            ),
            suffixIcon: submitted
                ? Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: isCorrect ? AppColors.success : AppColors.danger,
                  )
                : null,
          ),
        ),
        if (submitted && !isCorrect)
          Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Text(
              'Accepted answers: ${acceptable.join(" / ")}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ),
      ],
    );
  }
}
