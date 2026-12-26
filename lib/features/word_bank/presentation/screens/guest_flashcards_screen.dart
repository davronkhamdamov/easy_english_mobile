import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

class GuestFlashcardsScreen extends StatefulWidget {
  const GuestFlashcardsScreen({super.key});

  @override
  State<GuestFlashcardsScreen> createState() => _GuestFlashcardsScreenState();
}

class _GuestFlashcardsScreenState extends State<GuestFlashcardsScreen> {
  static const _cards = [
    (
      word: 'curious',
      meaning: 'Wanting to know or learn something.',
      example: 'I’m curious about how it works.',
    ),
    (
      word: 'usually',
      meaning: 'Most of the time.',
      example: 'I usually walk to school.',
    ),
    (
      word: 'improve',
      meaning: 'To get better or make something better.',
      example: 'I want to improve my English.',
    ),
    (
      word: 'confident',
      meaning: 'Sure that you can do something well.',
      example: 'She feels confident speaking English.',
    ),
  ];

  int _index = 0;
  int _known = 0;
  bool _revealed = false;

  void _rate(int index, {required bool known}) {
    if (_index != index) return;
    setState(() {
      if (known) _known++;
      _index++;
      _revealed = false;
    });
  }

  void _restart() => setState(() {
    _index = 0;
    _known = 0;
    _revealed = false;
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Word practice')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _index == _cards.length
                    ? [
                        Text(
                          'Round complete',
                          style: theme.textTheme.headlineSmall,
                        ),
                        AppSpacing.gapVerticalSm,
                        Text('You knew $_known of ${_cards.length} words.'),
                        AppSpacing.gapVerticalLg,
                        FilledButton(
                          onPressed: _restart,
                          child: const Text('Play again'),
                        ),
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Back to sign in'),
                        ),
                      ]
                    : _buildCard(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCard(BuildContext context) {
    final index = _index;
    final card = _cards[index];
    final theme = Theme.of(context);
    final isLeftToRight = Directionality.of(context) == TextDirection.ltr;
    return [
      Text(
        'Card ${index + 1} of ${_cards.length}',
        textAlign: TextAlign.center,
        style: theme.textTheme.labelLarge,
      ),
      AppSpacing.gapVerticalSm,
      Dismissible(
        key: ValueKey(index),
        direction: DismissDirection.horizontal,
        resizeDuration: null,
        movementDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        onDismissed: (direction) => _rate(
          index,
          known: (direction == DismissDirection.startToEnd) == isLeftToRight,
        ),
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: theme.colorScheme.surfaceContainerHigh,
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => setState(() => _revealed = !_revealed),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 210),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          card.word,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        AppSpacing.gapVerticalSm,
                        if (_revealed) ...[
                          Text(card.meaning, textAlign: TextAlign.center),
                          AppSpacing.gapVerticalXs,
                          Text(
                            card.example,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ] else
                          const Text('Tap for meaning'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      AppSpacing.gapVerticalMd,
      const Text(
        'Swipe left to review, or right if you know it.',
        textAlign: TextAlign.center,
      ),
      AppSpacing.gapVerticalSm,
      Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          OutlinedButton(
            onPressed: () => _rate(index, known: false),
            child: const Text('Still learning'),
          ),
          FilledButton.tonal(
            onPressed: () => _rate(index, known: true),
            child: const Text('I know it'),
          ),
        ],
      ),
    ];
  }
}
