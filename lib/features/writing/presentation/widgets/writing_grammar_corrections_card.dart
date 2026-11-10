import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/writing_evaluation.dart';

class WritingGrammarCorrectionsCard extends StatelessWidget {
  final List<GrammarCorrection> corrections;

  const WritingGrammarCorrectionsCard({
    super.key,
    required this.corrections,
  });

  @override
  Widget build(BuildContext context) {
    if (corrections.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: const Icon(Icons.spellcheck, color: AppColors.danger),
        title: Text(
          'Grammar & Spelling Corrections (${corrections.length})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: corrections.map((corr) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Original: ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.danger)),
                      Expanded(
                        child: Text(
                          corr.original,
                          style: const TextStyle(decoration: TextDecoration.lineThrough),
                        ),
                      ),
                    ],
                  ),
                  if (corr.corrected.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('Corrected: ', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
                        Expanded(
                          child: Text(
                            corr.corrected,
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (corr.explanation.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      corr.explanation,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
