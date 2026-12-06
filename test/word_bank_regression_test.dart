import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/word_bank/data/datasources/word_bank_local_datasource.dart';
import 'package:easy_english/features/word_bank/data/datasources/word_bank_remote_datasource.dart';
import 'package:easy_english/features/word_bank/data/models/flashcard_item_model.dart';
import 'package:easy_english/features/word_bank/data/repositories/word_bank_repository_impl.dart';
import 'package:easy_english/features/word_bank/domain/services/spaced_repetition.dart';
import 'package:easy_english/features/word_bank/presentation/screens/flashcard_review_screen.dart';
import 'package:easy_english/features/word_bank/presentation/widgets/flashcard_completion_summary.dart';
import 'package:easy_english/features/word_bank/presentation/widgets/flashcard_rating_buttons.dart';

const card = FlashcardItemModel(
  id: 'word-1',
  word: 'Persist',
  phonetic: '',
  cefrLevel: 'B2',
  definition: 'Continue',
  example: 'Persist with practice.',
);

class MemoryCache extends WordBankLocalDataSource {
  MemoryCache() : super(accountId: 'test-user');
  List<FlashcardItemModel> items = [];
  bool initialized = false;
  @override
  Future<List<FlashcardItemModel>> getItems() async => items;
  @override
  Future<bool> isFresh({Duration maxAge = const Duration(hours: 24)}) async =>
      initialized;
  @override
  Future<void> replaceItems(List<FlashcardItemModel> value) async {
    items = value;
    initialized = true;
  }

  @override
  Future<void> upsertItem(FlashcardItemModel item) async {
    items = [...items.where((i) => i.id != item.id), item];
  }
}

class WordApi extends ApiClient {
  String? userId;
  Future<http.Response> Function(String)? onGet;
  Future<http.Response> Function(Map<String, dynamic>)? onPost;
  final keys = <String?>[];
  @override
  Future<String?> getUserId() async => userId;
  @override
  Future<http.Response> get(String path) async =>
      onGet != null ? await onGet!(path) : http.Response('[]', 200);
  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    return onPost != null
        ? await onPost!(body)
        : http.Response(jsonEncode(card.toJson()), 200);
  }
}

