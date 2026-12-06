import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import 'package:easy_english/features/practice/presentation/widgets/vocabulary_lesson_article.dart';
import 'package:easy_english/features/word_bank/domain/entities/flashcard_item.dart';
import 'package:easy_english/features/word_bank/domain/repositories/word_bank_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _WordBank implements WordBankRepository {
  final saved = <FlashcardItem>[];
  bool failSave = true;

  @override
  Future<List<FlashcardItem>> getWordBankItems() async => const [
    FlashcardItem(
      id: 'wait-id',
      word: 'wait',
      phonetic: '',
      cefrLevel: 'A1',
      definition: '',
      example: '',
    ),
  ];

  @override
  Future<FlashcardItem> addWord(FlashcardItem item) async {
    if (failSave) throw StateError('Unavailable');
    saved.add(item);
    return item.copyWith(id: 'saved-id');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'a lesson word saves its authored meaning, pronunciation and example',
    (tester) async {
      final bank = _WordBank();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VocabularyLessonArticle(
              markdown: '''### turn off /tɜːn ˈɒf/
Stop a light or machine from working. *Turn off the lights.*

### wait /weɪt/
Stay until someone comes. *Wait for me here.*''',
              cefrLevel: 'A1',
              theme: DSRichMarkdownThemeData.light(),
              wordBank: bank,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final save = find.byTooltip('Save turn off to Word Bank');
      expect(find.byTooltip('Saved wait to Word Bank'), findsOneWidget);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        find.text('Could not save “turn off”. Try again.'),
        findsOneWidget,
      );
      expect(bank.saved, isEmpty);

      bank.failSave = false;
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Saved turn off to Word Bank'), findsOneWidget);
      final item = bank.saved.single;
      expect(item.word, 'turn off');
      expect(item.phonetic, '/tɜːn ˈɒf/');
      expect(item.cefrLevel, 'A1');
      expect(item.definition, 'Stop a light or machine from working.');
      expect(item.example, 'Turn off the lights.');
    },
  );
}
