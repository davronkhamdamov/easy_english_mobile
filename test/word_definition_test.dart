import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:easy_english/core/theme/app_theme.dart';
import 'package:easy_english/design_system/components/interactive_text/ds_word_dropdown.dart';
import 'package:easy_english/design_system/components/interactive_text/word_lookup_info.dart';
import 'package:easy_english/features/word_bank/data/datasources/word_definition_service.dart';
import 'package:easy_english/features/word_bank/domain/entities/flashcard_item.dart';
import 'package:easy_english/features/word_bank/domain/entities/word_definition_entry.dart';
import 'package:easy_english/features/word_bank/domain/repositories/word_bank_repository.dart';
import 'package:easy_english/features/word_bank/domain/services/spaced_repetition.dart';
import 'package:easy_english/features/word_bank/presentation/screens/word_definition_screen.dart';
import 'package:easy_english/features/word_bank/presentation/widgets/word_bank_item_card.dart';

class _MockHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.Request request) onSend;
  _MockHttpClient(this.onSend);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final req = request as http.Request;
    final res = await onSend(req);
    final bytes = res.bodyBytes.isNotEmpty ? res.bodyBytes : res.body.codeUnits;
    return http.StreamedResponse(
      Stream.value(bytes),
      res.statusCode,
      headers: {
        'content-type': 'application/json; charset=utf-8',
        ...res.headers,
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WordDefinitionService Unit Tests', () {
    test('Curated "work" entry contains UK/US phonetics and multiple meanings', () async {
      final service = WordDefinitionService();
      final entry = await service.getDefinition('work');

      expect(entry.word, 'work');
      expect(entry.partOfSpeech, 'noun');
      expect(entry.allPartsOfSpeech, containsAll(['noun', 'verb']));
      expect(entry.ukPhonetic, '/wɜːk/');
      expect(entry.usPhonetic, '/wɝːk/');
      expect(entry.ukAudioUrl, isNotNull);
      expect(entry.usAudioUrl, isNotNull);

      // Verify specific senses requested by user:
      // 1. work noun (ACTIVITY) [ U ]
      final activitySense = entry.senses.firstWhere(
        (s) => s.guideWord == 'ACTIVITY',
      );
      expect(activitySense.partOfSpeech, 'noun');
      expect(activitySense.cefrLevel, isEmpty);
      expect(activitySense.grammaticalCode, '[ U ]');
      expect(activitySense.definition, contains('physical or mental effort'));
      expect(activitySense.examples.any((e) => e.pattern == 'do work'), isTrue);
      expect(activitySense.examples.any((e) => e.pattern == 'hard work'), isTrue);

      // 2. work noun (PLACE) [ U ]
      final placeSense = entry.senses.firstWhere(
        (s) => s.guideWord == 'PLACE',
      );
      expect(placeSense.partOfSpeech, 'noun');
      expect(placeSense.cefrLevel, isEmpty);
      expect(placeSense.grammaticalCode, '[ U ]');
      expect(placeSense.definition, contains('place where a person goes'));
      expect(placeSense.examples.any((e) => e.pattern == 'to work'), isTrue);
      expect(placeSense.examples.any((e) => e.pattern == 'at work'), isTrue);

      // 3. work noun (CREATION) [ C ]
      final creationSense = entry.senses.firstWhere(
        (s) => s.guideWord == 'CREATION',
      );
      expect(creationSense.partOfSpeech, 'noun');
      expect(creationSense.cefrLevel, isEmpty);
      expect(creationSense.grammaticalCode, '[ C ]');
      expect(creationSense.definition, contains('something created as a result of effort'));
      expect(creationSense.examples.any((e) => e.pattern == 'work by'), isTrue);
      expect(creationSense.examples.any((e) => e.pattern == 'poetic works'), isTrue);

      // Verify collocations & idioms
      expect(entry.collocations, contains('hard work'));
      expect(entry.collocations, contains('at work'));
      expect(entry.idioms, contains('work like a charm'));
    });

    test('Parses API payload correctly into multi-sense entry with UK/US audio', () async {
      final mockClient = _MockHttpClient((req) async {
        const jsonStr = '''[
            {
              "word": "catalyst",
              "phonetics": [
                {"text": "/ˈkæt.əl.ɪst/", "audio": "https://api.example.com/catalyst-uk.mp3"},
                {"text": "/ˈkæt̬.əl.ɪst/", "audio": "https://api.example.com/catalyst-us.mp3"}
              ],
              "meanings": [
                {
                  "partOfSpeech": "noun",
                  "definitions": [
                    {
                      "definition": "A substance that speeds up a chemical reaction.",
                      "example": "Chlorine acts as a catalyst in ozone destruction."
                    },
                    {
                      "definition": "A person or thing that precipitates an event.",
                      "example": "The speech was the catalyst for massive economic reform."
                    }
                  ]
                }
              ]
            }
          ]''';
        return http.Response.bytes(utf8.encode(jsonStr), 200);
      });

      final service = WordDefinitionService(httpClient: mockClient);
      final entry = await service.getDefinition('catalyst');

      expect(entry.word, 'catalyst');
      expect(entry.partOfSpeech, 'noun');
      expect(entry.ukPhonetic, '/ˈkæt.əl.ɪst/');
      expect(entry.senses.length, 2);
      expect(entry.senses.map((sense) => sense.cefrLevel), everyElement(isEmpty));
      expect(entry.senses.first.definition, contains('chemical reaction'));
      expect(entry.senses.first.examples.first.sentence, contains('catalyst in ozone destruction'));
    });

    test('Preserves partial API entries and updates bookmark status on cache hits', () async {
      final dictionary = WordLookupDictionaryService();
      const word = 'alloy';
      addTearDown(() => dictionary.unregisterSavedWord(word));
      var requests = 0;
      final service = WordDefinitionService(
        httpClient: _MockHttpClient((request) async {
          requests++;
          expect(request.url.pathSegments.last, word);
          return http.Response('''[
            null,
            {
              "phonetics": [null, {"text": "/al-oy/", "audio": "//example.com/uk/alloy.mp3"}],
              "meanings": [null, {"definitions": [
                {"definition": "(heading) Materials."},
                {"definition": "(Metal) a material made from multiple elements",
                 "example": "It is an alloy of copper and zinc.",
                 "synonyms": ["ALLOY", "blend", "mixture", "compound", "combination", "extra"]},
                {"definition": " "}
              ]}]
            }
          ]''', 200);
        }),
      );

      final entry = await service.getDefinition(' Alloy ');
      expect(entry.word, 'Alloy');
      expect(entry.allPartsOfSpeech, ['noun']);
      expect(entry.ukAudioUrl, 'https://example.com/uk/alloy.mp3');
      expect(entry.usPhonetic, '/alloy/');
      expect(entry.usAudioUrl, endsWith('audio=alloy&type=2'));
      final sense = entry.senses.single;
      expect(sense.id, 'alloy_noun_1');
      expect(sense.guideWord, 'METAL');
      expect(sense.definition, 'a material made from multiple elements');
      expect(sense.cefrLevel, isEmpty);
      expect(sense.grammaticalCode, '[ U ]');
      expect(sense.synonyms, ['blend', 'mixture', 'compound', 'combination']);
      expect(entry.isSaved, isFalse);

      dictionary.registerSavedWord(word, id: 'saved-alloy');
      expect((await service.getDefinition(word)).isSaved, isTrue);
      expect(requests, 1);
    });

    test('Fallback entry generated gracefully for unknown word', () async {
      final mockClient = _MockHttpClient((req) async => http.Response('[]', 404));
      final service = WordDefinitionService(httpClient: mockClient);

      final entry = await service.getDefinition('unknownxyz');
      expect(entry.word, 'unknownxyz');
      expect(entry.senses.single.cefrLevel, isEmpty);
    });

    test('formatPartOfSpeechShort converts parts of speech to concise learner dictionary abbreviations', () {
      expect(formatPartOfSpeechShort('verb'), 'v');
      expect(formatPartOfSpeechShort('noun'), 'n');
      expect(formatPartOfSpeechShort('adjective'), 'adj');
      expect(formatPartOfSpeechShort('adverb'), 'adv');
      expect(formatPartOfSpeechShort('preposition'), 'prep');
      expect(formatPartOfSpeechShort('conjunction'), 'conj');
      expect(formatPartOfSpeechShort('pronoun'), 'pron');
      expect(formatPartOfSpeechShort('interjection'), 'interj');
      expect(formatPartOfSpeechShort('phrasal verb'), 'phr v');
    });
  });

  group('WordDefinitionScreen Widget Tests', () {
    testWidgets('Renders full definition page for "work" with Cambridge style layout', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const WordDefinitionScreen(word: 'work'),
        ),
      );
      await tester.pumpAndSettle();

      // Header components
      expect(find.text('work'), findsWidgets);
      expect(find.text('n • v'), findsOneWidget);
      expect(find.text('UK'), findsOneWidget);
      expect(find.text('/wɜːk/'), findsOneWidget);
      expect(find.text('US'), findsOneWidget);
      expect(find.text('/wɝːk/'), findsOneWidget);

      // Multiple meanings / sense titles with short POS
      expect(find.text('work n (ACTIVITY)'), findsOneWidget);
      expect(find.text('work n (PLACE)'), findsOneWidget);
      expect(find.text('work n (CREATION)'), findsOneWidget);

      // Grammar code badges
      expect(find.text('A1'), findsNothing);
      expect(find.text('B2'), findsNothing);
      expect(find.text('[ U ]'), findsWidgets);
      expect(find.text('[ C ]'), findsWidgets);

      // Examples with patterns
      expect(find.textContaining("I've got so much work to do."), findsOneWidget);
      expect(find.textContaining('Carrying heavy loads around all day is hard work.'), findsOneWidget);
      expect(find.textContaining('Do you have far to travel to work each day?'), findsOneWidget);
      expect(find.textContaining('The museum has many works by Picasso'), findsOneWidget);

      // Collocations card
      expect(find.text('IELTS Collocations & Phrases'), findsOneWidget);
      expect(find.text('hard work'), findsWidgets);

      // Actions in AppBar (practice and share buttons removed, bookmark kept)
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
      expect(find.byIcon(Icons.style_outlined), findsNothing);
      expect(find.byIcon(Icons.share_outlined), findsNothing);
      expect(find.text('Save to Bank'), findsNothing);
      expect(find.text('Practice (SM-2)'), findsNothing);

      // Copy button next to the main word
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.copy_rounded));
      await tester.pump();
      expect(find.text('Definition copied to clipboard!'), findsOneWidget);
    });

    testWidgets('Part of speech filter chips switch between noun and verb senses', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const WordDefinitionScreen(word: 'work'),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'v (2)' filter chip
      final verbChip = find.widgetWithText(ChoiceChip, 'v (2)');
      expect(verbChip, findsOneWidget);
      await tester.tap(verbChip);
      await tester.pumpAndSettle();

      // Noun senses should now be hidden
      expect(find.text('work n (ACTIVITY)'), findsNothing);
      // Verb senses should be visible
      expect(find.text('work v (EFFORT)'), findsOneWidget);
      expect(find.text('work v (OPERATE)'), findsOneWidget);
    });

    testWidgets('Tapping word in WordBankItemCard navigates to WordDefinitionScreen', (tester) async {
      const item = FlashcardItem(
        id: 'wb_1',
        word: 'work',
        phonetic: '/wɜːk/',
        cefrLevel: 'A1',
        definition: 'Activity involving effort.',
        example: 'Hard work pays off.',
        repetitionCount: 1,
        easinessFactor: 2.5,
        intervalDays: 1,
        masteryLevel: 1,
      );

      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordBankItemCard(
              item: item,
              onTapWord: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('work'), findsOneWidget);
      await tester.tap(find.text('work'));
      expect(tapped, isTrue);
    });

    testWidgets('DSWordDropdownCard word title is clickable and invokes navigation callback', (tester) async {
      const info = WordLookupInfo(
        word: 'work',
        cleanWord: 'work',
        phonetic: '/wɜːk/',
        partOfSpeech: 'noun',
        cefrLevel: 'A1',
        definition: 'Activity involving mental or physical effort.',
      );

      bool closed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSWordDropdownCard(
              info: info,
              onClose: () {
                closed = true;
              },
            ),
          ),
        ),
      );

      expect(find.text('work'), findsOneWidget);
      await tester.tap(find.text('work'));
      expect(closed, isTrue);
    });

    testWidgets('WordDefinitionScreen renders without bottom bar buttons and no overflow on narrow 320px screen', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const WordDefinitionScreen(word: 'work'),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Bottom buttons removed
      expect(find.text('Save to Bank'), findsNothing);
      expect(find.text('Practice (SM-2)'), findsNothing);
      // App bar actions: bookmark kept, practice removed, share removed
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
      expect(find.byIcon(Icons.style_outlined), findsNothing);
      expect(find.byIcon(Icons.share_outlined), findsNothing);
      // Copy button next to main word is rendered
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    });
  });

  group('WordDefinitionScreen Backend Persistence & Bookmark Tests', () {
    late _MockWordBankRepoForDefScreen mockRepo;

    setUp(() {
      WordDefinitionService(
        httpClient: _MockHttpClient((_) async => http.Response(
          '[{"meanings":[{"partOfSpeech":"verb","definitions":'
          '[{"definition":"To encourage growth."}]}]}]',
          200,
        )),
      );
      mockRepo = _MockWordBankRepoForDefScreen();
      WordLookupDictionaryService().resetForTesting();
      WordLookupDictionaryService().setRepository(mockRepo);
    });

    tearDown(() {
      WordLookupDictionaryService().resetForTesting();
    });

    testWidgets('Tapping bookmark when unsaved calls WordBankRepository.addWord and registers in WordLookupDictionaryService', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: WordDefinitionScreen(
            word: 'foster',
            repository: mockRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final level in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) {
        expect(find.text(level), findsNothing);
      }

      // Initially unsaved
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
      expect(find.byIcon(Icons.bookmark_added_rounded), findsNothing);

      // Tap bookmark
      await tester.tap(find.byIcon(Icons.bookmark_add_outlined));
      await tester.pumpAndSettle();

      expect(mockRepo.addWordCallCount, 1);
      expect(mockRepo.lastAddedItem?.word, 'foster');
      expect(mockRepo.lastAddedItem?.definition, contains('encourage'));
      expect(mockRepo.lastAddedItem?.cefrLevel, isEmpty);
      expect(WordLookupDictionaryService().isWordSaved('foster'), isTrue);

      // UI should now show added bookmark icon and SnackBar
      expect(find.byIcon(Icons.bookmark_added_rounded), findsOneWidget);
      expect(find.text('Saved "foster" to Word Bank!'), findsOneWidget);
    });

    testWidgets('Tapping bookmark when already saved calls WordBankRepository.removeWord and unregisters in WordLookupDictionaryService', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      // Pre-save word into repo and service
      const existingItem = FlashcardItem(
        id: 'wb_foster_999',
        word: 'foster',
        phonetic: '/ˈfɒstər/',
        cefrLevel: 'C1',
        definition: 'to encourage',
        example: 'foster growth',
      );
      mockRepo.items.add(existingItem);
      WordLookupDictionaryService().registerSavedWord('foster', id: 'wb_foster_999');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: WordDefinitionScreen(
            word: 'foster',
            repository: mockRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially saved
      expect(find.byIcon(Icons.bookmark_added_rounded), findsOneWidget);

      // Tap bookmark to remove
      await tester.tap(find.byIcon(Icons.bookmark_added_rounded));
      await tester.pumpAndSettle();

      expect(mockRepo.removeWordCallCount, 1);
      expect(mockRepo.lastRemovedId, 'wb_foster_999');
      expect(WordLookupDictionaryService().isWordSaved('foster'), isFalse);

      // UI should now show outline icon and removal SnackBar
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
      expect(find.text('Removed "foster" from Word Bank.'), findsOneWidget);
    });

    testWidgets('Bookmark toggle failure leaves isSaved unchanged and displays error SnackBar', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      mockRepo.shouldFailAdd = true;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: WordDefinitionScreen(
            word: 'foster',
            repository: mockRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);

      // Tap bookmark
      await tester.tap(find.byIcon(Icons.bookmark_add_outlined));
      await tester.pumpAndSettle();

      expect(mockRepo.addWordCallCount, 1);
      expect(WordLookupDictionaryService().isWordSaved('foster'), isFalse);

      // Icon remains outline (unsaved), error SnackBar shown
      expect(find.byIcon(Icons.bookmark_add_outlined), findsOneWidget);
      expect(find.text('Failed to update Word Bank for "foster".'), findsOneWidget);
    });
  });
}

