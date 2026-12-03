import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../design_system/components/badge/ds_badge.dart';
import '../../../../design_system/components/button/ds_button.dart';
import '../../../../design_system/components/card/ds_card.dart';

mixin SentenceBuilderDemo<T extends StatefulWidget> on State<T> {
  final TextEditingController _sentenceInputController = TextEditingController(
    text: 'Researchers must articulate complex data with meticulous precision.',
  );
  bool _isSentenceChecked = true;
  int _sentenceScore = 92;
  String _sentenceFeedback =
      'Outstanding! Perfect usage of "meticulous" as an adjective modifying "precision". High lexical band score.';

  @override
  void dispose() {
    _sentenceInputController.dispose();
    super.dispose();
  }

  Widget buildSentenceBuilderDemo(bool isDark) {
    return DSCard(
      variant: DSCardVariant.elevated,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.psychology_rounded,
                size: 18,
                color: AppColors.accentGreenDark,
              ),
              const SizedBox(width: 6),
              Text(
                'Target Word: meticulous (adj.)',
                style: AppTypography.label.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.lightTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const DSBadge(label: 'C1 ADVANCED', variant: DSBadgeVariant.success),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Definition: Showing great attention to detail; very careful and precise.',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 12),

          // Interactive input field
          TextField(
            controller: _sentenceInputController,
            maxLines: 2,
            style: TextStyle(
              fontSize: 13.5,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Compose a sentence using "meticulous"...',
              filled: true,
              fillColor: isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              contentPadding: const EdgeInsets.all(10),
            ),
          ),
          const SizedBox(height: 10),

          // Suggestion pills
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ActionChip(
                label: const Text('Try: "meticulous analysis"'),
                onPressed: () {
                  setState(() {
                    _sentenceInputController.text =
                        'The researcher carried out a meticulous analysis of the survey data.';
                  });
                },
              ),
              ActionChip(
                label: const Text('Try: "meticulous attention"'),
                onPressed: () {
                  setState(() {
                    _sentenceInputController.text =
                        'Her meticulous attention to grammatical detail helped her achieve Band 8.5.';
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action row
          Row(
            children: [
              DSButton(
                text: 'Evaluate Sentence',
                variant: DSButtonVariant.primary,
                size: DSButtonSize.sm,
                leftIcon: const Icon(Icons.check_circle_outline_rounded),
                onPressed: () {
                  setState(() {
                    _isSentenceChecked = true;
                    _sentenceScore = 94;
                    _sentenceFeedback =
                        'Excellent syntactic complexity and authentic C1 collocation usage.';
                  });
                },
              ),
              const Spacer(),
              if (_isSentenceChecked)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: AppColors.success,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Score: $_sentenceScore/100',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          if (_isSentenceChecked) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.success.withValues(alpha: 0.15)
                    : AppColors.successLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                _sentenceFeedback,
                style: const TextStyle(fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
