import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown.dart';
import '../../../../design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import '../../domain/entities/answer_analysis.dart';

class AnswerAnalysisCard extends StatelessWidget {
  final AnswerAnalysis analysis;
  final int index;

  const AnswerAnalysisCard({
    super.key,
    required this.analysis,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCorrect = analysis.isCorrect;
    final hasAnswerKey = analysis.correctAnswer.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: !hasAnswerKey
                      ? theme.colorScheme.surfaceContainerHighest
                      : isCorrect ? AppColors.successLight : AppColors.dangerLight,
                  child: Icon(
                    !hasAnswerKey ? Icons.help_outline_rounded
                        : isCorrect ? Icons.check_rounded : Icons.close_rounded,
                    size: 16,
                    color: !hasAnswerKey ? theme.colorScheme.onSurfaceVariant
                        : isCorrect ? AppColors.success : AppColors.danger,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Question #${index + 1}',
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your Answer', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 2),
                        Text(
                          analysis.userAnswer.isEmpty ? '(No answer)' : analysis.userAnswer,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: !hasAnswerKey ? theme.colorScheme.onSurface
                                : isCorrect ? AppColors.success : AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Correct Answer', style: theme.textTheme.labelSmall),
                        const SizedBox(height: 2),
                        Text(
                          hasAnswerKey ? analysis.correctAnswer : 'Answer key unavailable',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (analysis.explanation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DSRichMarkdown(
                  '**Explanation:** ${analysis.explanation}',
                  shrinkWrap: true,
                  enableInteractiveWordLookup: false,
                  themeData: (theme.brightness == Brightness.dark
                          ? DSRichMarkdownThemeData.dark(baseFontSize: 12.0)
                          : DSRichMarkdownThemeData.light(baseFontSize: 12.0))
                      .copyWith(blockSpacing: 2.0),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
