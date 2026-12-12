import 'package:easy_english/design_system/components/choice/ds_choice_option_tile.dart';
import 'package:easy_english/design_system/components/interactive_text/word_lookup_info.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown.dart';
import 'package:easy_english/features/text_lab/domain/entities/ielts_test_models.dart';
import 'package:easy_english/features/text_lab/presentation/screens/ielts_article_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'scores grouped answers and alternate text, then resets on retake',
    (tester) async {
      const questions = [
        IeltsTestQuestion(
          id: 'multi',
          questionNumber: '1–2',
          type: IeltsQuestionType.multipleChoiceMulti,
          prompt: 'Choose two options.',
          questionText: 'Which details are mentioned?',
          options: ['A: Rivers', 'B: Lakes', 'C: Streams'],
          correctAnswer: ['A', 'C'],
          explanation: 'Rivers and streams are mentioned.',
        ),
        IeltsTestQuestion(
          id: 'blank',
          questionNumber: '3',
          type: IeltsQuestionType.fillInTheBlank,
          prompt: 'Complete the sentence.',
          questionText: 'The reserve sits on a ___.',
          correctAnswer: 'ridge',
          acceptableAnswers: ['hillside'],
          explanation: 'The passage describes the hillside.',
        ),
        IeltsTestQuestion(
          id: 'headings',
          questionNumber: '4–5',
          type: IeltsQuestionType.matchingHeadings,
          prompt: 'Match each paragraph to a heading.',
          questionText: 'What is each paragraph about?',
          correctAnswer: {'A': 'i', 'B': 'ii'},
          headingsCatalog: {'i': 'The landscape', 'ii': 'The wildlife'},
          headingMatchItems: [
            HeadingMatchItem(
              paragraphId: 'A',
              paragraphLabel: 'Paragraph A',
              correctHeadingId: 'i',
            ),
            HeadingMatchItem(
              paragraphId: 'B',
              paragraphLabel: 'Paragraph B',
              correctHeadingId: 'ii',
            ),
          ],
          explanation: 'The first paragraph describes the landscape.',
        ),
        IeltsTestQuestion(
          id: 'features',
          questionNumber: '6',
          type: IeltsQuestionType.matchingFeatures,
          prompt: 'Match each feature.',
          questionText: 'What grows beside the river?',
          correctAnswer: {'Beside the river': 'A'},
          featuresCatalog: {'A': 'Alder', 'B': 'Pine'},
          featureMatchItems: [
            FeatureMatchItem(
              statement: 'Beside the river',
              correctOptionKey: 'A',
            ),
          ],
          explanation: 'The passage mentions alders beside the river.',
        ),
        IeltsTestQuestion(
          id: 'legacy',
          questionNumber: '7',
          type: IeltsQuestionType.matchingFeatures,
          prompt: 'Match each feature.',
          questionText: 'Which feature belongs to each category?',
          correctAnswer: '',
          explanation: 'No feature mappings were provided.',
        ),
      ];
      await tester.pumpWidget(
        const MaterialApp(
          home: IeltsArticleTestScreen(
            initialTest: _TestData(questions: questions),
          ),
        ),
      );
      await tester.tap(find.text('Answer Questions (5)'));
      await tester.pumpAndSettle();

      final rivers = find.widgetWithText(DSChoiceOptionTile, 'Rivers');
      final lakes = find.widgetWithText(DSChoiceOptionTile, 'Lakes');
      final streams = find.widgetWithText(DSChoiceOptionTile, 'Streams');
      expect(
        find.descendant(of: rivers, matching: find.text('A')),
        findsOneWidget,
      );
      expect(find.text('A: Rivers'), findsNothing);
      await tester.tap(rivers);
      await tester.pump();
      expect(find.text('1 of 5 question sections completed'), findsOneWidget);
      await tester.tap(lakes);
      await tester.pump();
      await tester.tap(streams);
      await tester.pumpAndSettle();
      expect(
        find.text('You can only select up to 2 options for this question.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), '  HILLSIDE  ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final firstHeading = find.byType(DropdownButton<String>).first;
      await tester.ensureVisible(firstHeading);
      await tester.tap(firstHeading);
      await tester.pumpAndSettle();
      await tester.tap(find.text('i. The landscape').last);
      await tester.pumpAndSettle();

      final alder = find.widgetWithText(ChoiceChip, 'A: Alder');
      await tester.ensureVisible(alder);
      await tester.tap(alder);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit IELTS Test'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('4 out of 5 questions (1 remaining)'),
        findsOneWidget,
      );
      await tester.tap(find.text('Submit & Score'));
      await tester.pumpAndSettle();

      expect(find.text('4 / 6 Points'), findsOneWidget);
      expect(find.text('IELTS BAND ESTIMATE: 7.0'), findsOneWidget);
      await tester.tap(find.text('Review Answers'));
      await tester.pumpAndSettle();
      final reviewedRivers = tester.widget<DSChoiceOptionTile>(rivers);
      expect(reviewedRivers.result, DSChoiceOptionResult.correct);
      expect(reviewedRivers.onTap, isNull);
      expect(
        tester.widget<DSChoiceOptionTile>(lakes).result,
        DSChoiceOptionResult.incorrect,
      );
      expect(
        tester.widget<DSChoiceOptionTile>(streams).result,
        DSChoiceOptionResult.missed,
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(
        tester.widget<DropdownButton<String>>(firstHeading).onChanged,
        isNull,
      );
      expect(
        find.text('Official Examiner Explanation & Citation'),
        findsNWidgets(5),
      );

      await tester.tap(find.text('View Band Results'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retake Test'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Answer Questions (5)'));
      await tester.pumpAndSettle();
      expect(find.text('0 of 5 question sections completed'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(tester.widget<DropdownButton<String>>(firstHeading).value, isNull);
    },
  );

  testWidgets('passage starts at Standard and applies each font preset', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: IeltsArticleTestScreen(initialTest: _TestData())),
    );

    double? passageFontSize() => tester
        .widget<DSRichMarkdown>(find.byType(DSRichMarkdown))
        .themeData!
        .p
        .fontSize;

    expect(passageFontSize(), 17.0);
    for (final (label, size) in [
      ('Small', 15.0),
      ('Large', 19.0),
      ('Extra Large', 21.0),
      ('Standard', 17.0),
    ]) {
      await tester.tap(find.byTooltip('Passage font size'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(passageFontSize(), size);
    }
  });

  testWidgets('timer pauses, resumes, and offers results at expiry', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: IeltsArticleTestScreen(initialTest: _TestData())),
    );
    await tester.pump(const Duration(seconds: 58));
    expect(find.text('00:02'), findsOneWidget);
    await tester.tap(find.text('00:02'));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('00:02'), findsOneWidget);

    await tester.tap(find.text('00:02'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Time Expired!'), findsOneWidget);
    await tester.tap(find.text('View Results'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 0 Points'), findsOneWidget);
    expect(find.text('IELTS BAND ESTIMATE: 5.0'), findsOneWidget);
  });

  testWidgets('word save feedback follows the exam across pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: IeltsArticleTestScreen(initialTest: _TestData())),
    );
    final onWordSaved = tester
        .widget<DSRichMarkdown>(find.byType(DSRichMarkdown))
        .onWordSaved!;
    await tester.tap(find.text('Answer Questions (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Questions Overview'), findsOneWidget);

    onWordSaved(
      const WordLookupInfo(
        word: 'ridge',
        cleanWord: 'ridge',
        definition: 'A long, narrow hilltop.',
      ),
      true,
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved "ridge" to your Word Bank!'), findsOneWidget);
  });
}

class _TestData extends IeltsArticleTestData {
  const _TestData({super.questions = const []})
    : super(
        id: 'test-passage',
        title: 'The Nature Reserve',
        subtitle: 'A short reading test',
        category: 'Reading',
        cefrLevel: '',
        readTime: '1 min',
        recommendedMinutes: 1,
        markdownContent: 'The reserve sits on a ridge.',
      );
}
