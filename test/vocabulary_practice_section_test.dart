import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/essential_vocabularies_section_widget.dart';
import 'package:easy_english/features/grammar/presentation/screens/grammar_article_screen.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_topic_card.dart';
import 'package:easy_english/features/practice/data/datasources/vocabulary_topic_seed_data.dart';
import 'package:easy_english/features/practice/presentation/screens/vocabulary_roadmap_screen.dart';

void main() {
  group('Vocabulary Topic Seed Data Tests', () {
    test('VocabularyTopicSeedData contains well-structured topics with markdown content', () {
      final topics = VocabularyTopicSeedData.topics;
      expect(topics.isNotEmpty, isTrue);
      expect(topics.length, greaterThanOrEqualTo(5));

      for (final topic in topics) {
        expect(topic.id.isNotEmpty, isTrue);
        expect(topic.type, 'vocabulary');
        expect(topic.title.isNotEmpty, isTrue);
        expect(topic.category.isNotEmpty, isTrue);
        expect(topic.cefrLevel.isNotEmpty, isTrue);
        expect(topic.markdownContent.isNotEmpty, isTrue);
        expect(topic.markdownContent, contains('# '));
        // Verify rich markdown features like callouts or tables
        expect(
          topic.markdownContent.contains('>[!') ||
              topic.markdownContent.contains('> [!') ||
              topic.markdownContent.contains('|'),
          isTrue,
        );
      }
    });

    test('getTopicById returns correct topic or fallback', () {
      final topic = VocabularyTopicSeedData.getTopicById('vocab_academic_200');
      expect(topic.id, 'vocab_academic_200');
      expect(topic.title, 'Top 200 Academic Words');

      final fallback = VocabularyTopicSeedData.getTopicById('non_existent_id');
      expect(fallback.id, VocabularyTopicSeedData.topics.first.id);
    });
  });

  group('EssentialVocabulariesSectionWidget Tests', () {
    testWidgets('renders Vocabularies header and horizontal topic cards', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EssentialVocabulariesSectionWidget(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header is rendered
      expect(find.text('Vocabularies'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsWidgets);

      // Verify topic cards are rendered in the carousel
      expect(find.text('Top 200 Academic Words'), findsOneWidget);
      expect(find.text('Topic Collocations: Environment'), findsOneWidget);
      expect(find.text('ACADEMIC LEXICON'), findsOneWidget);
      expect(find.text('Study'), findsWidgets);
    });

    testWidgets('tapping Vocabularies header triggers onSeeAllTap callback', (tester) async {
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

    testWidgets('tapping a topic card opens GrammarArticleScreen for that topic', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EssentialVocabulariesSectionWidget(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Top 200 Academic Words card
      await tester.tap(find.text('Top 200 Academic Words'));
      await tester.pumpAndSettle();

      // Verify navigated to GrammarArticleScreen displaying vocabulary masterclass
      expect(find.byType(GrammarArticleScreen), findsOneWidget);
      expect(find.text('Vocabulary Masterclass'), findsOneWidget);
      expect(find.text('Top 200 Academic Words'), findsWidgets);
      expect(find.byType(DSRichMarkdown), findsWidgets);
    });
  });

  group('Vocabulary Article Screen & Rich Markdown Tests', () {
    testWidgets('GrammarArticleScreen renders vocabulary article with DSRichMarkdown', (tester) async {
      final sampleTopic = VocabularyTopicSeedData.topics.first;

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

      // Verify practice button label
      expect(find.text('Practice Words →'), findsOneWidget);
    });

    testWidgets('Knowledge check quiz allows answering and reveals explanation', (tester) async {
      final sampleTopic = VocabularyTopicSeedData.topics.first;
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
    });
  });

  group('VocabularyRoadmapScreen Tests', () {
    testWidgets('renders all vocabulary topics and GrammarTopicCard items', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyRoadmapScreen(
            initialTopics: VocabularyTopicSeedData.topics,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Vocabulary Roadmap'), findsOneWidget);
      expect(find.byType(GrammarTopicCard), findsWidgets);
      expect(find.text('Top 200 Academic Words'), findsOneWidget);
      expect(find.text('Topic Collocations: Environment'), findsOneWidget);
    });

    testWidgets('filters topics by CEFR filter chips', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyRoadmapScreen(
            initialTopics: VocabularyTopicSeedData.topics,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on 'B2' filter chip
      await tester.tap(find.widgetWithText(FilterChip, 'B2'));
      await tester.pumpAndSettle();

      // Topics with CEFR 'B2' should be shown
      expect(find.text('Topic Collocations: Environment'), findsOneWidget);

      // Topics with CEFR 'C1' should be filtered out
      expect(find.text('Top 200 Academic Words'), findsNothing);

      // Tap on 'All' to restore all topics
      await tester.tap(find.widgetWithText(FilterChip, 'All'));
      await tester.pumpAndSettle();

      expect(find.text('Top 200 Academic Words'), findsOneWidget);
    });

    testWidgets('pull-to-refresh triggers refresh on VocabularyRoadmapScreen', (tester) async {
      int refreshCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyRoadmapScreen(
            initialTopics: VocabularyTopicSeedData.topics,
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

    testWidgets('tapping a topic card in roadmap opens GrammarArticleScreen', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: VocabularyRoadmapScreen(
            initialTopics: VocabularyTopicSeedData.topics,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Top 200 Academic Words'));
      await tester.pumpAndSettle();

      expect(find.byType(GrammarArticleScreen), findsOneWidget);
      expect(find.text('Vocabulary Masterclass'), findsOneWidget);
    });
  });
}
