import 'dart:async';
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

  testWidgets('opens assigned passage and submits its paper ID and answers', (
    tester,
  ) async {
    String? loadedPath;
    Map<String, dynamic>? submitted;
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
              submitted = body;
              return http.Response('Unavailable', 503);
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
    expect(screen.initialTest!.questions.single.id, 'q1');
    expect(screen.allowTestSwitch, isFalse);
    expect(find.byTooltip('Select IELTS Passage'), findsNothing);
    await tester.tap(find.text('Answer Questions (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit IELTS Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit & Score'));
    await tester.pumpAndSettle();
    expect(submitted, isNull);
    expect(
      find.text('Answer every question to complete the daily quest.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '  My answer  ');
    await tester.tap(find.text('Submit IELTS Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit & Score'));
    await tester.pumpAndSettle();
    expect(submitted?['exam_paper_id'], quest.paperId);
    expect(submitted?['user_answers'], {'q1': 'My answer'});
    expect(
      find.text('Could not save your answers. Please try again.'),
      findsOneWidget,
    );
    expect(find.byType(IeltsArticleTestScreen), findsOneWidget);
    expect(provider.lastResult, isNull);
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