class _MockWordBankRepoForDefScreen implements WordBankRepository {
  final List<FlashcardItem> items = [];
  bool shouldFailAdd = false;
  bool shouldFailRemove = false;
  int addWordCallCount = 0;
  int removeWordCallCount = 0;
  FlashcardItem? lastAddedItem;
  String? lastRemovedId;

  @override
  Future<FlashcardItem> addWord(FlashcardItem item) async {
    addWordCallCount++;
    lastAddedItem = item;
    if (shouldFailAdd) {
      throw Exception('Simulated network failure on add');
    }
    final saved = item.id.isEmpty ? item.copyWith(id: 'wb_${items.length + 1}') : item;
    items.add(saved);
    return saved;
  }

  @override
  Future<bool> removeWord(String id) async {
    removeWordCallCount++;
    lastRemovedId = id;
    if (shouldFailRemove) {
      throw Exception('Simulated network failure on remove');
    }
    items.removeWhere((item) => item.id == id);
    return true;
  }

  @override
  Future<List<FlashcardItem>> getWordBankItems() async => items;

  @override
  Future<List<FlashcardItem>> getDueFlashcards() async => items;

  @override
  Future<FlashcardItem> submitReview({required String id, required ReviewRating rating, int timeSpentSeconds = 0}) async => items.first;
}
