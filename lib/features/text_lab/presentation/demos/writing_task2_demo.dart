import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/card/ds_card.dart';
import '../../../writing/presentation/screens/writing_screen.dart';

mixin WritingTask2Demo<T extends StatefulWidget> on State<T> {
  int _selectedWritingCriterion =
      0; // 0: Task, 1: Coherence, 2: Lexical, 3: Grammar

  Widget buildWritingTask2Demo(
    bool isDark, {
    required ValueChanged<Widget> navigateToScreen,
  }) {
    final List<Map<String, dynamic>> criteria = [
      {
        'name': 'Task Achievement',
        'score': 'Band 8.5',
        'color': AppColors.primary,
      },
      {'name': 'Coherence', 'score': 'Band 8.0', 'color': AppColors.secondary},
      {
        'name': 'Lexical Resource',
        'score': 'Band 9.0',
        'color': AppColors.success,
      },
      {
        'name': 'Grammar Accuracy',
        'score': 'Band 8.5',
        'color': AppColors.warning,
      },
    ];

    return DSCard(
      variant: DSCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.analytics_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'IELTS Task 2 Diagnostic Rubric',
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const DSBadge(
                label: 'TASK 2: 250+ WORDS',
                variant: DSBadgeVariant.primary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Prompt card snippet
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Prompt: "Does technological advancement promote individual isolation or global connectivity?"',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Criteria Tabs
          Row(
            children: List.generate(criteria.length, (i) {
              final isSel = _selectedWritingCriterion == i;
              final scoreStr = criteria[i]['score'] as String;
              final nameStr = criteria[i]['name'] as String;
              return Expanded(
                child: InkWell(
                  onTap: () => setState(() => _selectedWritingCriterion = i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isSel
                          ? AppColors.primary
                          : (isDark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.lightSurfaceVariant),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      children: [
                        Text(
                          scoreStr,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isSel
                                ? AppColors.pureWhite
                                : AppColors.primary,
                          ),
                        ),
                        Text(
                          nameStr.split(' ').first,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSel
                                ? AppColors.pureWhite.withValues(alpha: 0.7)
                                : (isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),

          // Diagnostic detail box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color:
                          criteria[_selectedWritingCriterion]['color'] as Color,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${criteria[_selectedWritingCriterion]['name']} Analysis',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _getWritingCriterionFeedback(_selectedWritingCriterion),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Action Button: Launch Task 2 Practice
          SizedBox(
            width: double.infinity,
            child: DSButton(
              text: 'Launch Task 2 AI Practice (250 words) →',
              variant: DSButtonVariant.primary,
              size: DSButtonSize.sm,
              onPressed: () => navigateToScreen(
                const WritingScreen(initialTaskType: 'task2'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getWritingCriterionFeedback(int index) {
    switch (index) {
      case 0:
        return 'Fully addresses all parts of the task with a well-developed position throughout. Arguments are supported with lucid, nuanced real-world examples.';
      case 1:
        return 'Skillfully manages paragraph transitions. Uses varied cohesive devices (e.g. "Consequently", "On the other hand") without noticeable mechanical repetition.';
      case 2:
        return 'Wide range of C1/C2 lexical items used with full flexibility and precision (e.g. "ubiquitous connectivity", "mitigate adverse ramifications").';
      case 3:
      default:
        return 'Majority of structures are complex sentences with error-free punctuation, subordinate clauses, and appropriate passive transformations.';
    }
  }
}
