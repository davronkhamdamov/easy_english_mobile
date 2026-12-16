import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';
import '../screens/lesson_grammar_breakdown_screen.dart';
import 'grammar_sentence_view.dart';

class GrammarBreakdownPreview extends StatefulWidget {
  const GrammarBreakdownPreview({super.key, required this.breakdown});

  final LessonGrammarBreakdown breakdown;

  @override
  State<GrammarBreakdownPreview> createState() =>
      _GrammarBreakdownPreviewState();
}

class _GrammarBreakdownPreviewState extends State<GrammarBreakdownPreview> {
  GrammarAnnotation? _selection;

  void _expand() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonGrammarBreakdownScreen(
          breakdown: widget.breakdown,
          initialSelection: _selection,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.breakdown;
    final selected = _selection;
    final role = selected == null
        ? ''
        : grammarLabel(
            selected.role.isEmpty ? selected.partOfSpeech : selected.role,
          );
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: _expand,
        excludeFromSemantics: true,
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  data.topic.isEmpty ? data.title : data.topic,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              AppSpacing.gapVerticalSm,
              GrammarSentenceView(
                breakdown: data,
                selected: selected,
                onSelect: (token) => setState(() => _selection = token),
              ),
              if (data.structure.isNotEmpty) ...[
                AppSpacing.gapVerticalSm,
                Text(data.structure, style: theme.textTheme.bodyMedium),
              ],
              AppSpacing.gapVerticalXs,
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (role.isNotEmpty)
                      Text(role, style: theme.textTheme.labelLarge),
                    Text(
                      selected?.shortExplanation.isNotEmpty == true
                          ? selected!.shortExplanation
                          : data.shortExplanation,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _expand,
                icon: const Icon(Icons.open_in_full_rounded),
                label: const Text('Explore breakdown'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
