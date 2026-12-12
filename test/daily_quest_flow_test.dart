import 'dart:async';
import 'package:easy_english/design_system/components/choice/ds_choice_option_tile.dart';
import 'package:easy_english/design_system/components/loading/test_loading_skeleton.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:easy_english/features/dashboard/data/models/daily_quest_model.dart';
import 'package:easy_english/features/dashboard/presentation/screens/daily_quest_screen.dart';
import 'package:easy_english/features/mock_exam/data/datasources/mock_exam_remote_datasource.dart';
import 'package:easy_english/features/mock_exam/data/repositories/mock_exam_repository_impl.dart';
import 'package:easy_english/features/mock_exam/presentation/providers/mock_exam_provider.dart';
import 'package:easy_english/features/mock_exam/presentation/screens/mock_result_screen.dart';
import 'package:easy_english/features/text_lab/presentation/screens/ielts_article_test_screen.dart';
import 'mock_exam_test.dart' show MockApiClient;

void main() {
  final quest = DailyQuestResponseModel.fromJson({
    'quest': {
      'id': 'quest',
      'date': '2026-11-29',
      'quest_type': 'reading',
      'title': 'Assigned test',
      'target_id': 'library-item',
      'paper_id': 'daily-quest-2026-11-29',
    },
    'streak': <String, dynamic>{},
  }).toEntity();

  test('preserves assigned target and resolvable paper ID', () {
    expect(quest.targetId, 'library-item');
    expect(quest.paperId, 'daily-quest-2026-11-29');
  });

  testWidgets('shows animated skeleton until loading finishes', (tester) async {
    final response = Completer<http.Response>();
    final provider = MockExamProvider(
      repository: MockExamRepositoryImpl(
        remoteDatasource: MockExamRemoteDatasourceImpl(
          apiClient: MockApiClient(onGet: (_) => response.future),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DailyQuestScreen(quest: quest, provider: provider),
      ),
    );
    expect(find.byType(TestLoadingSkeleton), findsOneWidget);
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(TestLoadingSkeleton),
        matching: find.byType(FadeTransition),
      ),
    );
    final before = fade.opacity.value;
    await tester.pump(const Duration(milliseconds: 500));
    expect(fade.opacity.value, isNot(before));
    expect(find.byType(IeltsArticleTestScreen), findsNothing);
    response.complete(http.Response('Unavailable', 404));
    await tester.pumpAndSettle();
    expect(find.byType(TestLoadingSkeleton), findsNothing);
    expect(find.text('Retry'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });

  testWidgets('retries the assigned paper with the same answers', (
    tester,
  ) async {
    String? loadedPath;
    final submissions = <Map<String, dynamic>>[];
    final provider = MockExamProvider(
      repository: MockExamRepositoryImpl(
        remoteDatasource: MockExamRemoteDatasourceImpl(
          apiClient: MockApiClient(
            onGet: (path) async {
              loadedPath = path;
              return http.Response(
                jsonEncode({
                  'id': quest.paperId,
                  'title': 'Assigned test',
                  'duration_minutes': 15,
                  'sections': [
                    {
                      'id': 'reading-section',
                      'skill': 'reading',
                      'passages': [
                        {
                          'id': 'passage',
                          'title': 'Passage',
                          'content': 'The assigned passage text.',
                          'questions': [
                            {
                              'id': 'q1',
                              'prompt': 'Your answer?',
                              'question_type': 'short_answer',
                            },
                            {
                              'id': 'q2',
                              'prompt': 'Which option appears in the passage?',
                              'question_type': 'multiple_choice',
                              'options': [
                                'A: First option',
                                'B : Second option',
                              ],
                            },
                            {
                              'id': 'q3',
                              'prompt': 'When does the library close?',
                              'question_type': 'multiple_choice',
                              'options': ['Up to 8:30 p.m.', '9:00 p.m.'],
                            },
                          ],
                        },
                      ],
                    },
                  ],
                }),
                200,
              );
            },
            onPost: (path, body) async {
              expect(path, '/api/v1/mock-exam/submit/');
              submissions.add(body);
              if (submissions.length == 1) {
                return http.Response('Unavailable', 503);
              }
              return http.Response(
                jsonEncode({
                  'id': 'quest-result',
                  'exam_paper_id': quest.paperId,
                  'overall_band': 7.0,
                }),
                201,
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DailyQuestScreen(quest: quest, provider: provider),
      ),
    );
    await tester.pumpAndSettle();
    expect(loadedPath, '/api/v1/mock-exam/${quest.paperId}');
    expect(find.byType(IeltsArticleTestScreen), findsOneWidget);
    final screen = tester.widget<IeltsArticleTestScreen>(
      find.byType(IeltsArticleTestScreen),
    );
    expect(
      screen.initialTest!.markdownContent,
      contains('The assigned passage text.'),
    );
    expect(screen.initialTest!.questions.map((q) => q.id), ['q1', 'q2', 'q3']);
    expect(screen.allowTestSwitch, isFalse);
    expect(find.byTooltip('Select IELTS Passage'), findsNothing);
    await tester.tap(find.text('Answer Questions (3)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit IELTS Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit & Score'));
    await tester.pumpAndSettle();
    expect(submissions, isEmpty);
    expect(
      find.text('Answer every question to complete the daily quest.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '  My answer  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    final option = find.widgetWithText(DSChoiceOptionTile, 'Second option');
    await tester.ensureVisible(option);
    expect(
      find.descendant(of: option, matching: find.text('B')),
      findsOneWidget,
    );
    await tester.tap(option);
    await tester.pumpAndSettle();

    final plainOption = find.widgetWithText(
      DSChoiceOptionTile,
      'Up to 8:30 p.m.',
    );
    await tester.ensureVisible(plainOption);
    expect(
      find.descendant(of: plainOption, matching: find.text('A')),
      findsOneWidget,
    );
    expect(find.text('Up to 8'), findsNothing);
    await tester.tap(plainOption);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit IELTS Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit & Score'));
    await tester.pumpAndSettle();
    expect(submissions.single['exam_paper_id'], quest.paperId);
    expect(submissions.single['user_answers'], {
      'q1': 'My answer',
      'q2': 'B : Second option',
      'q3': 'Up to 8:30 p.m.',
    });
    expect(
      find.text('Could not save your answers. Please try again.'),
      findsOneWidget,
    );
    expect(find.byType(IeltsArticleTestScreen), findsOneWidget);
    expect(provider.lastResult, isNull);

    await tester.tap(find.text('Submit IELTS Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit & Score'));
    await tester.pumpAndSettle();
    expect(submissions, hasLength(2));
    expect(submissions.last['user_answers'], submissions.first['user_answers']);
    expect(provider.lastResult?.id, 'quest-result');
    expect(find.byType(MockResultScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });

  testWidgets('unavailable test offers retry without an empty exam', (
    tester,
  ) async {
    final provider = MockExamProvider(
      repository: MockExamRepositoryImpl(
        remoteDatasource: MockExamRemoteDatasourceImpl(
          apiClient: MockApiClient(
            onGet: (_) async => http.Response('Unavailable', 404),
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DailyQuestScreen(quest: quest, provider: provider),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(IeltsArticleTestScreen), findsNothing);
    await tester.pumpWidget(const SizedBox());
    provider.dispose();
  });
}
