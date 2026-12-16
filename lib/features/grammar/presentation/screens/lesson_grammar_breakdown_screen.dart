import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';
import '../widgets/grammar_knowledge_check.dart';
import '../widgets/grammar_sentence_view.dart';
import '../widgets/grammar_structure_view.dart';

class LessonGrammarBreakdownScreen extends StatefulWidget {
  const LessonGrammarBreakdownScreen({
    super.key,
    required this.breakdown,
    this.initialSelection,
  });

  final LessonGrammarBreakdown breakdown;
  final GrammarAnnotation? initialSelection;

  @override
  State<LessonGrammarBreakdownScreen> createState() =>
      _LessonGrammarBreakdownScreenState();
}

class _LessonGrammarBreakdownScreenState
    extends State<LessonGrammarBreakdownScreen> {
  late GrammarAnnotation? _selected =
      widget.initialSelection ?? widget.breakdown.firstAnnotation;
  late bool _showSelection = _selected != null;

  void _select(GrammarAnnotation annotation) => setState(() {
    _selected = annotation;
    _showSelection = true;
  });

  @override
  Widget build(BuildContext context) {
    final data = widget.breakdown;
    final theme = Theme.of(context);
    final selection = _selected;
    final quiz = data.quiz;
    return Scaffold(
      appBar: AppBar(title: const Text('Grammar breakdown')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data.level.isNotEmpty || data.topic.isNotEmpty)
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (data.level.isNotEmpty)
                          Text(data.level, style: theme.textTheme.labelLarge),
                        if (data.topic.isNotEmpty && data.topic != data.title)
                          Text(data.topic, style: theme.textTheme.labelLarge),
                      ],
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      data.title,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  AppSpacing.gapVerticalMd,
                  _Section(
                    title: 'Sentence',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GrammarSentenceView(
                          breakdown: data,
                          selected: selection,
                          onSelect: _select,
                        ),
                        if (data.translation.isNotEmpty) ...[
                          AppSpacing.gapVerticalSm,
                          Text(data.translation),
                        ],
                        if (data.constituents.isNotEmpty) ...[
                          AppSpacing.gapVerticalMd,
                          Text('Phrases', style: theme.textTheme.labelLarge),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              for (final phrase in data.constituents)
                                ChoiceChip(
                                  label: Text(
                                    phrase.role.isEmpty
                                        ? phrase.text
                                        : '${phrase.text} · ${grammarLabel(phrase.role)}',
                                  ),
                                  selected: selection?.id == phrase.id,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.padded,
                                  visualDensity: VisualDensity.standard,
                                  onSelected: (_) => _select(phrase),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  _Section(
                    title: 'Explanation',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (selection != null) ...[
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              ChoiceChip(
                                label: const Text('Selected text'),
                                selected: _showSelection,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                visualDensity: VisualDensity.standard,
                                onSelected: (_) =>
                                    setState(() => _showSelection = true),
                              ),
                              ChoiceChip(
                                label: const Text('Whole sentence'),
                                selected: !_showSelection,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                visualDensity: VisualDensity.standard,
                                onSelected: (_) =>
                                    setState(() => _showSelection = false),
                              ),
                            ],
                          ),
                          AppSpacing.gapVerticalSm,
                        ],
                        Semantics(
                          liveRegion: true,
                          child: AnimatedSwitcher(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 160),
                            layoutBuilder: (current, _) =>
                                current ?? const SizedBox.shrink(),
                            child: _showSelection && selection != null
                                ? _AnnotationExplanation(
                                    key: ValueKey(selection.id),
                                    annotation: selection,
                                  )
                                : Text(
                                    data.detailedExplanation.isEmpty
                                        ? data.shortExplanation
                                        : data.detailedExplanation,
                                    key: const ValueKey('sentence-explanation'),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (data.structure.isNotEmpty ||
                      data.tokens.isNotEmpty ||
                      data.sentenceFeatures.isNotEmpty)
                    _Section(
                      title: 'Sentence structure',
                      child: GrammarStructureView(breakdown: data),
                    ),
                  if (data.timeline.isNotEmpty)
                    _Section(
                      title: 'Timeline',
                      child: GrammarTimeline(events: data.timeline),
                    ),
                  if (data.transformations.isNotEmpty)
                    _Section(
                      title: 'Sentence transformations',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final form in data.transformations)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: GrammarDetail(
                                label: form.label,
                                value: form.sentence,
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (quiz != null)
                    _Section(
                      title: 'Knowledge check',
                      child: GrammarKnowledgeCheck(quiz: quiz),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            AppSpacing.gapVerticalSm,
            child,
          ],
        ),
      ),
    );
  }
}

class _AnnotationExplanation extends StatefulWidget {
  const _AnnotationExplanation({super.key, required this.annotation});

  final GrammarAnnotation annotation;

  @override
  State<_AnnotationExplanation> createState() => _AnnotationExplanationState();
}

class _AnnotationExplanationState extends State<_AnnotationExplanation> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final annotation = widget.annotation;
    final role = grammarLabel(
      annotation.role.isEmpty ? annotation.partOfSpeech : annotation.role,
    );
    final summary = annotation.shortExplanation.isEmpty
        ? annotation.detailedExplanation
        : annotation.shortExplanation;
    final hasLongExplanation =
        annotation.detailedExplanation.isNotEmpty &&
        annotation.detailedExplanation != summary;
    final hasPartOfSpeech =
        annotation.role.isNotEmpty &&
        annotation.partOfSpeech.isNotEmpty &&
        annotation.partOfSpeech != annotation.role;
    final hasDetails =
        hasLongExplanation ||
        hasPartOfSpeech ||
        annotation.morphology.isNotEmpty ||
        annotation.relatedRule.isNotEmpty ||
        annotation.examples.isNotEmpty;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: annotation.text,
              children: [
                if (role.isNotEmpty)
                  TextSpan(
                    text: ' · $role',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            style: theme.textTheme.titleLarge,
          ),
          if (summary.isNotEmpty) ...[AppSpacing.gapVerticalXs, Text(summary)],
          if (hasDetails)
            Semantics(
              expanded: _expanded,
              child: TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                label: Text(_expanded ? 'Hide details' : 'More details'),
              ),
            ),
          if (_expanded) ...[
            if (hasLongExplanation) Text(annotation.detailedExplanation),
            if (hasPartOfSpeech) ...[
              AppSpacing.gapVerticalXs,
              GrammarDetail(
                label: 'Part of speech',
                value: grammarLabel(annotation.partOfSpeech),
              ),
            ],
            if (annotation.morphology.isNotEmpty) ...[
              AppSpacing.gapVerticalXs,
              GrammarDetail(
                label: 'Morphology',
                value: annotation.morphology.entries
                    .map(
                      (entry) =>
                          '${grammarLabel(entry.key)} · ${grammarLabel(entry.value)}',
                    )
                    .join('\n'),
              ),
            ],
            if (annotation.relatedRule.isNotEmpty) ...[
              AppSpacing.gapVerticalSm,
              GrammarDetail(
                label: 'Related rule',
                value: annotation.relatedRule,
              ),
            ],
            if (annotation.examples.isNotEmpty) ...[
              AppSpacing.gapVerticalSm,
              Text('Examples', style: theme.textTheme.labelLarge),
              for (final example in annotation.examples)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(example),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
