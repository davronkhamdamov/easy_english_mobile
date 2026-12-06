import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/grammar_topic.dart';

class GrammarTopicCard extends StatelessWidget {
  final GrammarTopic topic;
  final VoidCallback onTap;
  final EdgeInsetsGeometry margin;
  final bool fillHeight;

  const GrammarTopicCard({
    super.key,
    required this.topic,
    required this.onTap,
    this.fillHeight = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCompleted = topic.isCompleted || topic.status == GrammarTopicStatus.completed || topic.progressPercent >= 100;
    final isUnfinished = topic.status == GrammarTopicStatus.current || (topic.progressPercent > 0 && !isCompleted);

    final percentage = topic.progressPercent.clamp(0.0, 100.0);
    final percentageLabel = percentage == percentage.round()
        ? percentage.toStringAsFixed(0)
        : percentage.toStringAsFixed(1);

    Color badgeColor;
    Color badgeTextColor;
    String statusText;

    if (isCompleted) {
      badgeColor = isDark ? AppColors.success.withValues(alpha: 0.2) : AppColors.successLight;
      badgeTextColor = isDark ? AppColors.accentGreen : AppColors.accentGreenDark;
      statusText = 'Learned';
    } else if (isUnfinished) {
      badgeColor = isDark ? theme.colorScheme.primary.withValues(alpha: 0.2) : theme.colorScheme.secondaryContainer;
      badgeTextColor = isDark ? theme.colorScheme.primary : theme.colorScheme.onSecondaryContainer;
      statusText = 'Learning';
    } else {
      badgeColor = theme.colorScheme.surfaceContainerHighest;
      badgeTextColor = theme.colorScheme.onSurfaceVariant;
      statusText = 'New';
    }

    return Card(
      margin: margin,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      topic.cefrLevel,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      topic.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: badgeTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              if (topic.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  topic.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (fillHeight) const Spacer(),
              const SizedBox(height: 12),
              if (topic.type == 'grammar') ...[
                Text(
                  'Exercise mastery $percentageLabel%',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: percentage / 100,
                  color: badgeTextColor,
                  semanticsLabel: 'Grammar exercise mastery',
                  semanticsValue: '$percentageLabel%',
                ),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.menu_book_rounded, size: 14, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Lesson',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'Read Article',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10, color: theme.colorScheme.primary),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
