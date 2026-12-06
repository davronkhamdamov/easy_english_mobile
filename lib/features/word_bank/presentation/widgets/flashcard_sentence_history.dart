import 'package:flutter/material.dart';

import '../../../practice/domain/entities/practice_history.dart';

class FlashcardSentenceHistory extends StatelessWidget {
  const FlashcardSentenceHistory({super.key, required this.entries});

  final List<PracticeHistoryEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, size: 18, color: colors.onSurfaceVariant),
            const SizedBox(width: 8),
            Flexible(
              child: Text('Saved sentences', style: theme.textTheme.titleSmall),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (entries.every((entry) => entry.usages.isEmpty))
          Text(
            'No saved sentences yet.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        for (final entry in entries)
          for (final usage in entry.usages)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      usage.isCorrect ? 'Correct usage' : 'Needs correction',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: usage.isCorrect ? colors.primary : colors.error,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(usage.sentence, style: theme.textTheme.bodyMedium),
                    if (usage.correction.isNotEmpty) ...[
                      const Divider(height: 16),
                      Text('Correction', style: theme.textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Text(
                        usage.correction,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (usage.explanation.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        usage.explanation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
