import 'dart:convert';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/practice/data/datasources/ielts_practice_test_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:easy_english/features/practice/presentation/screens/practice_test_begin_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_english/features/practice/presentation/screens/practice_tests_list_screen.dart';
import 'package:easy_english/features/practice/presentation/widgets/ielts_exam_tests_section_widget.dart';
import 'package:easy_english/features/speaking/presentation/screens/speaking_screen.dart';
import 'package:easy_english/features/text_lab/data/ielts_article_test_data.dart';
import 'package:easy_english/features/practice/domain/entities/ielts_practice_test.dart';
import 'package:easy_english/features/text_lab/presentation/screens/ielts_article_test_screen.dart';
import 'package:easy_english/features/writing/presentation/screens/writing_screen.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _PracticeCatalogClient extends ApiClient {
  @override
  Future<http.Response> get(String path) async {
    expect(path, '/api/v1/practice/content');
    const question = {
      'prompt': 'When does it open?',
      'options': ['9:00', '10:00'],
      'correctAnswer': '10:00',
    };
    const items = [
      {
        'id': 'read',
        'module': 'reading',
        'title': 'Library notice',
        'test_name': 'Starter Test',
        'passage_text': 'It opens at 10:00.',
        'questions': [question],
      },
      {
        'id': 'listen',
        'module': 'listening',
        'title': 'Library announcement',
        'test_name': 'Starter Test',
        'audio_url': 'data:audio/mpeg;base64,AA==',
        'questions': [question],
      },
      {
        'id': 'write',
        'module': 'writing',
        'title': 'Library funding',
        'test_name': 'Starter Test',
        'part': 'task_2',
        'question_prompt': 'Should libraries receive more funding?',
      },
      {
        'id': 'speak',
        'module': 'speaking',
        'title': 'Your favourite book',
        'test_name': 'Starter Test',
        'part': 'part_2',
        'question_prompt': 'Describe a book you enjoyed.',
        'cue_card_points': ['Say who wrote it.'],
      },
      {
        'id': 'speak-part-1',
        'module': 'speaking',
        'title': 'Reading habits',
        'test_name': 'Starter Test',
        'part': 'part_1',
        'question_prompt': 'How often do you read?',
      },
      {
        'id': 'letter',
        'module': 'writing',
        'title': 'Ask about opening hours',
        'exam_type': 'general_training',
        'test_name': 'Starter Test',
        'part': 'task_1_general',
        'question_prompt': 'Write to the librarian.',
      },
      {
        'id': 'grammar',
        'module': 'grammar',
        'title': 'Grammar',
        'test_name': 'Starter Test',
      },
    ];
    return http.Response(jsonEncode({'items': items}), 200);
  }
}

void main() {
  testWidgets(
    'a published paper shows preparation for each of the four skills',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      final tests = await IeltsPracticeTestRemoteDataSource(
        client: _PracticeCatalogClient(),
      ).fetchTests();
      expect(tests.map((test) => test.category), [
        'Academic',
        'General Training',
      ]);
      expect(tests.first.skills, [
        'Reading',
        'Listening',
        'Writing',
        'Speaking',
      ]);
      expect(tests.last.skills, ['Writing']);
      expect(tests.last.writing.single.taskType, 'task1');
      expect(tests.first.reading.single.questions.single.correctAnswer, 'B');
      expect(tests.first.reading.single.questions.single.options, [
        'A: 9:00',
        'B: 10:00',
      ]);

      await tester.pumpWidget(
        MaterialApp(home: PracticeTestsListScreen(initialTests: tests)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Reading • Listening • Writing • Speaking'),
        findsOneWidget,
      );
      await tester.tap(find.text('Starter Test').first);
      await tester.pumpAndSettle();

      Future<void> open(String title) async {
        final exercise = find.widgetWithText(ListTile, title);
        await tester.scrollUntilVisible(exercise, 120);
        await tester.ensureVisible(exercise);
        await tester.tap(exercise);
        await tester.pumpAndSettle();
        expect(find.byType(PracticeTestBeginScreen), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        expect(find.text('Instructions'), findsOneWidget);
      }

      Future<void> begin() async {
        final button = find.widgetWithText(FilledButton, 'Begin');
        await tester.scrollUntilVisible(
          button,
          180,
          scrollable: find.byType(Scrollable).last,
        );
        await http.runWithClient(() async {
          await tester.tap(button);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
        }, () => MockClient((_) async => http.Response('[]', 200)));
      }

      Future<void> back() async {
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();
      }

      await open('Library notice');
      expect(
        find.textContaining('Read the passage, then answer the questions'),
        findsOneWidget,
      );
      await back();
      await open('Library announcement');
      expect(find.textContaining('Play the audio and listen'), findsOneWidget);
      await back();
      await open('Library funding');
      expect(find.text('WRITING'), findsOneWidget);
      expect(find.textContaining('follow the word count'), findsOneWidget);
      expect(find.byType(Chip), findsNothing);
      expect(find.byType(WritingScreen), findsNothing);
      await begin();
      expect(
        tester
            .widget<WritingScreen>(find.byType(WritingScreen))
            .initialPrompt
            ?.id,
        'write',
      );
      await back();
      await tester.scrollUntilVisible(
        find.text('Your favourite book'),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        tester.getTopLeft(find.text('Reading habits')).dy,
        lessThan(tester.getTopLeft(find.text('Your favourite book')).dy),
      );
      await open('Reading habits');
      await begin();
      expect(
        tester
            .widget<SpeakingScreen>(find.byType(SpeakingScreen))
            .initialPrompt
            ?.part,
        1,
      );
      await back();
      await back();
      await open('Your favourite book');
      expect(find.text('SPEAKING'), findsOneWidget);
      expect(
        find.textContaining('answer the question directly'),
        findsOneWidget,
      );
      expect(find.byType(Chip), findsNothing);
      expect(find.byType(SpeakingScreen), findsNothing);
      await begin();
      final speaking = tester
          .widget<SpeakingScreen>(find.byType(SpeakingScreen))
          .initialPrompt;
      expect(speaking?.id, 'speak');
      expect(speaking?.cueCardPoints, ['Say who wrote it.']);
      expect(find.textContaining('Describe a book you enjoyed.'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  final testItems = [
    for (final article in IeltsArticleTestPresets.allTests)
      IeltsPracticeTest(
        id: article.id,
        title: article.title,
        category: article.category,
        description: article.subtitle,
        reading: [article],
      ),
  ];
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
        IeltsPracticeTest? openedTest;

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
        IeltsPracticeTest? openedTest;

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
        final begin = find.widgetWithText(FilledButton, 'Begin');
        expect(begin.hitTestable(), findsNothing);
        final instructions = find.byType(Scrollable).last;
        await tester.scrollUntilVisible(
          find.text('Suggestions'),
          250,
          scrollable: instructions,
        );
        expect(find.text('Suggestions'), findsOneWidget);
        await tester.scrollUntilVisible(begin, 250, scrollable: instructions);
        expect(
          tester
              .getBottomLeft(
                find.textContaining('If a question feels difficult'),
              )
              .dy,
          lessThan(tester.getTopLeft(begin).dy),
        );
        expect(
          tester.getSize(begin).width,
          tester.getSize(find.byType(ListView).last).width - 48,
        );
        final buttonSurface = find.descendant(
          of: begin,
          matching: find.byType(Material),
        );
        expect(tester.getSize(buttonSurface).height, 40);
        expect(tester.getSize(begin).height, greaterThanOrEqualTo(48));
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
        await tester.scrollUntilVisible(
          begin,
          250,
          scrollable: find.byType(Scrollable).last,
        );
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
