import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/card/ds_card.dart';

mixin GrammarDiagnosticsDemo<T extends StatefulWidget> on State<T> {
  int _selectedMistakeIndex = 0;
  bool _isGrammarFixed = false;
  final List<Map<String, dynamic>> _grammarMistakes = [
    {
      'original':
          'Space exploration allow researchers to discover new technologies.',
      'corrected':
          'Space exploration allows researchers to discover new technologies.',
      'errorWord': 'allow',
      'fixWord': 'allows',
      'rule':
          'Subject-Verb Agreement: "exploration" is a singular noun, requiring the third-person singular verb "allows".',
      'category': 'Subject-Verb Agreement',
    },
    {
      'original': 'She is capable to solve complicated algorithmic problems.',
      'corrected':
          'She is capable of solving complicated algorithmic problems.',
      'errorWord': 'to solve',
      'fixWord': 'of solving',
      'rule':
          'Preposition Collocation: The adjective "capable" is followed by the preposition "of" + gerund (-ing).',
      'category': 'Preposition Usage',
    },
    {
      'original': 'Despite of the heavy rain, the examination continued.',
      'corrected': 'Despite the heavy rain, the examination continued.',
      'errorWord': 'Despite of',
      'fixWord': 'Despite',
      'rule':
          'Prepositional Form: "Despite" is used without "of" (contrast with "in spite of").',
      'category': 'Conjunction & Preposition',
    },
  ];

  Widget buildGrammarDiagnosticsDemo(bool isDark) {
    final currentMistake = _grammarMistakes[_selectedMistakeIndex];

    return DSCard(
      variant: DSCardVariant.elevated,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.spellcheck_rounded,
                size: 18,
                color: AppColors.danger,
              ),
              const SizedBox(width: 6),
              Text(
                'Live Error Detector & Rule',
                style: AppTypography.label.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          DSBadge(
            label: currentMistake['category'] as String,
            variant: DSBadgeVariant.danger,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mistake switcher pills
          Row(
            children: List.generate(_grammarMistakes.length, (i) {
              final isSel = _selectedMistakeIndex == i;
              return Padding(
                padding: const EdgeInsets.only(right: 6.0),
                child: FilterChip(
                  label: Text('Sample #${i + 1}'),
                  selected: isSel,
                  onSelected: (val) {
                    if (val) {
                      setState(() {
                        _selectedMistakeIndex = i;
                        _isGrammarFixed = false;
                      });
                    }
                  },
                ),
              );
            }),
          ),
          const SizedBox(height: 12),

          // Diff Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? (_isGrammarFixed
                        ? AppColors.success.withValues(alpha: 0.15)
                        : AppColors.danger.withValues(alpha: 0.15))
                  : (_isGrammarFixed
                        ? AppColors.successLight
                        : AppColors.dangerLight),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _isGrammarFixed
                    ? AppColors.success.withValues(alpha: 0.3)
                    : AppColors.danger.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isGrammarFixed
                          ? Icons.check_circle_rounded
                          : Icons.error_outline_rounded,
                      size: 16,
                      color: _isGrammarFixed
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _isGrammarFixed
                          ? 'Corrected Sentence:'
                          : 'Original with Error:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _isGrammarFixed
                            ? AppColors.success
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _isGrammarFixed
                      ? currentMistake['corrected'] as String
                      : currentMistake['original'] as String,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Rule Explanation
          Text(
            'Grammar Rule: ${currentMistake['rule']}',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 12),

          // Fix button
          DSButton(
            text: _isGrammarFixed ? 'Reset Sample' : 'Apply 1-Tap Correction',
            variant: _isGrammarFixed
                ? DSButtonVariant.outline
                : DSButtonVariant.primary,
            size: DSButtonSize.sm,
            leftIcon: Icon(
              _isGrammarFixed
                  ? Icons.restart_alt_rounded
                  : Icons.auto_fix_high_rounded,
            ),
            onPressed: () {
              setState(() => _isGrammarFixed = !_isGrammarFixed);
            },
          ),
        ],
      ),
    );
  }
}
