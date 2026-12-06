import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Card widget displaying the target vocabulary word and prompt instructions.
class TargetWordCard extends StatelessWidget {
  final String targetWord;
  final String promptInstructions;
  final List<String> selectedWords;

  const TargetWordCard({
    super.key,
    required this.targetWord,
    required this.promptInstructions,
    this.selectedWords = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(
            alpha: isDark ? 0.15 : 0.25,
          ),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.pitchBlack.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (selectedWords.length > 1)
            Wrap(
              spacing: 8,
              children: [
                for (final word in selectedWords) Chip(label: Text(word)),
              ],
            )
          else
            Text(
              targetWord,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          const SizedBox(height: 10),
          Text(
            selectedWords.length > 1
                ? 'Write one sentence using all the selected words.'
                : promptInstructions,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
