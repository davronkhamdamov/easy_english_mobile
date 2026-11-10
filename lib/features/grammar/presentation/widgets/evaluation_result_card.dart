import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../domain/entities/grammar_evaluation.dart';

class EvaluationResultCard extends StatelessWidget {
  final GrammarEvaluation evaluation;

  const EvaluationResultCard({
    super.key,
    required this.evaluation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCorrect = evaluation.isCorrect;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      color: isCorrect ? AppColors.successLight : AppColors.dangerLight,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isCorrect ? AppColors.success : AppColors.danger,
                  child: Icon(
                    isCorrect ? Icons.check_rounded : Icons.close_rounded,
                    color: AppColors.pureWhite,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect ? 'Grammatically Correct!' : 'Error Detected',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isCorrect ? AppColors.accentGreenDark : AppColors.dangerHover,
                        ),
                      ),
                      if (evaluation.errorType.isNotEmpty)
                        Text(
                          'Category: ${evaluation.errorType}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isCorrect ? AppColors.accentGreenDark : AppColors.dangerHover,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isCorrect ? AppColors.accentGreenLight : AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Score: ${evaluation.score}/100',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCorrect ? AppColors.accentGreenDark : AppColors.dangerHover,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Text('Original Sentence:', style: theme.textTheme.labelSmall),
            Text(evaluation.originalSentence, style: const TextStyle(decoration: TextDecoration.lineThrough, color: AppColors.mutedGrey)),
            const SizedBox(height: 8),
            Text('Corrected Sentence:', style: theme.textTheme.labelSmall),
            Text(
              evaluation.correctedSentence,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accentGreenDark, fontSize: 16),
            ),
            if (evaluation.explanation.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.pureWhite.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Explanation & Rule:', style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    DSRichMarkdown(evaluation.explanation),
                    if (evaluation.ruleReference.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('Reference: ${evaluation.ruleReference}', style: theme.textTheme.labelSmall?.copyWith(fontStyle: FontStyle.italic)),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
