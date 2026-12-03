import 'package:flutter/material.dart';
import 'package:easy_english/features/practice/presentation/screens/practice_test_begin_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/features/practice/presentation/screens/practice_tests_list_screen.dart';
import 'package:easy_english/features/practice/presentation/widgets/ielts_exam_tests_section_widget.dart';
import 'package:easy_english/features/text_lab/data/ielts_article_test_data.dart';
import 'package:easy_english/features/text_lab/domain/entities/ielts_test_models.dart';
import 'package:easy_english/features/text_lab/presentation/screens/ielts_article_test_screen.dart';

void main() {
  const testItems = IeltsArticleTestPresets.allTests;
  group('IeltsExamTestsSectionWidget Tests', () {
    testWidgets(
      'renders Practice Tests header matching grammar style without Test 1,2,3 badge',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IeltsExamTestsSectionWidget(testItems: testItems),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify Header
        expect(find.text('Practice Tests'), findsOneWidget);
        expect(find.byIcon(Icons.chevron_right_rounded), findsWidgets);

        // Verify "TESTS 1, 2, 3" badge is removed
        expect(find.text('TESTS 1, 2, 3'), findsNothing);
        expect(find.text('Test 1'), findsNothing);
        expect(find.text('Test 2'), findsNothing);
        expect(find.text('Test 3'), findsNothing);
      },
    );

    testWidgets(
      'shows all test items matching grammar style and not categorized by skill',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IeltsExamTestsSectionWidget(testItems: testItems),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify all test item titles are present
        expect(
          find.text(
            'The Urban Canopy: Vertical Forests and Biophilic Architecture',
          ),
          findsOneWidget,
        );
        expect(
          find.text('The Bilingual Brain: Neuroplasticity & Executive Control'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Harnessing the Deep: Marine Kinetic Energy & Tidal Microgrids',
          ),
          findsOneWidget,
        );

        // Verify eyebrows are categories (not "Test 1, 2, 3")
        expect(find.text('ARCHITECTURE & ECOLOGY'), findsOneWidget);
        expect(find.text('COGNITIVE SCIENCE'), findsOneWidget);
        expect(find.text('MARINE HYDROLOGY'), findsOneWidget);

        // Verify C1 Academic badge on top right is removed
        expect(find.text('C1 Academic'), findsNothing);

        // Verify grammar-like bottom action cards
        expect(find.text('Exam'), findsWidgets);
        expect(find.byIcon(Icons.assignment_turned_in_rounded), findsWidgets);

        // Verify NO skill category tabs (Reading, Listening, Writing, Speaking)
        expect(find.text('Reading'), findsNothing);
        expect(find.text('Listening'), findsNothing);
        expect(find.text('Writing'), findsNothing);
        expect(find.text('Speaking'), findsNothing);
      },
    );

    testWidgets(
      'tapping first card invokes onOpenTest callback with test data',
      (tester) async {
        IeltsArticleTestData? openedTest;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IeltsExamTestsSectionWidget(
                  testItems: testItems,
                  onOpenTest: (test) => openedTest = test,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.text(
            'The Urban Canopy: Vertical Forests and Biophilic Architecture',
          ),
        );
        await tester.pumpAndSettle();

        expect(openedTest, isNotNull);
        expect(openedTest!.id, IeltsArticleTestPresets.urbanCanopyTest.id);
      },
    );

    testWidgets(
      'tapping second card invokes onOpenTest callback with second test data',
      (tester) async {
        IeltsArticleTestData? openedTest;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IeltsExamTestsSectionWidget(
                  testItems: testItems,
                  onOpenTest: (test) => openedTest = test,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.text('The Bilingual Brain: Neuroplasticity & Executive Control'),
        );
        await tester.pumpAndSettle();

        expect(openedTest, isNotNull);
        expect(
          openedTest!.id,
          IeltsArticleTestPresets.cognitiveNeuroscienceTest.id,
        );
      },
    );

    testWidgets(
      'tapping a test card shows preparation before starting the selected test when onOpenTest is null',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IeltsExamTestsSectionWidget(testItems: testItems),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.text(
            'The Urban Canopy: Vertical Forests and Biophilic Architecture',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PracticeTestBeginScreen), findsOneWidget);
        expect(find.byType(IeltsArticleTestScreen), findsNothing);
        expect(find.text('Instructions'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Suggestions'),
          250,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Suggestions'), findsOneWidget);
        final begin = find.widgetWithText(FilledButton, 'Begin');
        expect(
          tester.getCenter(begin).dx,
          closeTo(
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
            1,
          ),
        );
        await tester.tap(begin);
        await tester.pumpAndSettle();
        final exam = tester.widget<IeltsArticleTestScreen>(
          find.byType(IeltsArticleTestScreen),
        );
        expect(exam.initialTest, same(IeltsArticleTestPresets.urbanCanopyTest));
        expect(exam.allowTestSwitch, isFalse);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('tapping header invokes onSeeAllTap callback when provided', (
      tester,
    ) async {
      bool seeAllTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: IeltsExamTestsSectionWidget(
                testItems: testItems,
                onSeeAllTap: () => seeAllTapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Practice Tests'));
      await tester.pumpAndSettle();

      expect(seeAllTapped, isTrue);
    });

    testWidgets(
      'tapping header opens PracticeTestsListScreen when onSeeAllTap is null',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: IeltsExamTestsSectionWidget(testItems: testItems),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Practice Tests'));
        await tester.pumpAndSettle();

        expect(find.byType(PracticeTestsListScreen), findsOneWidget);
      },
    );
  });

  group('PracticeTestsListScreen Tests', () {
    testWidgets('renders all test items in list screen with details', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() async => await tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(home: PracticeTestsListScreen(initialTests: testItems)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Practice Tests'), findsOneWidget);

      // Verify all tests are rendered in the list
      expect(
        find.text(
          'The Urban Canopy: Vertical Forests and Biophilic Architecture',
        ),
        findsOneWidget,
      );
      expect(
        find.text('The Bilingual Brain: Neuroplasticity & Executive Control'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Harnessing the Deep: Marine Kinetic Energy & Tidal Microgrids',
        ),
        findsOneWidget,
      );

      expect(find.text('ARCHITECTURE & ECOLOGY'), findsOneWidget);
      expect(find.text('COGNITIVE SCIENCE'), findsOneWidget);
      expect(find.text('MARINE HYDROLOGY'), findsOneWidget);

      // Verify C1 Academic badge on top right is removed
      expect(find.text('C1 Academic'), findsNothing);

      expect(find.text('Take Exam'), findsNWidgets(3));
    });

    testWidgets(
      'tapping a test card in PracticeTestsListScreen shows preparation before starting the selected test',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(home: PracticeTestsListScreen(initialTests: testItems)),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.text(
            'The Urban Canopy: Vertical Forests and Biophilic Architecture',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(PracticeTestBeginScreen), findsOneWidget);
        expect(find.byType(IeltsArticleTestScreen), findsNothing);
        expect(find.text('Instructions'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Suggestions'),
          250,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Suggestions'), findsOneWidget);
        final begin = find.widgetWithText(FilledButton, 'Begin');
        expect(
          tester.getCenter(begin).dx,
          closeTo(
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2,
            1,
          ),
        );
        await tester.tap(begin);
        await tester.pumpAndSettle();
        final exam = tester.widget<IeltsArticleTestScreen>(
          find.byType(IeltsArticleTestScreen),
        );
        expect(exam.initialTest, same(IeltsArticleTestPresets.urbanCanopyTest));
        expect(exam.allowTestSwitch, isFalse);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('supports pull-to-refresh on PracticeTestsListScreen', (
      tester,
    ) async {
      bool refreshed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: PracticeTestsListScreen(
            initialTests: testItems,
            onRefresh: () async => refreshed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(refreshed, isTrue);
    });
  });
}
