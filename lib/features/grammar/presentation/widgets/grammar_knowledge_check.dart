import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';

class GrammarKnowledgeCheck extends StatefulWidget {
  const GrammarKnowledgeCheck({super.key, required this.quiz});

  final GrammarBreakdownQuiz quiz;

  @override
  State<GrammarKnowledgeCheck> createState() => _GrammarKnowledgeCheckState();
}

class _GrammarKnowledgeCheckState extends State<GrammarKnowledgeCheck> {
  int? _answer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiz = widget.quiz;
    final correct = _answer == quiz.correctIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(quiz.question, style: theme.textTheme.titleMedium),
        AppSpacing.gapVerticalSm,
        for (final (index, option) in quiz.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Semantics(
              selected: _answer == index,
              child: OutlinedButton(
                onPressed: () => setState(() => _answer = index),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  visualDensity: VisualDensity.standard,
                  alignment: AlignmentDirectional.centerStart,
                  backgroundColor: _answer == index
                      ? theme.colorScheme.primaryContainer
                      : null,
                  foregroundColor: _answer == index
                      ? theme.colorScheme.onPrimaryContainer
                      : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      _answer == index
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 18,
                    ),
                    AppSpacing.gapHorizontalSm,
                    Expanded(child: Text(option)),
                  ],
                ),
              ),
            ),
          ),
        if (_answer != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    correct ? 'Correct' : 'Incorrect',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: correct
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                    ),
                  ),
                  Text(quiz.explanation),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
