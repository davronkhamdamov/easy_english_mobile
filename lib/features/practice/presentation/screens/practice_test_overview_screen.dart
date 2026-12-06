import 'package:flutter/material.dart';

import '../../domain/entities/ielts_practice_test.dart';
import 'practice_test_begin_screen.dart';

class PracticeTestOverviewScreen extends StatelessWidget {
  final IeltsPracticeTest test;
  final ValueChanged<WidgetBuilder?>? onPracticePaused;

  const PracticeTestOverviewScreen({
    super.key,
    required this.test,
    this.onPracticePaused,
  });

  static Route<void> route(
    IeltsPracticeTest test, {
    ValueChanged<WidgetBuilder?>? onPracticePaused,
  }) => MaterialPageRoute<void>(
    builder: (_) => test.isSingleReadingExercise
        ? PracticeTestBeginScreen(
            test: test.reading.single,
            enableQuestionExplanation: true,
            onPracticePaused: onPracticePaused,
          )
        : PracticeTestOverviewScreen(
            test: test,
            onPracticePaused: onPracticePaused,
          ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final speakingPrompts = [
      for (final part in [1, 2, 3])
        ...test.speaking.where((prompt) => prompt.part == part),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(test.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(test.category, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            const Text('Choose a skill to practise.'),
            _skill(context, 'Reading', Icons.menu_book_outlined, [
              for (final exercise in test.reading)
                (
                  exercise.title,
                  PracticeTestBeginScreen(
                    test: exercise,
                    enableQuestionExplanation: true,
                    onPracticePaused: onPracticePaused,
                  ),
                ),
            ]),
            _skill(context, 'Listening', Icons.headphones_outlined, [
              for (final exercise in test.listening)
                (
                  exercise.test.title,
                  PracticeTestBeginScreen(
                    test: exercise.test,
                    audioUrl: exercise.audioUrl,
                    onPracticePaused: onPracticePaused,
                  ),
                ),
            ]),
            _skill(context, 'Writing', Icons.edit_outlined, [
              for (final prompt in test.writing)
                (
                  prompt.title,
                  PracticeTestBeginScreen.writing(
                    prompt: prompt,
                    onPracticePaused: onPracticePaused,
                  ),
                ),
            ]),
            _skill(context, 'Speaking', Icons.mic_none, [
              for (final prompt in speakingPrompts)
                (
                  prompt.topic,
                  PracticeTestBeginScreen.speaking(prompt: prompt),
                ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _skill(
    BuildContext context,
    String title,
    IconData icon,
    List<(String, Widget)> exercises,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: Icon(icon),
              title: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: exercises.isEmpty
                  ? const Text('Unavailable in this test')
                  : null,
            ),
            for (final (label, screen) in exercises)
              ListTile(
                title: Text(label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => screen)),
              ),
          ],
        ),
      ),
    );
  }
}
