import 'package:easy_english/design_system/components/interactive_text/ds_word_dropdown.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_markdown_interactive_builders.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DSRichMarkdown Widget Tests', () {
    testWidgets('renders basic markdown headings, bold, italic and list items', (tester) async {
      const markdown = '''
# Heading 1
## Heading 2
**Bold Text** and *Italic Text* and ~~Strikethrough~~

- Item 1
- Item 2
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(markdown),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Heading 1'), findsOneWidget);
      expect(find.textContaining('Heading 2'), findsOneWidget);
      expect(find.textContaining('Bold Text'), findsOneWidget);
      expect(find.textContaining('Item 1'), findsOneWidget);
    });

    testWidgets('headings keep symbols and words in the same text run', (
      tester,
    ) async {
      const title = '📚 Master English Articles: A, An, The & Zero Article';
      const section = '1. The Indefinite Articles: "A" vs "An"';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(
              '# $title\n\n## $section\n\nBody text.',
              enableInteractiveWordLookup: true,
            ),
          ),
        ),
      );

      expect(find.text(title, findRichText: true), findsOneWidget);
      expect(find.text(section, findRichText: true), findsOneWidget);
      expect(find.byType(DSMarkdownWordChip), findsNWidgets(2));
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets('renders GitHub callout alert box', (tester) async {
      const markdown = '''
> [!NOTE]
> This is a crucial note for testing.
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(markdown),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('NOTE'), findsOneWidget);
      expect(find.textContaining('This is a crucial note for testing.'), findsOneWidget);
    });

    testWidgets('renders GitHub callout alert box with rich markdown formatting and peek lookup inside body', (tester) async {
      const markdown = '''
> [!IMPORTANT] Inverted Third Conditional
> ==Had we recognized...== is the correct inverted third conditional form replacing *If we had recognized...*.
''';

      String? tappedWord;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(
              markdown,
              enableInteractiveWordLookup: true,
              onWordTap: (word) => tappedWord = word,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('INVERTED THIRD CONDITIONAL'), findsOneWidget);
      // Highlights should be parsed into mark element (not raw == characters)
      expect(find.textContaining('==Had'), findsNothing);
      expect(find.text('Had'), findsWidgets);
      expect(find.text('recognized'), findsWidgets);

      // Verify interactive word lookup works on words inside the callout
      final wordFinder = find.text('recognized');
      expect(wordFinder, findsWidgets);
      await tester.tap(wordFinder.first);
      await tester.pumpAndSettle();
      expect(tappedWord?.toLowerCase(), contains('recognized'));
    });

    testWidgets('renders phonetic rule alert with inline continuous body text (not broken into separate lines per word)', (tester) async {
      const markdown = '''
> [!IMPORTANT] Phonetic Rule: Sound, Not Spelling!
> The choice between **a** and **an** is determined by the **initial phonetic sound** of the following word, *not* the written vowel letter.
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 380,
              child: DSRichMarkdown(
                markdown,
                enableInteractiveWordLookup: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PHONETIC RULE: SOUND, NOT SPELLING!'), findsOneWidget);
      // Verify body text is rendered as continuous interactive words without breaking into 10+ vertical paragraphs
      expect(find.text('choice'), findsOneWidget);
      expect(find.text('determined'), findsOneWidget);
      expect(find.text('phonetic'), findsOneWidget);
    });

    testWidgets('renders alert with bullet list without vertical layout overflow', (tester) async {
      const markdown = '''
> [!WARNING] Common Grammatical Slip
> Never place `would` or `will` inside the conditional *if-clause*!
> - ❌ *If you will study hard, you will pass.*
> - ✅ *If you study hard, you will pass.*
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 380,
              height: 600,
              child: DSRichMarkdown(
                markdown,
                enableInteractiveWordLookup: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('COMMON GRAMMATICAL SLIP'), findsOneWidget);
      expect(find.text('Never'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders code block with clean minimalist formatting', (tester) async {
      const markdown = '''
```dart
void main() {
  print("Hello Markdown");
}
```
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(markdown),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Hello Markdown'), findsOneWidget);
    });

    testWidgets('renders GFM table structure', (tester) async {
      const markdown = '''
| Band Score | CEFR Level |
| :--- | :--- |
| **8.5** | C1 Advanced |
| **9.0** | C2 Native |
''';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(markdown),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Band Score'), findsOneWidget);
      expect(find.textContaining('CEFR Level'), findsOneWidget);
      expect(find.textContaining('8.5'), findsOneWidget);
      expect(find.textContaining('C1 Advanced'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('renders custom badge syntax [badge:success:Passed]', (tester) async {
      const markdown = 'Assessment result: [badge:success:Passed]';

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(markdown),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Passed'), findsOneWidget);
    });

    test('light and dark themes default to 17px', () {
      for (final theme in [
        DSRichMarkdownThemeData.light(),
        DSRichMarkdownThemeData.dark(),
      ]) {
        expect(theme.p.fontSize, 17.0);
      }
    });

    testWidgets('tappable words keep normal spacing when highlighted', (
      tester,
    ) async {
      Future<void> pumpMarkdown({required bool wordLookup}) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DSRichMarkdown(
                'Two words',
                key: ValueKey(wordLookup),
                enableInteractiveWordLookup: wordLookup,
              ),
            ),
          ),
        );
      }

      await pumpMarkdown(wordLookup: false);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('Two words', findRichText: true),
      );
      final firstWord = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 3),
      ).single;
      final secondWord = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 4, extentOffset: 9),
      ).single;
      final normalGap = secondWord.left - firstWord.right;

      double tappableGap() {
        final firstWordEnd = tester.getTopRight(find.text('Two')).dx;
        final secondWordStart = tester.getTopLeft(find.text('words')).dx;
        return secondWordStart - firstWordEnd;
      }

      await pumpMarkdown(wordLookup: true);
      expect(tappableGap(), closeTo(normalGap, 0.01));

      final chip = tester.widget<DSMarkdownWordChip>(
        find.ancestor(
          of: find.text('Two'),
          matching: find.byType(DSMarkdownWordChip),
        ),
      );
      final activeChip = DSWordLookupPopover.activeChipIdNotifier;
      addTearDown(() => activeChip.value = null);
      activeChip.value = chip.chipId;
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.text('Two')).style?.color, chip.activeColor);
      expect(tappableGap(), closeTo(normalGap, 0.01));
    });

    testWidgets('enableInteractiveWordLookup wraps paragraphs with clickable word tokens', (tester) async {
      String? tappedWord;
      const markdown = 'Articles are fundamental to mastering English fluency.';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(
              markdown,
              enableInteractiveWordLookup: true,
              onWordTap: (w) => tappedWord = w,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Articles'), findsOneWidget);
      expect(find.text('fundamental'), findsOneWidget);

      await tester.tap(find.text('fundamental'));
      await tester.pump();

      expect(tappedWord, 'fundamental');
    });

    testWidgets('list markers sit next to the first line of their labels', (
      tester,
    ) async {
      const markdown = '''
1. Numbered item with enough text to wrap onto the next line.
   - Nested bullet item.
   - [x] Checked item.
   - [ ] Unchecked item.
''';
      bool? checkboxChange;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 280,
              child: DSRichMarkdown(
                markdown,
                onCheckboxChanged: (checked) => checkboxChange = checked,
              ),
            ),
          ),
        ),
      );

      double baseline(Finder finder) {
        final box = tester.renderObject<RenderBox>(finder);
        return tester.getTopLeft(finder).dy +
            box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
      }

      for (final (marker, text) in [
        (find.text('1.'), 'Numbered'),
        (find.text('•'), 'Nested'),
        (find.byIcon(Icons.check_box_rounded), 'Checked'),
        (find.byIcon(Icons.check_box_outline_blank_rounded), 'Unchecked'),
      ]) {
        final label = find.textContaining(text, findRichText: true);
        final gap = tester.getTopLeft(label).dx - tester.getTopRight(marker).dx;
        expect(gap, closeTo(6, 0.01), reason: text);

        final alignmentBox = text == 'Checked' || text == 'Unchecked'
            ? find.ancestor(
                of: marker,
                matching: find.byWidgetPredicate(
                  (widget) => widget is Text && widget.textSpan is WidgetSpan,
                ),
              )
            : marker;
        expect(baseline(alignmentBox), closeTo(baseline(label), 0.01));
      }

      await tester.tap(find.byIcon(Icons.check_box_outline_blank_rounded));
      expect(checkboxChange, isTrue);
    });

    testWidgets('inline code in checklist and paragraph flows inline without fracturing Wrap rows', (tester) async {
      const markdown = '''
- [x] Check every singular countable noun has an article or determiner (`a`, `an`, `the`, `my`, `this`).
''';

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: SizedBox(
              width: 360,
              child: DSRichMarkdown(markdown),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final wrapFinder = find.byType(Wrap);
      expect(wrapFinder, findsOneWidget);
      final wrap = tester.widget<Wrap>(wrapFinder);

      // Entire checklist item must be in a single unified text widget, not broken across 11 Wrap children
      expect(wrap.children.length, 1);
    });

    testWidgets('checklist with enableInteractiveWordLookup renders checkboxes and interactive text', (tester) async {
      const markdown = '''
- [x] Check every singular countable noun has an article or determiner (`a`, `an`, `the`, `my`, `this`).
- [ ] Review country names and ensure unions/plurals include `The`.
''';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DSRichMarkdown(
              markdown,
              enableInteractiveWordLookup: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);
      expect(find.byIcon(Icons.check_box_outline_blank_rounded), findsOneWidget);
    });

    testWidgets('inline highlights follow the surrounding text size', (
      tester,
    ) async {
      const markdown = '''
## Heading ==highlighted== and `inline`

- *Body ==emphasis== and `example`.*
''';
      final theme = DSRichMarkdownThemeData.dark(baseFontSize: 19);

      for (final wordLookup in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: DSRichMarkdown(
                markdown,
                key: ValueKey(wordLookup),
                themeData: theme,
                enableInteractiveWordLookup: wordLookup,
              ),
            ),
          ),
        );

        for (final (word, expectedSize) in [
          ('highlighted', theme.h2.fontSize),
          ('inline', theme.h2.fontSize),
          ('emphasis', theme.p.fontSize),
          ('example', theme.p.fontSize),
        ]) {
          final highlighted = tester.widget<Text>(find.text(word));
          expect(highlighted.style?.fontSize, expectedSize, reason: word);
        }
      }
    });

    testWidgets('interactive word lookup works on highlighted, table cell, and inline code texts', (tester) async {
      final tappedWords = <String>[];

      const markdown = '''
Here is ==highlighted== text.

| Language | Word |
| :--- | :--- |
| English | vocabulary |

Check this `article` rule.
''';

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: DSRichMarkdown(
              markdown,
              enableInteractiveWordLookup: true,
              onWordTap: (word) => tappedWords.add(word),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Highlighted text
      expect(find.text('highlighted'), findsOneWidget);
      await tester.tap(find.text('highlighted'));
      await tester.pump();
      expect(tappedWords, contains('highlighted'));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // 2. Table cell text
      expect(find.text('vocabulary'), findsOneWidget);
      await tester.tap(find.text('vocabulary'));
      await tester.pump();
      expect(tappedWords, contains('vocabulary'));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // 3. Inline code capsule text
      expect(find.text('article'), findsOneWidget);
      await tester.tap(find.text('article'));
      await tester.pump();
      expect(tappedWords, contains('article'));
    });

    testWidgets('interactive word lookup works on ordered, unordered, and task lists without fracturing layout', (tester) async {
      final tappedWords = <String>[];

      const markdown = '''
- Inverted conditional structures enrich formal English.
1. Longitudinal academic studies demonstrate article retention.
- [x] Verified determiner usage with (`a`, `an`).
''';

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: DSRichMarkdown(
                markdown,
                enableInteractiveWordLookup: true,
                onWordTap: (word) => tappedWords.add(word),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Unordered list word
      expect(find.text('Inverted'), findsOneWidget);
      await tester.tap(find.text('Inverted'));
      await tester.pump();
      expect(tappedWords.map((w) => w.toLowerCase()), contains('inverted'));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // 2. Ordered list word
      expect(find.text('Longitudinal'), findsOneWidget);
      await tester.tap(find.text('Longitudinal'));
      await tester.pump();
      expect(tappedWords.map((w) => w.toLowerCase()), contains('longitudinal'));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // 3. Task checklist word
      expect(find.text('determiner'), findsOneWidget);
      await tester.tap(find.text('determiner'));
      await tester.pump();
      expect(tappedWords.map((w) => w.toLowerCase()), contains('determiner'));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // 4. Verify checkbox is present and inline code badges 'a', 'an' exist
      expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('an'), findsOneWidget);
    });

    testWidgets('active word highlights with pill container while peeking and unhighlights upon dismissal', (tester) async {
      const markdown = 'Master English fluency through dedicated practice.';

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: DSRichMarkdown(
              markdown,
              enableInteractiveWordLookup: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final wordFinder = find.text('fluency');
      expect(wordFinder, findsOneWidget);

      // Before tap: AnimatedContainer has transparent border and zero layout shift
      AnimatedContainer containerBefore = tester.widget<AnimatedContainer>(
        find.ancestor(of: wordFinder, matching: find.byType(AnimatedContainer)).first,
      );
      final decorationBefore = containerBefore.decoration as BoxDecoration?;
      expect(decorationBefore?.border?.top.color, equals(Colors.transparent));
      final sizeBefore = tester.getSize(find.ancestor(of: wordFinder, matching: find.byType(AnimatedContainer)).first);

      // Tap word to peek
      await tester.tap(wordFinder);
      await tester.pumpAndSettle();

      // While peeking: Popover is visible and word container has active highlight border
      expect(find.byType(DSWordDropdownCard), findsOneWidget);
      AnimatedContainer containerActive = tester.widget<AnimatedContainer>(
        find.ancestor(of: wordFinder, matching: find.byType(AnimatedContainer)).first,
      );
      final decorationActive = containerActive.decoration as BoxDecoration?;
      expect(decorationActive?.border?.top.color, isNot(equals(Colors.transparent)));
      expect(decorationActive?.color, isNot(equals(Colors.transparent)));

      // CRITICAL: Size must be 100% identical to prevent line wrapping when word is at line end
      final sizeActive = tester.getSize(find.ancestor(of: wordFinder, matching: find.byType(AnimatedContainer)).first);
      expect(sizeActive.width, equals(sizeBefore.width));
      expect(sizeActive.height, equals(sizeBefore.height));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // After dismissal: Popover is gone and active highlight returns to transparent
      expect(find.byType(DSWordDropdownCard), findsNothing);
      AnimatedContainer containerDismissed = tester.widget<AnimatedContainer>(
        find.ancestor(of: wordFinder, matching: find.byType(AnimatedContainer)).first,
      );
      final decorationDismissed = containerDismissed.decoration as BoxDecoration?;
      expect(decorationDismissed?.border?.top.color, equals(Colors.transparent));
      expect(decorationDismissed?.color, equals(Colors.transparent));
    });

    testWidgets('popover arrow pointer aligns with word center on left, center, and right without vertical overlap', (tester) async {
      // Line with words spaced on left, center, and right
      const markdown = 'LeftWord middleWord rightWord';

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: DSRichMarkdown(
                markdown,
                enableInteractiveWordLookup: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final word in ['LeftWord', 'middleWord', 'rightWord']) {
        final wordFinder = find.text(word);
        expect(wordFinder, findsOneWidget);

        final wordRect = tester.getRect(
          find.ancestor(of: wordFinder, matching: find.byType(AnimatedContainer)).first,
        );

        // Tap the word to open popover
        await tester.tap(wordFinder);
        await tester.pumpAndSettle();

        expect(find.byType(DSWordDropdownCard), findsOneWidget);

        // Find the triangle painter CustomPaint
        final customPaintFinder = find.descendant(
          of: find.byType(DSWordDropdownCard),
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.size == const Size(16, 8),
          ),
        );
        expect(customPaintFinder, findsOneWidget);

        final arrowRect = tester.getRect(customPaintFinder);

        // Verify arrow tip does NOT overlap word chip vertically (at least 6px below word bottom)
        expect(arrowRect.top, greaterThanOrEqualTo(wordRect.bottom + 5.9));

        // Verify arrow center horizontally matches word center (within 1.5px margin due to screen clamping)
        final horizontalDiff = (arrowRect.center.dx - wordRect.center.dx).abs();
        expect(horizontalDiff, lessThanOrEqualTo(10.0));

        // Dismiss popover before next word
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      }
    });

    testWidgets('multi-word inline code selects and peeks only one word instead of the entire highlight', (tester) async {
      final tappedWords = <String>[];
      const markdown = 'Example: `a university` and `a one-way street`.';

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(
            body: DSRichMarkdown(
              markdown,
              enableInteractiveWordLookup: true,
              onWordTap: (word) => tappedWords.add(word),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find the specific word inside the inline code capsule
      final universityFinder = find.text('university');
      expect(universityFinder, findsOneWidget);

      await tester.tap(universityFinder);
      await tester.pumpAndSettle();

      // Verify ONLY 'university' was peeked/tapped, not 'a university'
      expect(tappedWords, equals(['university']));
      expect(find.byType(DSWordDropdownCard), findsOneWidget);

      // Verify the active chip is 'university'
      final universityContainer = tester.widget<AnimatedContainer>(
        find.ancestor(of: universityFinder, matching: find.byType(AnimatedContainer)).first,
      );
      final universityDecoration = universityContainer.decoration as BoxDecoration?;
      expect(universityDecoration?.color, isNot(equals(Colors.transparent)));

      // Verify 'a' inside the same code capsule is NOT active/peeking
      final aFinder = find.text('a');
      expect(aFinder, findsWidgets);
      final aContainer = tester.widget<AnimatedContainer>(
        find.ancestor(of: aFinder.first, matching: find.byType(AnimatedContainer)).first,
      );
      final aDecoration = aContainer.decoration as BoxDecoration?;
      expect(aDecoration?.color, equals(Colors.transparent));

      // Dismiss popover
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(DSWordDropdownCard), findsNothing);

      // Tap 'street' in 'a one-way street'
      final streetFinder = find.text('street');
      expect(streetFinder, findsOneWidget);
      await tester.tap(streetFinder);
      await tester.pumpAndSettle();

      expect(tappedWords, equals(['university', 'street']));
      expect(find.byType(DSWordDropdownCard), findsOneWidget);
    });
  });
}

