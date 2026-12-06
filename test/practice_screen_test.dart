import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/design_system/components/loading/test_loading_skeleton.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/essential_vocabularies_section_widget.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/grammar_banner_carousel_widget.dart';
import 'package:easy_english/features/grammar/data/datasources/grammar_remote_datasource.dart';
import 'package:easy_english/features/grammar/data/repositories/grammar_repository_impl.dart';
import 'package:easy_english/features/grammar/presentation/providers/grammar_provider.dart';
import 'package:easy_english/features/grammar/presentation/screens/grammar_mistakes_screen.dart';
import 'package:easy_english/features/grammar/presentation/screens/grammar_roadmap_screen.dart';
import 'package:easy_english/features/practice/presentation/screens/practice_screen.dart';
import 'package:easy_english/features/practice/presentation/widgets/ielts_exam_tests_section_widget.dart';
import 'package:easy_english/features/youtube_listening/presentation/widgets/youtube_listening_feature_card.dart';

class MockPracticeApiClient extends ApiClient {
  final Future<http.Response> Function(String path)? onGet;

  MockPracticeApiClient({this.onGet});

  @override
  Future<http.Response> get(String path) async {
    if (onGet != null) return await onGet!(path);
    return http.Response('[]', 200);
  }
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> refreshPractice(WidgetTester tester) {
    final refreshIndicator = tester.widget<RefreshIndicator>(
      find.byKey(const Key('practice_screen_refresh_indicator')),
    );
    return http.runWithClient(
      refreshIndicator.onRefresh,
      () => MockClient((_) async => http.Response('[]', 200)),
    );
  }

