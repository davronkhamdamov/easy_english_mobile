import 'package:flutter/material.dart';

import '../../../mock_exam/presentation/widgets/audio_player_widget.dart';
import '../../../speaking/domain/entities/speaking_prompt.dart';
import '../../../speaking/presentation/screens/speaking_screen.dart';
import '../../../text_lab/domain/entities/ielts_test_models.dart';
import '../../../text_lab/presentation/screens/ielts_article_test_screen.dart';
import '../../../writing/domain/entities/writing_prompt.dart';
import '../../../writing/presentation/screens/writing_screen.dart';

/// Preparation page shown before opening a selected practice test.
class PracticeTestBeginScreen extends StatelessWidget {
  final String _category;
  final String _title;
  final String? _subtitle;
  final List<Chip> _details;
  final List<_Guidance> _instructions;
  final List<_Guidance> _suggestions;
  final WidgetBuilder _buildExercise;

  const PracticeTestBeginScreen._({
    super.key,
    required String category,
    required String title,
    String? subtitle,
    List<Chip> details = const [],
    required List<_Guidance> instructions,
    required List<_Guidance> suggestions,
    required WidgetBuilder buildExercise,
  }) : _category = category,
       _title = title,
       _subtitle = subtitle,
       _details = details,
       _instructions = instructions,
       _suggestions = suggestions,
       _buildExercise = buildExercise;

  factory PracticeTestBeginScreen({
    Key? key,
    required IeltsArticleTestData test,
    String? audioUrl,
    bool enableQuestionExplanation = false,
    ValueChanged<WidgetBuilder?>? onPracticePaused,
  }) => PracticeTestBeginScreen._(
    key: key,
    category: test.category,
    title: test.title,
    subtitle: test.subtitle,
    details: [
      Chip(
        avatar: const Icon(Icons.schedule, size: 18),
        label: Text('${test.recommendedMinutes} minutes'),
      ),
      Chip(
        avatar: const Icon(Icons.checklist, size: 18),
        label: Text('${test.totalQuestionsCount} questions'),
      ),
    ],
    instructions: [
      _Guidance(
        icon: audioUrl == null
            ? Icons.menu_book_outlined
            : Icons.headphones_outlined,
        text: audioUrl == null
            ? 'Read the passage, then answer the questions using information from the text.'
            : 'Play the audio and listen for the information you need to answer the questions.',
      ),
      const _Guidance(
        icon: Icons.rule_outlined,
        text:
            'Follow each question’s directions. Check word limits and how many answers to select.',
      ),
      const _Guidance(
        icon: Icons.fact_check_outlined,
        text:
            'Review your answers before submitting. After submission, use the explanations to learn from mistakes.',
      ),
    ],
    suggestions: [
      const _Guidance(
        icon: Icons.notifications_off_outlined,
        text: 'Find a quiet place and set aside enough time to focus.',
      ),
      _Guidance(
        icon: Icons.search,
        text: audioUrl == null
            ? 'Skim for the main idea first, then scan for details and supporting evidence.'
            : 'Preview the questions to know which details to listen for.',
      ),
      const _Guidance(
        icon: Icons.lightbulb_outline,
        text:
            'If a question feels difficult, move on and return to it before submitting.',
      ),
    ],
    buildExercise: (_) => _articleExercise(
      test: test,
      audioUrl: audioUrl,
      enableQuestionExplanation: enableQuestionExplanation,
      onPracticePaused: onPracticePaused,
    ),
  );

  static Widget _articleExercise({
    required IeltsArticleTestData test,
    required String? audioUrl,
    required bool enableQuestionExplanation,
    required ValueChanged<WidgetBuilder?>? onPracticePaused,
    IeltsArticleTestDraft? draft,
  }) => IeltsArticleTestScreen(
      initialTest: test,
      screenTitle: test.title,
      allowTestSwitch: false,
      enableQuestionExplanation: enableQuestionExplanation,
      media: audioUrl == null ? null : AudioPlayerWidget(audioUrl: audioUrl),
      draft: draft,
      onExit: onPracticePaused == null
          ? null
          : (pausedDraft) {
              if (pausedDraft != null) {
                onPracticePaused(
                  (_) => _articleExercise(
                      test: test,
                      audioUrl: audioUrl,
                      enableQuestionExplanation: enableQuestionExplanation,
                      onPracticePaused: onPracticePaused,
                      draft: pausedDraft,
                    ),
                );
              } else if (draft != null) {
                onPracticePaused(null);
              }
            },
  );

