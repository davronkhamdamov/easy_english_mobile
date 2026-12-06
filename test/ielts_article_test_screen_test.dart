import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/features/text_lab/data/ielts_article_test_data.dart';
import 'package:easy_english/features/text_lab/domain/entities/ielts_test_models.dart';
import 'package:easy_english/features/text_lab/presentation/screens/ielts_article_test_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IELTS Test Models & Presets Unit Tests', () {
    test('Presets contain all standard IELTS question types', () {
      final test = IeltsArticleTestPresets.urbanCanopyTest;
      expect(test.title, contains('The Urban Canopy'));
      expect(test.cefrLevel, equals('C1 Academic'));
      expect(test.questions, isNotEmpty);

      final questionTypes = test.questions.map((q) => q.type).toSet();
      expect(questionTypes.contains(IeltsQuestionType.matchingHeadings), isTrue);
      expect(questionTypes.contains(IeltsQuestionType.trueFalseNotGiven), isTrue);
      expect(questionTypes.contains(IeltsQuestionType.multipleChoiceSingle), isTrue);
      expect(questionTypes.contains(IeltsQuestionType.multipleChoiceMulti), isTrue);
      expect(questionTypes.contains(IeltsQuestionType.fillInTheBlank), isTrue);
      expect(questionTypes.contains(IeltsQuestionType.matchingFeatures), isTrue);
      expect(questionTypes.contains(IeltsQuestionType.shortAnswer), isTrue);
    });

    test('Total questions count calculates correctly across grouped questions', () {
      final test = IeltsArticleTestPresets.urbanCanopyTest;
      expect(test.totalQuestionsCount, greaterThanOrEqualTo(14));
    });
  });

  group('IeltsArticleTestScreen Widget & Interaction Tests', () {
    testWidgets('resumes an unfinished attempt on the questions page', (
      tester,
    ) async {
      IeltsArticleTestDraft? draft;
      await tester.pumpWidget(
        MaterialApp(
          home: IeltsArticleTestScreen(onExit: (value) => draft = value),
        ),
      );
      await tester.tap(find.textContaining('Answer Questions'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      expect(draft?.page, 1);

      await tester.pumpWidget(
        MaterialApp(home: IeltsArticleTestScreen(draft: draft)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Questions Overview'), findsOneWidget);
    });

    testWidgets('AI analysis is available only in answer review', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: IeltsArticleTestScreen(enableQuestionExplanation: true),
        ),
      );
      await tester.tap(find.textContaining('Answer Questions'));
      await tester.pumpAndSettle();
      final analyze = find.text('Analyze with AI');
      expect(analyze, findsNothing);
      await tester.tap(find.text('Submit IELTS Test'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit & Score'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review Answers'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(analyze.first);
      final explanation = find.text('Official Examiner Explanation & Citation');
      expect(
        tester.getTopLeft(analyze.first).dy,
        greaterThan(tester.getTopLeft(explanation.first).dy),
      );
      await tester.tap(analyze.first);
      await tester.pumpAndSettle();

      final warning = find.text('AI response may not be correct check that twice');
      expect(warning, findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(warning, findsNothing);
      expect(find.text('Questions Overview'), findsOneWidget);
    });

    testWidgets('Renders Reading Passage with article header and markdown content without header tabs', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: IeltsArticleTestScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('The Urban Canopy: Vertical Forests and Biophilic Architecture'), findsWidgets);
      // Header tabs and prompt are removed
      expect(find.text('Reading Passage'), findsNothing);
      expect(find.textContaining('Tap any word in the passage to inspect dictionary definitions'), findsNothing);
      expect(find.text('C1 Academic'), findsNothing);
      expect(find.textContaining('Ready to answer'), findsNothing);
      expect(find.textContaining('Answer Questions'), findsOneWidget);
    });

    testWidgets('Swiping or tapping Answer Questions navigates between passage and questions', (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() async => await tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: IeltsArticleTestScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Initially on passage page
      expect(find.textContaining('Answer Questions'), findsOneWidget);

      // Tap Answer Questions button in bottom bar to navigate to Questions page
      await tester.tap(find.textContaining('Answer Questions'));
      await tester.pumpAndSettle();

      // Now on Questions page
      expect(find.text('Questions Overview'), findsOneWidget);
      expect(find.text('Matching Headings'), findsWidgets);
      expect(find.text('True / False / Not Given'), findsWidgets);
      expect(find.text('Multiple Choice'), findsWidgets);
      expect(find.text('Sentence Completion'), findsWidgets);
      expect(find.text('Matching Features'), findsWidgets);
      expect(find.text('Short Answer'), findsWidgets);

      // Return to passage using back to passage button
      await tester.tap(find.byIcon(Icons.menu_book_rounded));
      await tester.pumpAndSettle();
      expect(find.textContaining('Answer Questions'), findsOneWidget);

      // Test horizontal swipe to questions page
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Questions Overview'), findsOneWidget);
    });

    testWidgets('Answering question and submitting on questions page opens score summary modal', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: IeltsArticleTestScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to questions page
      await tester.tap(find.textContaining('Answer Questions'));
      await tester.pumpAndSettle();

      // Tap Submit IELTS Test button in bottom action bar
      await tester.tap(find.text('Submit IELTS Test'));
      await tester.pumpAndSettle();

      expect(find.text('Submit IELTS Reading Test?'), findsOneWidget);

      // Confirm submit
      await tester.tap(find.text('Submit & Score'));
      await tester.pumpAndSettle();

      // Verify Band score modal appears
      expect(find.textContaining('IELTS BAND ESTIMATE:'), findsOneWidget);
      expect(find.text('Review Answers'), findsOneWidget);
    });
  });
}
