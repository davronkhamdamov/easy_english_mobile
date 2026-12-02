import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:easy_english/design_system/design_system.dart';
import 'package:easy_english/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:easy_english/features/word_bank/domain/entities/flashcard_item.dart';
import 'package:easy_english/features/word_bank/domain/repositories/word_bank_repository.dart';
import 'package:easy_english/features/word_bank/domain/services/spaced_repetition.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WordLookupDictionaryService Unit Tests', () {
    late WordLookupDictionaryService service;

    setUp(() {
      service = WordLookupDictionaryService();
    });

    test('Clean token strips punctuation and lowercases', () {
      expect(WordLookupDictionaryService.cleanToken('Dancing,'), equals('dancing'));
      expect(WordLookupDictionaryService.cleanToken('"Boundaries!"'), equals('boundaries'));
      expect(WordLookupDictionaryService.cleanToken('State-of-the-art'), equals('state-of-the-art'));
    });

    test('Open-Source API payload parsing integration', () async {
      final mockClient = http.Client();
      final apiService = WordLookupDictionaryService(httpClient: mockClient);
      final info = await apiService.lookupWord('serendipity');
      expect(info.word, equals('serendipity'));
      expect(info.definition, isNotEmpty);
      expect(info.audioUrl, isNotEmpty);
    });

    test('Handles non-dictionary terms gracefully with not-found state', () async {
      final mockClient = http.Client();
      final apiService = WordLookupDictionaryService(httpClient: mockClient);
      final info = await apiService.lookupWord('xyznonexistent123');
      expect(info.definition, contains('No dictionary definition found'));
    });

    test('Bookmark saving and toggling works', () {
      expect(service.isWordSaved('meticulous'), isFalse);
      service.toggleSaved('meticulous');
      expect(service.isWordSaved('meticulous'), isTrue);
      service.toggleSaved('meticulous');
      expect(service.isWordSaved('meticulous'), isFalse);
    });
  });

  group('DSInteractiveText Widget Tests', () {
    testWidgets('Renders all word tokens interactively', (WidgetTester tester) async {
      String? clickedWord;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSInteractiveText(
              'Space exploration pushes boundaries.',
              onWordTap: (word) => clickedWord = word,
            ),
          ),
        ),
      );

      expect(find.text('Space'), findsOneWidget);
      expect(find.text('exploration'), findsOneWidget);
      expect(find.text('pushes'), findsOneWidget);
      expect(find.text('boundaries'), findsOneWidget);

      await tester.tap(find.text('exploration'));
      await tester.pumpAndSettle();

      expect(clickedWord, equals('exploration'));
      expect(find.byType(DSWordDropdownCard), findsOneWidget);

      // Dismiss popup
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    });

    testWidgets('Tapping close button dismisses dropdown popover', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSInteractiveText('Meticulous research creates impact.'),
          ),
        ),
      );

      await tester.tap(find.text('Meticulous'));
      await tester.pumpAndSettle();

      expect(find.byType(DSWordDropdownCard), findsOneWidget);

      // Tap close icon
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(DSWordDropdownCard), findsNothing);
    });

    testWidgets('Highlights searched word via highlightQuery and mark tags while retaining clickability', (WidgetTester tester) async {
      String? tappedWord;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSInteractiveText(
              'Dancing lights up the <mark>brain</mark> and transforms cognition.',
              highlightQuery: 'brain',
              onWordTap: (w) => tappedWord = w,
            ),
          ),
        ),
      );

      // <mark> tags should be stripped from rendered text
      expect(find.text('<mark>'), findsNothing);
      expect(find.text('brain'), findsOneWidget);

      // Tap the highlighted word
      await tester.tap(find.text('brain'));
      await tester.pumpAndSettle();

      expect(tappedWord, equals('brain'));
      expect(find.byType(DSWordDropdownCard), findsOneWidget);

      // Dismiss popup
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    });

    testWidgets('DSWordDropdownCard renders simple loading spinner and message when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSWordDropdownCard(
              isLoading: true,
              loadingWord: 'serendipity',
              onClose: () {},
            ),
          ),
        ),
      );

      expect(find.text('serendipity'), findsOneWidget);
      expect(find.text('Searching vocabulary & definitions...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  group('InteractiveTextPlaygroundScreen & Navigation Tests', () {
    testWidgets('Playground screen switches presets and renders live sandbox', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InteractiveTextPlaygroundScreen(),
          ),
        ),
      );

      expect(find.text('Interactive Text Lab'), findsOneWidget);

      // Open Look Up Words dedicated experiment page
      await tester.tap(find.text('Look Up Words'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Curated Passages'), findsOneWidget);
      expect(find.text('Custom Sandbox'), findsOneWidget);

      // Switch to Custom Sandbox
      await tester.tap(find.text('Custom Sandbox'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('Navigating back from dedicated experiment page returns to Hub', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InteractiveTextPlaygroundScreen(),
          ),
        ),
      );

      // Verify category items are listed on hub
      expect(find.text('Speaking & Voice'), findsOneWidget);
      expect(find.text('Grammar Diagnostics'), findsOneWidget);

      // Scroll and tap Speaking & Voice
      final speakingCard = find.text('Speaking & Voice');
      await tester.ensureVisible(speakingCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(speakingCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // On dedicated page
      expect(find.text('5. Speaking & Pronunciation (Voice & Phonetics)'), findsOneWidget);

      // Tap back button
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Back on hub
      expect(find.text('Interactive Text Lab'), findsOneWidget);
      expect(find.text('5. Speaking & Pronunciation (Voice & Phonetics)'), findsNothing);
      expect(find.text('Speaking & Voice'), findsOneWidget);
    });

    testWidgets('DashboardScreen includes Text Lab navigation tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DashboardScreen(initialIndex: 3),
        ),
      );

      expect(find.text('Text Lab'), findsWidgets);
      expect(find.byType(InteractiveTextPlaygroundScreen), findsOneWidget);
    });

    testWidgets('YouListen Subtitle segment renders interactive word tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSInteractiveText(
              'Dancing lights up the whole brain and transforms cognition.',
              highlightStyle: DSWordHighlightStyle.dottedUnderline,
            ),
          ),
        ),
      );

      expect(find.text('Dancing'), findsOneWidget);
      expect(find.text('brain'), findsOneWidget);
      expect(find.text('transforms'), findsOneWidget);

      await tester.tap(find.text('brain'));
      await tester.pumpAndSettle();

      expect(find.byType(DSWordDropdownCard), findsOneWidget);
      expect(find.text('brain'), findsWidgets);

      // Dismiss popup
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    });

    testWidgets('InteractiveTextPlaygroundScreen displays Writing Task 1 with rubric and chart visualizer', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: InteractiveTextPlaygroundScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Check category filter chips include Writing Task 1
      final task1Chip = find.text('Writing Task 1');
      expect(task1Chip, findsOneWidget);

      // Scroll and tap on Writing Task 1 category chip
      await tester.ensureVisible(task1Chip);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(task1Chip);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify Writing Task 1 header and rubric elements
      expect(find.text('3. IELTS Writing Task 1 (Graph & Data Report)'), findsOneWidget);
      expect(find.text('IELTS Task 1 Academic Diagnostic Rubric'), findsOneWidget);
      expect(find.text('TASK 1: 150+ WORDS'), findsOneWidget);
      expect(find.text('Bar Chart (Renewables)'), findsOneWidget);
      expect(find.text('Process Flow (Desalination)'), findsOneWidget);
      expect(find.text('Data Overview: 2010 vs 2025 (%)'), findsOneWidget);
      expect(find.text('Norway'), findsOneWidget);

      // Switch to Process Flow
      final processChip = find.text('Process Flow (Desalination)');
      await tester.ensureVisible(processChip);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(processChip);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Industrial Process Flow Sequence'), findsOneWidget);
      expect(find.text('Reverse Osmosis'), findsOneWidget);

      // Expand Band 9 Sample
      final sampleButton = find.text('Band 9 Sample');
      expect(sampleButton, findsOneWidget);
      await tester.ensureVisible(sampleButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(sampleButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Band 9.0 Official Model Report Answer'), findsOneWidget);
      expect(find.text('Hide Sample'), findsOneWidget);

      // Verify Launch Task 1 AI Practice button exists
      expect(find.text('Launch Task 1 AI Practice (150 words) →'), findsOneWidget);
    });
  });

  group('WordLookupDictionaryService Backend Persistence Tests', () {
    late WordLookupDictionaryService service;
    late _MockWordBankRepo mockRepo;

    setUp(() {
      mockRepo = _MockWordBankRepo();
      service = WordLookupDictionaryService(repository: mockRepo);
      service.resetForTesting();
      service.setRepository(mockRepo);
    });

    tearDown(() {
      service.resetForTesting();
    });

    test('saveWordFromLookup converts info to FlashcardItem and calls WordBankRepository.addWord', () async {
      const info = WordLookupInfo(
        word: 'Ponder',
        cleanWord: 'ponder',
        phonetic: '/ˈpɒn.dər/',
        cefrLevel: 'C1',
        definition: 'To think about something carefully.',
        example: 'She sat pondering the question.',
        synonyms: ['contemplate', 'reflect'],
      );

      final result = await service.saveWordFromLookup(info);
      expect(result, isTrue);
      expect(mockRepo.addWordCallCount, 1);
      expect(mockRepo.lastAddedItem?.word, 'Ponder');
      expect(mockRepo.lastAddedItem?.phonetic, '/ˈpɒn.dər/');
      expect(mockRepo.lastAddedItem?.cefrLevel, 'C1');
      expect(mockRepo.lastAddedItem?.definition, 'To think about something carefully.');
      expect(mockRepo.lastAddedItem?.example, 'She sat pondering the question.');
      expect(mockRepo.lastAddedItem?.synonyms, contains('contemplate'));
      expect(service.isWordSaved('ponder'), isTrue);
      expect(service.getSavedWordId('ponder'), mockRepo.lastAddedItem?.id);
    });

    test('removeWord retrieves id and calls WordBankRepository.removeWord', () async {
      const info = WordLookupInfo(
        word: 'Cherish',
        cleanWord: 'cherish',
        definition: 'To protect and care for someone lovingly.',
      );

      await service.saveWordFromLookup(info);
      expect(service.isWordSaved('cherish'), isTrue);
      final savedId = service.getSavedWordId('cherish');
      expect(savedId, isNotNull);

      final removeResult = await service.removeWord('cherish');
      expect(removeResult, isTrue);
      expect(mockRepo.removeWordCallCount, 1);
      expect(mockRepo.lastRemovedId, savedId);
      expect(service.isWordSaved('cherish'), isFalse);
      expect(service.getSavedWordId('cherish'), isNull);
    });

    test('toggleSavedWithBackend alternately saves and removes word', () async {
      const info = WordLookupInfo(
        word: 'Lucid',
        cleanWord: 'lucid',
        definition: 'Expressed clearly; easy to understand.',
      );

      // 1. Toggle ON -> Saves
      final saveResult = await service.toggleSavedWithBackend(info);
      expect(saveResult, isTrue);
      expect(service.isWordSaved('lucid'), isTrue);
      expect(mockRepo.addWordCallCount, 1);

      // 2. Toggle OFF -> Removes
      final removeResult = await service.toggleSavedWithBackend(info);
      expect(removeResult, isTrue);
      expect(service.isWordSaved('lucid'), isFalse);
      expect(mockRepo.removeWordCallCount, 1);
    });

    test('syncFromBackend populates _savedWords and _wordToIdMap', () async {
      mockRepo.items.add(const FlashcardItem(
        id: 'wb_existing_1',
        word: 'Pivotal',
        phonetic: '/ˈpɪv.ə.təl/',
        cefrLevel: 'C1',
        definition: 'Of crucial importance.',
        example: 'A pivotal role in the decision.',
      ));

      expect(service.isWordSaved('pivotal'), isFalse);
      await service.syncFromBackend();
      expect(service.isWordSaved('pivotal'), isTrue);
      expect(service.getSavedWordId('pivotal'), 'wb_existing_1');
    });

    test('Backend failures return false and do not mutate saved words set', () async {
      mockRepo.shouldFailAdd = true;
      const info = WordLookupInfo(
        word: 'Fragile',
        cleanWord: 'fragile',
        definition: 'Easily broken.',
      );

      final saveResult = await service.saveWordFromLookup(info);
      expect(saveResult, isFalse);
      expect(service.isWordSaved('fragile'), isFalse);

      mockRepo.shouldFailAdd = false;
      await service.saveWordFromLookup(info);
      expect(service.isWordSaved('fragile'), isTrue);

      mockRepo.shouldFailRemove = true;
      final removeResult = await service.removeWord('fragile');
      expect(removeResult, isFalse);
      expect(service.isWordSaved('fragile'), isTrue);
    });
  });

  group('DSWordDropdownCard Backend Persistence Widget Tests', () {
    late WordLookupDictionaryService service;
    late _MockWordBankRepo mockRepo;

    setUp(() {
      mockRepo = _MockWordBankRepo();
      service = WordLookupDictionaryService(repository: mockRepo);
      service.resetForTesting();
      service.setRepository(mockRepo);
    });

    tearDown(() {
      service.resetForTesting();
    });

    testWidgets('Tapping Save Word triggers backend persistence and displays SnackBar', (WidgetTester tester) async {
      const info = WordLookupInfo(
        word: 'Eloquent',
        cleanWord: 'eloquent',
        phonetic: '/ˈel.ə.kwənt/',
        definition: 'Fluent or persuasive in speaking or writing.',
      );

      bool? toggledState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSWordDropdownCard(
              info: info,
              onClose: () {},
              onSaveToggle: (val) => toggledState = val,
            ),
          ),
        ),
      );

      expect(find.text('Save Word'), findsOneWidget);

      await tester.tap(find.text('Save Word'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(mockRepo.addWordCallCount, 1);
      expect(service.isWordSaved('eloquent'), isTrue);
      expect(toggledState, isTrue);
      expect(find.text('Saved in Bank'), findsOneWidget);
      expect(find.text('Saved "Eloquent" to Word Bank!'), findsOneWidget);
    });

    testWidgets('Backend failure reverts optimistic UI and displays error SnackBar', (WidgetTester tester) async {
      mockRepo.shouldFailAdd = true;

      const info = WordLookupInfo(
        word: 'Resilient',
        cleanWord: 'resilient',
        phonetic: '/rɪˈzɪl.i.ənt/',
        definition: 'Able to withstand or recover quickly from difficult conditions.',
      );

      bool? toggledState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSWordDropdownCard(
              info: info,
              onClose: () {},
              onSaveToggle: (val) => toggledState = val,
            ),
          ),
        ),
      );

      expect(find.text('Save Word'), findsOneWidget);

      await tester.tap(find.text('Save Word'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(mockRepo.addWordCallCount, 1);
      expect(service.isWordSaved('resilient'), isFalse);
      expect(toggledState, isNull);
      // Reverted back to unsaved
      expect(find.text('Save Word'), findsOneWidget);
      expect(find.text('Failed to sync with Word Bank.'), findsOneWidget);
    });
  });
}

class _MockWordBankRepo implements WordBankRepository {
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
