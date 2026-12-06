import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:easy_english/design_system/design_system.dart';
import 'package:easy_english/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_model.dart';
import 'package:easy_english/features/dashboard/presentation/widgets/learning_progress_scene.dart';
import 'package:easy_english/features/speaking/presentation/screens/speaking_screen.dart';
import 'package:easy_english/features/writing/presentation/screens/writing_screen.dart';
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
    testWidgets('reader switches presets and opens the custom editor', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: InteractiveTextPlaygroundScreen()),
      );

      expect(find.text('Experiment'), findsOneWidget);
      await tester.ensureVisible(find.text('Look Up Words'));
      await tester.tap(find.text('Look Up Words'));
      await tester.pumpAndSettle();
      expect(find.text('Curated Passages'), findsOneWidget);
      expect(find.text('exploration'), findsOneWidget);

      await tester.tap(find.text('Cognitive Neuroscience'));
      await tester.pump();
      expect(find.text('bilingual'), findsOneWidget);
      expect(find.text('exploration'), findsNothing);

      await tester.tap(find.text('Your Own Text'));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('back from Speaking practice returns to the hub', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: InteractiveTextPlaygroundScreen()),
      );

      final speakingCard = find.text('Speaking & Voice');
      await tester.ensureVisible(speakingCard);
      await tester.tap(speakingCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(SpeakingScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Experiment'), findsOneWidget);
      expect(find.byType(SpeakingScreen), findsNothing);
      expect(speakingCard, findsOneWidget);
    });

    testWidgets(
      'Home shows the glass pyramid and opens the Experiment hub',
      (tester) async {
        await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));

        expect(find.byType(LearningProgressModel), findsOneWidget);
        expect(find.bySemanticsLabel('Glass pyramid'), findsOneWidget);
        expect(find.byType(LearningProgressScene), findsNothing);

        await tester.tap(find.text('Experiment'));
        await tester.pumpAndSettle();
        expect(find.text('Experiment'), findsNWidgets(2));
        expect(find.byType(InteractiveTextPlaygroundScreen), findsOneWidget);
      },
    );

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

    testWidgets('the hub opens Writing practice with Task 1 selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: InteractiveTextPlaygroundScreen()),
      );

      final task1Card = find.text('Writing Task 1');
      await tester.ensureVisible(task1Card);
      await tester.tap(task1Card);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      final writing = tester.widget<WritingScreen>(find.byType(WritingScreen));
      expect(writing.initialTaskType, 'task1');
      expect(find.byType(LabCategoryDetailScreen), findsNothing);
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