  factory PracticeTestBeginScreen.writing({
    Key? key,
    required WritingPrompt prompt,
    ValueChanged<WidgetBuilder?>? onPracticePaused,
  }) => PracticeTestBeginScreen._(
    key: key,
    category: 'Writing',
    title: prompt.title,
    instructions: const [
      _Guidance(
        icon: Icons.rule_outlined,
        text:
            'Read the prompt and identify everything your response needs to cover.',
      ),
      _Guidance(
        icon: Icons.edit_outlined,
        text:
            'Use clear paragraphs and follow the word count shown with the prompt.',
      ),
      _Guidance(
        icon: Icons.fact_check_outlined,
        text: 'Review your response, then submit it for feedback.',
      ),
    ],
    suggestions: const [
      _Guidance(
        icon: Icons.list_alt_outlined,
        text: 'Outline your response before you start writing.',
      ),
      _Guidance(
        icon: Icons.lightbulb_outline,
        text: 'Group related ideas and use relevant details to support them.',
      ),
      _Guidance(
        icon: Icons.spellcheck,
        text: 'Leave time to check your grammar, spelling, and punctuation.',
      ),
    ],
    buildExercise: (_) => _writingExercise(prompt, onPracticePaused),
  );

  static Widget _writingExercise(
    WritingPrompt prompt,
    ValueChanged<WidgetBuilder?>? onPracticePaused, [
    String initialEssay = '',
  ]) => WritingScreen(
    initialTaskType: prompt.taskType,
    initialPrompt: prompt,
    initialEssay: initialEssay,
    onExit: onPracticePaused == null
        ? null
        : (essay) {
            if (essay != null) {
              onPracticePaused(
                (_) => _writingExercise(prompt, onPracticePaused, essay),
              );
            } else if (initialEssay.isNotEmpty) {
              onPracticePaused(null);
            }
          },
  );

  factory PracticeTestBeginScreen.speaking({
    Key? key,
    required SpeakingPrompt prompt,
  }) => PracticeTestBeginScreen._(
    key: key,
    category: 'Speaking',
    title: prompt.topic.isEmpty ? prompt.title : prompt.topic,
    instructions: const [
      _Guidance(
        icon: Icons.rule_outlined,
        text: 'Read the prompt and answer the question directly.',
      ),
      _Guidance(
        icon: Icons.lightbulb_outline,
        text: 'Develop your answer with a reason, a detail, or an example.',
      ),
      _Guidance(
        icon: Icons.mic_none,
        text:
            'Record your answer, then review the transcript and request feedback.',
      ),
    ],
    suggestions: const [
      _Guidance(
        icon: Icons.notifications_off_outlined,
        text: 'Find a quiet place so the microphone can pick up your voice.',
      ),
      _Guidance(
        icon: Icons.lightbulb_outline,
        text: 'Speak at a natural pace and keep going if you make a mistake.',
      ),
    ],
    buildExercise: (_) => SpeakingScreen(initialPrompt: prompt),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Before you begin')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              _category.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(_title, style: theme.textTheme.headlineSmall),
            if (_subtitle case final subtitle?) ...[
              const SizedBox(height: 8),
              Text(subtitle, style: theme.textTheme.bodyMedium),
            ],
            if (_details.isNotEmpty) ...[
              const SizedBox(height: 20),
              Wrap(spacing: 12, runSpacing: 8, children: _details),
            ],
            const SizedBox(height: 24),
            Text('Instructions', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            ..._instructions,
            const SizedBox(height: 24),
            Text('Suggestions', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            ..._suggestions,
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                visualDensity: VisualDensity.standard,
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: _buildExercise),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Begin'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Guidance extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Guidance({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}
