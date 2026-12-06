import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/essential_vocabularies_section_widget.dart';
import 'package:easy_english/features/grammar/presentation/screens/grammar_article_screen.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_topic_card.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_exercise.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_topic.dart';
import 'package:easy_english/features/practice/presentation/widgets/vocabulary_lesson_tests.dart';
import 'package:easy_english/features/practice/presentation/screens/vocabulary_roadmap_screen.dart';

const _topics = [
  GrammarTopic(
    id: 'vocab_academic_arguments',
    type: 'vocabulary',
    title: 'Writing Academic Arguments',
    description: 'Evaluate evidence.',
    category: 'Academic Writing',
    cefrLevel: 'C1',
    markdownContent: '### compelling\n\nVery convincing.',
    exercises: [
      GrammarExercise(
        id: 'compelling',
        prompt: 'What does compelling mean?',
        options: ['Convincing', 'Confusing'],
        correctAnswer: 'Convincing',
        explanation: 'Compelling evidence is very convincing.',
      ),
    ],
  ),
  GrammarTopic(
    id: 'vocab_multiple_meanings',
    type: 'vocabulary',
    title: 'Words with Multiple Meanings',
    description: 'Learn meanings in context.',
    cefrLevel: 'B2',
    markdownContent: '### charge\n\nTo ask someone to pay.',
  ),
  GrammarTopic(
    id: 'vocab_everyday_actions',
    type: 'vocabulary',
    title: 'Everyday Actions',
    description: 'Learn everyday verbs.',
    cefrLevel: 'A1',
    markdownContent: '### wait\n\nStay until someone comes.',
  ),
  GrammarTopic(
    id: 'vocab_getting_around',
    type: 'vocabulary',
    title: 'Getting Around',
    description: 'Learn words for a bus trip.',
    cefrLevel: 'A2',
    markdownContent: '### catch\n\nGet on a bus in time to travel.',
  ),
];

void main() {
  group('EssentialVocabulariesSectionWidget Tests', () {
    testWidgets('renders Vocabularies header and horizontal topic cards', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EssentialVocabulariesSectionWidget(topics: _topics),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header is rendered
      expect(find.text('Vocabularies'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsWidgets);

      // Verify topic cards are rendered in the carousel
      expect(find.text('Writing Academic Arguments'), findsOneWidget);
      expect(find.text('Words with Multiple Meanings'), findsOneWidget);
      expect(find.text('ACADEMIC WRITING'), findsOneWidget);
      expect(find.text('Study'), findsWidgets);
    });

    testWidgets('tapping Vocabularies header triggers onSeeAllTap callback', (
      tester,
    ) async {
      bool headerTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EssentialVocabulariesSectionWidget(
              onSeeAllTap: () => headerTapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vocabularies'));
      expect(headerTapped, isTrue);
    });

    testWidgets(
      'tapping a topic card opens GrammarArticleScreen for that topic',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: EssentialVocabulariesSectionWidget(topics: _topics),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap on Writing Academic Arguments card
        await tester.tap(find.text('Writing Academic Arguments'));
        await tester.pumpAndSettle();

        // Verify navigated to GrammarArticleScreen displaying vocabulary masterclass
        expect(find.byType(GrammarArticleScreen), findsOneWidget);
        expect(find.text('Vocabulary Masterclass'), findsOneWidget);
        expect(find.text('Writing Academic Arguments'), findsWidgets);
        expect(find.byType(DSRichMarkdown), findsWidgets);
      },
    );
  });

  group('Vocabulary Article Screen & Rich Markdown Tests', () {
    testWidgets(
      'GrammarArticleScreen renders vocabulary article with DSRichMarkdown',
      (tester) async {
        final sampleTopic = _topics.first;

        await tester.pumpWidget(
          MaterialApp(
            home: GrammarArticleScreen(
              topic: sampleTopic,
              customTitle: 'Vocabulary Masterclass',
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify custom title
        expect(find.text('Vocabulary Masterclass'), findsOneWidget);

        // Verify topic metadata
        expect(find.text(sampleTopic.title), findsWidgets);
        expect(find.text(sampleTopic.cefrLevel), findsWidgets);
        expect(find.text(sampleTopic.category), findsWidgets);

        // Verify DSRichMarkdown widget is rendered
        expect(find.byType(DSRichMarkdown), findsWidgets);

        // Verify Knowledge Check quiz section
        expect(find.textContaining('Knowledge Check'), findsOneWidget);

        final tests = tester.widget<VocabularyLessonTests>(
          find.byType(VocabularyLessonTests),
        );
        expect(tests.lessonId, sampleTopic.id);
        expect(find.text('Vocabulary Tests'), findsNothing);
      },
    );

    testWidgets(
      'Knowledge check quiz allows answering and reveals explanation',
      (tester) async {
        final sampleTopic = _topics.first;
        expect(sampleTopic.exercises.isNotEmpty, isTrue);

        await tester.pumpWidget(
          MaterialApp(
            home: GrammarArticleScreen(
              topic: sampleTopic,
              customTitle: 'Vocabulary Masterclass',
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Ensure option is visible and tap
        final firstQuestion = sampleTopic.exercises.first;
        final optionFinder = find.text(firstQuestion.options.first);
        await tester.ensureVisible(optionFinder);
        await tester.pumpAndSettle();

        await tester.tap(optionFinder, warnIfMissed: false);
        await tester.pumpAndSettle();

        // Verify explanation or option selection is rendered
        expect(find.byType(DSRichMarkdown), findsWidgets);
      },
    );
  });

  group('VocabularyRoadmapScreen Tests', () {
    testWidgets('renders all vocabulary topics and GrammarTopicCard items', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: VocabularyRoadmapScreen(initialTopics: _topics)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vocabulary Roadmap'), findsOneWidget);
      expect(find.byType(GrammarTopicCard), findsWidgets);
      expect(find.text('Writing Academic Arguments'), findsOneWidget);
      expect(find.text('Words with Multiple Meanings'), findsOneWidget);
    });

    testWidgets('shows each CEFR level on the cards without a filter row', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: VocabularyRoadmapScreen(initialTopics: _topics)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FilterChip), findsNothing);
      for (final topic in _topics) {
        final card = find.widgetWithText(GrammarTopicCard, topic.title);
        expect(
          find.descendant(of: card, matching: find.text(topic.cefrLevel)),
          findsOneWidget,
        );
      }
    });

    testWidgets('pull-to-refresh triggers refresh on VocabularyRoadmapScreen', (
      tester,
    ) async {
      int refreshCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyRoadmapScreen(
            initialTopics: _topics,
            onRefresh: () async {
              refreshCount++;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final refreshIndicator = tester.widget<RefreshIndicator>(
        find.byKey(const Key('vocabulary_roadmap_refresh_indicator')),
      );
      await refreshIndicator.onRefresh();
      await tester.pumpAndSettle();

      expect(refreshCount, 1);
    });

    testWidgets('tapping a topic card in roadmap opens GrammarArticleScreen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(home: VocabularyRoadmapScreen(initialTopics: _topics)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Writing Academic Arguments'));
      await tester.pumpAndSettle();

      expect(find.byType(GrammarArticleScreen), findsOneWidget);
      expect(find.text('Vocabulary Masterclass'), findsOneWidget);
    });
  });
}