void main() {
  test(
    'switching accounts never falls back to the previous account cache',
    () async {
      final caches = <String, MemoryCache>{};
      final api = WordApi()..userId = 'first';
      api.onGet = (_) async => http.Response(jsonEncode([card.toJson()]), 200);
      final source = WordBankRemoteDataSourceImpl(
        apiClient: api,
        cacheFactory: (id) => caches.putIfAbsent(id, MemoryCache.new),
      );
      expect((await source.fetchWordBankItems()).single.word, 'Persist');
      api.userId = 'second';
      api.onGet = (_) async => throw Exception('offline');
      await expectLater(source.fetchWordBankItems(), throwsException);
      api.userId = 'first';
      expect((await source.fetchWordBankItems()).single.word, 'Persist');
      expect(caches.length, 2);
    },
  );

  test('refresh loads every page and replaces fresh cache', () async {
    final cache = MemoryCache()..initialized = true;
    final api = WordApi();
    final paths = <String>[];
    api.onGet = (path) async {
      paths.add(path);
      return http.Response(
        jsonEncode({
          'results': [
            card.toJson()
              ..['id'] = path.contains('page=2') ? 'word-2' : 'word-1',
          ],
          'next': path.contains('page=2')
              ? null
              : 'http://internal:8000/api/v1/wordbank/?page=2',
        }),
        200,
      );
    };
    final source = WordBankRemoteDataSourceImpl(
      apiClient: api,
      localDataSource: cache,
    );
    expect((await source.fetchWordBankItems()).length, 2);
    expect(paths, ['/api/v1/wordbank/', '/api/v1/wordbank/?page=2']);
    expect(cache.items.length, 2);
    api.onGet = (_) async => http.Response('[]', 200);
    expect(await source.fetchWordBankItems(), isEmpty);
    expect(cache.items, isEmpty);
  });

  test('empty due queue stays empty even with saved words', () async {
    final cache = MemoryCache()
      ..items = [card]
      ..initialized = true;
    final source = WordBankRemoteDataSourceImpl(
      apiClient: WordApi(),
      localDataSource: cache,
    );
    expect(await source.fetchDueFlashcards(), isEmpty);
  });

  test(
    'offline fallback uses saved review dates, never arbitrary cards',
    () async {
      final api = WordApi()..onGet = (_) async => throw Exception('offline');
      final cache = MemoryCache()..initialized = true;
      cache.items = [
        FlashcardItemModel.fromJson(
          card.toJson()
            ..['next_review_at'] = DateTime.now()
                .subtract(const Duration(days: 1))
                .toIso8601String(),
        ),
        FlashcardItemModel.fromJson(
          card.toJson()
            ..['id'] = 'later'
            ..['next_review_at'] = DateTime.now()
                .add(const Duration(days: 7))
                .toIso8601String(),
        ),
      ];
      final source = WordBankRemoteDataSourceImpl(
        apiClient: api,
        localDataSource: cache,
      );
      expect((await source.fetchDueFlashcards()).map((item) => item.id), [
        'word-1',
      ]);
    },
  );

  test('failed reviews retry with the same valid idempotency key', () async {
    final api = WordApi()..onPost = (_) async => http.Response('{}', 503);
    final source = WordBankRemoteDataSourceImpl(
      apiClient: api,
      localDataSource: MemoryCache(),
    );
    const body = {'rating': 'Good', 'time_spent_seconds': 9};
    await expectLater(
      source.submitReviewRating(card.id, body),
      throwsException,
    );
    api.onPost = (_) async => http.Response(jsonEncode(card.toJson()), 200);
    await source.submitReviewRating(card.id, body);
    expect(api.keys[0], api.keys[1]);
    expect(api.keys.first, matches(RegExp(r'^[0-9a-f]{32}$')));
  });

  test(
    'preview intervals match server scheduling for new and established cards',
    () {
      final newIntervals = ReviewRating.values.map(
        (rating) => SM2Algorithm.calculate(
          currentEF: 2.5,
          currentRepetition: 0,
          currentInterval: 0,
          rating: rating,
        ).intervalDays,
      );
      expect(newIntervals, [1, 1, 1, 4]);
      final laterIntervals = ReviewRating.values.map(
        (rating) => SM2Algorithm.calculate(
          currentEF: 2.5,
          currentRepetition: 3,
          currentInterval: 10,
          rating: rating,
        ).intervalDays,
      );
      expect(laterIntervals, [1, 12, 25, 34]);
    },
  );

  testWidgets('flipping a flashcard shows its saved sentence history', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const secondCard = FlashcardItemModel(
      id: 'word-2',
      word: 'Develop',
      phonetic: '',
      cefrLevel: 'B2',
      definition: 'Grow',
      example: 'Develop good habits.',
    );
    final requestedPaths = <String>[];
    final api = WordApi()
      ..onGet = (path) async {
        requestedPaths.add(path);
        expect(path, '/api/v1/wordbank/due/');
        return http.Response(
          jsonEncode([
            {
              ...card.toJson(),
              'sentence_history': {
                'count': 1,
                'results': [
                  {
                    'session_id': 'session-1',
                    'imported_at': '2026-12-06T12:00:00Z',
                    'words': ['Persist'],
                    'items': [
                      {
                        'label': 'Persist',
                        'usages': [
                          {
                            'original_text': 'I persisted to practice.',
                            'is_correct': false,
                            'corrected_text': 'I persisted in practicing.',
                            'explanation': 'Use persist in with a gerund.',
                          },
                          {
                            'original_text': 'We persisted despite the delay.',
                            'is_correct': true,
                          },
                        ],
                      },
                    ],
                  },
                ],
              },
            },
            secondCard.toJson(),
          ]),
          200,
        );
      };
    await tester.pumpWidget(
      MaterialApp(
        home: FlashcardReviewScreen(
          repository: WordBankRepositoryImpl(
            remoteDataSource: WordBankRemoteDataSourceImpl(
              apiClient: api,
              localDataSource: MemoryCache(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(requestedPaths, ['/api/v1/wordbank/due/']);
    expect(find.text('Saved sentences'), findsNothing);

    await tester.tap(find.text('Persist'));
    await tester.pumpAndSettle();
    final history = find.text('Saved sentences');
    final definition = find.text('Continue');
    expect(
      tester.getTopLeft(history).dy,
      greaterThan(tester.getBottomLeft(definition).dy),
    );
    expect(find.text('I persisted to practice.'), findsOneWidget);
    expect(find.text('Needs correction'), findsOneWidget);
    expect(find.text('Correction'), findsOneWidget);
    expect(find.text('I persisted in practicing.'), findsOneWidget);
    expect(find.text('Use persist in with a gerund.'), findsOneWidget);
    expect(find.text('Correct usage'), findsOneWidget);
    expect(find.text('We persisted despite the delay.'), findsOneWidget);

    await tester.tap(find.text('Good'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Develop'));
    await tester.pumpAndSettle();
    expect(find.text('No saved sentences yet.'), findsOneWidget);
    expect(find.text('We persisted despite the delay.'), findsNothing);
    expect(requestedPaths, ['/api/v1/wordbank/due/']);
  });

  testWidgets('a failed save keeps the card and retries before completing', (
    tester,
  ) async {
    final api = WordApi()..onPost = (_) async => http.Response('{}', 503);
    final repository = WordBankRepositoryImpl(
      remoteDataSource: WordBankRemoteDataSourceImpl(
        apiClient: api,
        localDataSource: MemoryCache(),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: FlashcardReviewScreen(
          initialItems: const [card],
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(FlashcardRatingButtons),
        matching: find.text('Good'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FlashcardCompletionSummary), findsNothing);
    expect(find.text('Retry saving review'), findsOneWidget);
    api.onPost = (_) async => http.Response(jsonEncode(card.toJson()), 200);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry saving review'));
    await tester.pumpAndSettle();
    expect(find.byType(FlashcardCompletionSummary), findsOneWidget);
    expect(api.keys[0], api.keys[1]);
  });
}
