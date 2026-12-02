import 'package:flutter/material.dart';
import '../../../text_lab/domain/entities/ielts_test_models.dart';
import '../../../text_lab/presentation/screens/ielts_article_test_screen.dart';

/// Preparation page shown before opening a selected practice test.
class PracticeTestBeginScreen extends StatelessWidget {
  final IeltsArticleTestData test;

  const PracticeTestBeginScreen({super.key, required this.test});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Before you begin')),
      body: SafeArea(
        bottom: false,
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
              test.category.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(test.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(test.subtitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.schedule, size: 18),
                  label: Text('${test.recommendedMinutes} minutes'),
                ),
                Chip(
                  avatar: const Icon(Icons.checklist, size: 18),
                  label: Text('${test.totalQuestionsCount} questions'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Instructions', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            const _Guidance(
              icon: Icons.menu_book_outlined,
              text:
                  'Read the passage, then answer the questions using information from the text.',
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
            const SizedBox(height: 24),
            Text('Suggestions', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            const _Guidance(
              icon: Icons.notifications_off_outlined,
              text: 'Find a quiet place and set aside enough time to focus.',
            ),
            const _Guidance(
              icon: Icons.search,
              text:
                  'Skim for the main idea first, then scan for details and supporting evidence.',
            ),
            const _Guidance(
              icon: Icons.lightbulb_outline,
              text:
                  'If a question feels difficult, move on and return to it before submitting.',
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Center(
            heightFactor: 1,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(200, 52)),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => IeltsArticleTestScreen(
                    initialTest: test,
                    screenTitle: test.title,
                    allowTestSwitch: false,
                  ),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Begin'),
            ),
          ),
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