  group('PracticeScreen Pull-to-Refresh & Presentation Tests', () {
    testWidgets(
      'Practice tests show loading, retry, cards, and confirmed empty states',
      (tester) async {
        final requests = <Completer<http.Response>>[];
        final grammarProvider = GrammarProvider(
          repository: GrammarRepositoryImpl(
            remoteDataSource: GrammarRemoteDataSourceImpl(
              client: MockPracticeApiClient(),
            ),
          ),
        );
        addTearDown(grammarProvider.dispose);

        await http.runWithClient(
          () async {
            await tester.pumpWidget(
              MaterialApp(
                home: PracticeScreen(grammarProvider: grammarProvider),
              ),
            );
            final section = find.byType(IeltsExamTestsSectionWidget);
            Finder inSection(Finder matching) =>
                find.descendant(of: section, matching: matching);

            final skeleton = inSection(find.byType(TestLoadingSkeleton));
            final empty = inSection(
              find.text('No practice tests are published yet.'),
            );
            final error = inSection(
              find.text('Practice tests could not be loaded.'),
            );
            final card = inSection(find.text('Writing Practice'));

            expect(requests, hasLength(1));
            expect(skeleton, findsOneWidget);
            expect(empty, findsNothing);

            requests[0].complete(http.Response('', 500));
            await tester.pumpAndSettle();
            expect(error, findsOneWidget);
            expect(skeleton, findsNothing);
            expect(empty, findsNothing);

            final retry = inSection(find.widgetWithText(TextButton, 'Retry'));
            await tester.ensureVisible(retry);
            await tester.tap(retry);
            await tester.pump();
            expect(requests, hasLength(2));
            expect(skeleton, findsOneWidget);
            expect(error, findsNothing);

            requests[1].complete(
              http.Response(
                jsonEncode([
                  {
                    'id': 'writing-1',
                    'module': 'writing',
                    'title': 'Writing Practice',
                    'question_prompt': 'Describe your hometown.',
                  },
                ]),
                200,
              ),
            );
            await tester.pumpAndSettle();
            expect(card, findsOneWidget);
            expect(skeleton, findsNothing);
            expect(empty, findsNothing);

            final refresh = tester
                .widget<RefreshIndicator>(find.byType(RefreshIndicator))
                .onRefresh;
            final refreshDone = refresh();
            await tester.pump();
            expect(requests, hasLength(3));
            expect(card, findsOneWidget);
            expect(skeleton, findsNothing);

            requests[2].complete(http.Response('[]', 200));
            await refreshDone;
            await tester.pumpAndSettle();
            expect(empty, findsOneWidget);
            expect(card, findsNothing);
            expect(skeleton, findsNothing);
          },
          () => MockClient((request) {
            if (request.url.path == '/api/v1/practice/content') {
              final response = Completer<http.Response>();
              requests.add(response);
              return response.future;
            }
            return Future.value(http.Response('[]', 200));
          }),
        );
      },
    );

    testWidgets('PracticeScreen renders all core practice feature cards and RefreshIndicator', (tester) async {
      final mockClient = MockPracticeApiClient(
        onGet: (path) async => http.Response(
          jsonEncode([
            {
              'id': 't1',
              'title': 'Test Topic',
              'cefr_level': 'B1',
              'description': 'Description',
              'is_completed': false,
              'progress_percent': 0,
            }
          ]),
          200,
        ),
      );
      final grammarProvider = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: mockClient),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PracticeScreen(grammarProvider: grammarProvider),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header Title in AppBar
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Practice')),
        findsOneWidget,
      );

      // Verify RefreshIndicator exists
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byKey(const Key('practice_screen_refresh_indicator')), findsOneWidget);

      // Verify core practice sections are rendered
      expect(find.byType(GrammarBannerCarouselWidget), findsOneWidget);
      expect(find.text('Vocabulary Tests'), findsNothing);
      expect(find.byType(EssentialVocabulariesSectionWidget), findsOneWidget);
      expect(find.byType(IeltsExamTestsSectionWidget), findsOneWidget);
      expect(find.byType(YoutubeListeningFeatureCard), findsNothing);
    });

    testWidgets('Pull-to-refresh gesture triggers custom onRefresh callback', (tester) async {
      int refreshCallCount = 0;
      final mockClient = MockPracticeApiClient(
        onGet: (path) async => http.Response(
          jsonEncode([
            {
              'id': 't1',
              'title': 'Test Topic',
              'cefr_level': 'B1',
              'description': 'Description',
              'is_completed': false,
              'progress_percent': 0,
            }
          ]),
          200,
        ),
      );
      final grammarProvider = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: mockClient),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PracticeScreen(
            grammarProvider: grammarProvider,
            onRefresh: () async {
              refreshCallCount++;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Trigger pull down gesture
      await tester.fling(find.byType(SingleChildScrollView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(refreshCallCount, 1);
    });

    testWidgets('Default pull-to-refresh invokes GrammarProvider.loadRoadmap and updates topics', (tester) async {
      int apiCallCount = 0;
      final mockClient = MockPracticeApiClient(
        onGet: (path) async {
          apiCallCount++;
          return http.Response(
            jsonEncode([
              {
                'id': 't$apiCallCount',
                'title': 'Topic $apiCallCount',
                'cefr_level': 'B2',
                'description': 'Description $apiCallCount',
                'is_completed': false,
                'progress_percent': 20,
              }
            ]),
            200,
          );
        },
      );

      final grammarProvider = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: mockClient),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PracticeScreen(
            grammarProvider: grammarProvider,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial call from post-frame callback in carousel
      expect(apiCallCount, 1);
      expect(find.text('Topic 1'), findsOneWidget);

      // Trigger pull to refresh via RefreshIndicator
      await refreshPractice(tester);
      await tester.pumpAndSettle();

      // Verified provider reloaded
      expect(apiCallCount, 2);
      expect(find.text('Topic 2'), findsOneWidget);
    });

    testWidgets('Pull-to-refresh displays SnackBar when refresh encounters network error with existing topics', (tester) async {
      bool shouldFail = false;
      final mockClient = MockPracticeApiClient(
        onGet: (path) async {
          if (shouldFail) {
            throw Exception('Connection timeout');
          }
          return http.Response(
            jsonEncode([
              {
                'id': 't1',
                'title': 'Inversion & Emphasis',
                'cefr_level': 'C1',
                'description': 'Advanced grammar',
                'is_completed': false,
                'progress_percent': 10,
              }
            ]),
            200,
          );
        },
      );

      final grammarProvider = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: mockClient),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PracticeScreen(
              grammarProvider: grammarProvider,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Inversion & Emphasis'), findsOneWidget);

      // Now set to fail and pull to refresh
      shouldFail = true;
      await refreshPractice(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('Failed to refresh practice topics'), findsOneWidget);
    });

    testWidgets('PracticeScreen didUpdateWidget swaps provider and updates properly', (tester) async {
      final clientA = MockPracticeApiClient(
        onGet: (_) async => http.Response(
          jsonEncode([
            {
              'id': 'a1',
              'title': 'Provider A Topic',
              'cefr_level': 'A2',
              'description': 'Provider A',
              'is_completed': false,
              'progress_percent': 0,
            }
          ]),
          200,
        ),
      );
      final providerA = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: clientA),
        ),
      );

      final clientB = MockPracticeApiClient(
        onGet: (_) async => http.Response(
          jsonEncode([
            {
              'id': 'b1',
              'title': 'Provider B Topic',
              'cefr_level': 'B2',
              'description': 'Provider B',
              'is_completed': false,
              'progress_percent': 50,
            }
          ]),
          200,
        ),
      );
      final providerB = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: clientB),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PracticeScreen(grammarProvider: providerA),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Provider A Topic'), findsOneWidget);

      // Rebuild with providerB
      await tester.pumpWidget(
        MaterialApp(
          home: PracticeScreen(grammarProvider: providerB),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Provider B Topic'), findsOneWidget);
    });

    testWidgets('GrammarRoadmapScreen supports pull-to-refresh via RefreshIndicator', (tester) async {
      int reloadCount = 0;
      final mockClient = MockPracticeApiClient(
        onGet: (path) async {
          reloadCount++;
          return http.Response(
            jsonEncode([
              {
                'id': 'r$reloadCount',
                'title': 'Roadmap Topic $reloadCount',
                'cefr_level': 'B1',
                'description': 'Roadmap',
                'is_completed': false,
                'progress_percent': 10,
              }
            ]),
            200,
          );
        },
      );
      final provider = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: mockClient),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: GrammarRoadmapScreen(provider: provider),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Roadmap Topic 1'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);

      // Trigger refresh indicator on GrammarRoadmapScreen
      final refreshIndicator = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      await refreshIndicator.onRefresh();
      await tester.pumpAndSettle();

      expect(reloadCount, 2);
      expect(find.text('Roadmap Topic 2'), findsOneWidget);
    });

    testWidgets('GrammarMistakesScreen supports pull-to-refresh via RefreshIndicator', (tester) async {
      int reloadCount = 0;
      final mockClient = MockPracticeApiClient(
        onGet: (path) async {
          reloadCount++;
          return http.Response(
            jsonEncode([
              {
                'id': 'm$reloadCount',
                'original_text': 'Mistake sentence $reloadCount',
                'corrected_text': 'Correct sentence $reloadCount',
                'rule_category': 'Grammar Rule $reloadCount',
                'occurrence_count': reloadCount,
                'last_failed_at': '2026-08-10T14:30:00Z',
              }
            ]),
            200,
          );
        },
      );
      final provider = GrammarProvider(
        repository: GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: mockClient),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: GrammarMistakesScreen(provider: provider),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Grammar Rule 1'), findsWidgets);
      expect(find.byType(RefreshIndicator), findsOneWidget);

      // Trigger refresh indicator on GrammarMistakesScreen
      final refreshIndicator = tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      await refreshIndicator.onRefresh();
      await tester.pumpAndSettle();

      expect(reloadCount, 2);
      expect(find.text('Grammar Rule 2'), findsWidgets);
    });
  });
}
