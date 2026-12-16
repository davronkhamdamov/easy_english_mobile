import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';
import 'grammar_sentence_view.dart';

class GrammarStructureView extends StatelessWidget {
  const GrammarStructureView({super.key, required this.breakdown});

  final LessonGrammarBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (breakdown.structure.isNotEmpty)
          Text(breakdown.structure, style: theme.textTheme.bodyLarge),
        if (breakdown.tokens.isNotEmpty) ...[
          AppSpacing.gapVerticalSm,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (index, part) in breakdown.structureParts.indexed) ...[
                if (index > 0)
                  const ExcludeSemantics(child: Icon(Icons.add, size: 14)),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: GrammarDetail(
                      label: grammarLabel(part.role),
                      value: part.text,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
        if (breakdown.sentenceFeatures.isNotEmpty) ...[
          AppSpacing.gapVerticalMd,
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              for (final feature in breakdown.sentenceFeatures.entries)
                GrammarDetail(
                  label: grammarLabel(feature.key),
                  value: grammarLabel(feature.value),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class GrammarTimeline extends StatelessWidget {
  const GrammarTimeline({super.key, required this.events});

  final List<GrammarTimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = [
      ...events.where((event) => event.position < 0),
      if (events.every((event) => event.position != 0))
        (position: 0, label: '', description: ''),
      ...events.where((event) => event.position >= 0),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 24,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(child: Divider(color: theme.colorScheme.outlineVariant)),
                for (final point in points)
                  Align(
                    alignment: Alignment(point.position / 100, 0),
                    child: Icon(
                      point.position == 0
                          ? Icons.radio_button_checked
                          : Icons.circle,
                      color: theme.colorScheme.primary,
                      size: point.position == 0 ? 16 : 10,
                    ),
                  ),
              ],
            ),
          ),
        ),
        for (final point in points)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(switch (point.position) {
                  < 0 => 'Past',
                  0 => 'Now',
                  _ => 'Future',
                }, style: theme.textTheme.labelLarge),
                if (point.label.isNotEmpty) Text(point.label),
                if (point.description.isNotEmpty) Text(point.description),
              ],
            ),
          ),
      ],
    );
  }
}

class GrammarDetail extends StatelessWidget {
  const GrammarDetail({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (label.isNotEmpty)
        Text(label, style: Theme.of(context).textTheme.labelLarge),
      Text(value),
    ],
  );
}
