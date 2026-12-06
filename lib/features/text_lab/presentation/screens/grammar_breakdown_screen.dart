import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../data/grammar_breakdown_examples.dart';
import '../../domain/grammar_breakdown.dart';
import '../widgets/grammar_breakdown_walkthrough.dart';
import '../widgets/grammar_concept_colors.dart';

class GrammarBreakdownScreen extends StatefulWidget {
  const GrammarBreakdownScreen({super.key});

  @override
  State<GrammarBreakdownScreen> createState() => _GrammarBreakdownScreenState();
}

class _GrammarBreakdownScreenState extends State<GrammarBreakdownScreen> {
  GrammarBreakdownExample _example = grammarBreakdownExamples.first;
  GrammarClause _focusedClause = grammarBreakdownExamples.first.clauses.first;
  final _walkthroughKey = GlobalKey();

  void _selectExample(GrammarBreakdownExample example) {
    setState(() {
      _example = example;
      _focusedClause = example.clauses.first;
    });
  }

  void _goToClause(GrammarClause clause) {
    setState(() => _focusedClause = clause);
  }

  Future<void> _showSentenceStructure() async {
    final clause = await showModalBottomSheet<GrammarClause>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) =>
          _SentenceStructure(example: _example, focusedClause: _focusedClause),
    );
    if (mounted && clause != null) _showInSentence(clause);
  }

  void _showInSentence(GrammarClause clause) {
    _goToClause(clause);
    Scrollable.ensureVisible(
      _walkthroughKey.currentContext!,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final steps = _example.allClauses.toList();
    final stepIndex = steps.indexOf(_focusedClause);

    return Scaffold(
      appBar: AppBar(title: const Text('Grammar Breakdown')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Choose an example', style: theme.textTheme.titleSmall),
                  AppSpacing.gapVerticalXs,
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final example in grammarBreakdownExamples)
                        ChoiceChip(
                          label: Text(example.label),
                          selected: _example == example,
                          onSelected: (selected) {
                            if (selected) _selectExample(example);
                          },
                        ),
                    ],
                  ),
                  AppSpacing.gapVerticalMd,
                  GrammarBreakdownWalkthrough(
                    key: _walkthroughKey,
                    example: _example,
                    clause: _focusedClause,
                    step: stepIndex + 1,
                    stepCount: steps.length,
                    onPrevious: stepIndex > 0
                        ? () => _goToClause(steps[stepIndex - 1])
                        : null,
                    onNext: stepIndex + 1 < steps.length
                        ? () => _goToClause(steps[stepIndex + 1])
                        : null,
                    onAncestorSelected: _showInSentence,
                  ),
                  AppSpacing.gapVerticalMd,
                  OutlinedButton.icon(
                    onPressed: _showSentenceStructure,
                    icon: const Icon(Icons.account_tree_outlined),
                    label: const Text('View sentence structure'),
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

class _SentenceStructure extends StatelessWidget {
  const _SentenceStructure({
    required this.example,
    required this.focusedClause,
  });

  final GrammarBreakdownExample example;
  final GrammarClause focusedClause;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FractionallySizedBox(
      heightFactor: 0.8,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Sentence structure',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close sentence structure',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  for (final clause in example.clauses)
                    _ClauseLink(clause: clause, focusedClause: focusedClause),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClauseLink extends StatelessWidget {
  const _ClauseLink({required this.clause, required this.focusedClause});

  final GrammarClause clause;
  final GrammarClause focusedClause;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = clause.type.colorFor(theme.brightness);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          selected: clause == focusedClause,
          selectedTileColor: accent.withValues(alpha: 0.12),
          title: Text(
            clause.type.label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(clause.text, style: theme.textTheme.bodyMedium),
          onTap: () => Navigator.of(context).pop(clause),
        ),
        if (clause.children.isNotEmpty)
          Container(
            margin: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
            decoration: BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: accent)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final child in clause.children)
                  _ClauseLink(clause: child, focusedClause: focusedClause),
              ],
            ),
          ),
      ],
    );
  }
}
