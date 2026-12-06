import 'package:easy_english/core/theme/app_theme.dart';
import 'package:easy_english/features/text_lab/data/grammar_breakdown_examples.dart';
import 'package:easy_english/features/text_lab/domain/grammar_breakdown.dart';
import 'package:easy_english/features/text_lab/presentation/screens/grammar_breakdown_screen.dart';
import 'package:easy_english/features/text_lab/presentation/screens/interactive_text_playground_screen.dart';
import 'package:easy_english/features/text_lab/presentation/widgets/grammar_breakdown_walkthrough.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Each example has unambiguous clause text nested in its parent', () {
    for (final example in grammarBreakdownExamples) {
      for (final clause in example.allClauses) {
        final start = example.sentence.indexOf(clause.text);
        expect(start, isNonNegative, reason: clause.text);
        expect(example.sentence.lastIndexOf(clause.text), start);
        if (clause.attachment case final attachment?) {
          expect(example.sentence, contains(attachment));
          expect(clause.text, isNot(contains(attachment)));
        }
        final parts = <({int start, int end})>[];
        for (final part in clause.parts.where((part) => part.isExplicit)) {
          final matches = RegExp(
            '\\b${RegExp.escape(part.text)}\\b',
          ).allMatches(clause.text);
          expect(
            matches,
            hasLength(1),
            reason: '${part.text} in ${clause.text}',
          );
          final match = matches.single;
          expect(clause.text.indexOf(part.text), match.start);
          parts.add((start: match.start, end: match.end));
        }
        parts.sort((a, b) => a.start.compareTo(b.start));
        for (var i = 1; i < parts.length; i++) {
          expect(parts[i].start, greaterThanOrEqualTo(parts[i - 1].end));
        }
        for (final child in clause.children) {
          expect(clause.text, contains(child.text));
          expect(child.text.length, lessThan(clause.text.length));
          expect(clause.text, contains(child.attachment));
          expect(example.ancestorsOf(child).last, clause);
        }
      }
    }
  });

  testWidgets(
    'Experiment opens the breakdown and the optional structure jumps to a clause',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: InteractiveTextPlaygroundScreen()),
      );
      await _tapText(tester, 'Grammar Breakdown');
      expect(find.byType(GrammarBreakdownScreen), findsOneWidget);

      const embedded = 'where the trail stayed dry';
      expect(find.text('How it fits'), findsOneWidget);
      expect(find.text('Sentence structure'), findsNothing);
      await _tapText(tester, 'View sentence structure');
      expect(find.text('Sentence structure'), findsOneWidget);
      final embeddedText = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(embedded),
      );
      expect(embeddedText, findsOneWidget);
      await tester.ensureVisible(embeddedText);
      await tester.tap(embeddedText);
      await tester.pumpAndSettle();
      expect(_walkthroughText('Step 3 of 5'), findsOneWidget);
      expect(_highlights(tester).keys, ['where', 'the trail', 'stayed', 'dry']);
      expect(find.byType(BottomSheet), findsNothing);
      expect(_walkthroughText('Step 3 of 5').hitTestable(), findsOneWidget);
      expect(
        _walkthroughText('knew → where the trail stayed dry'),
        findsOneWidget,
      );

      await _tapText(tester, 'Relative clause ›');
      expect(_walkthroughText('Step 2 of 5').hitTestable(), findsOneWidget);
      await _tapText(tester, 'Main clause ›');
      expect(_walkthroughText('Step 1 of 5').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('Walkthrough arrows, words and cards share concept colors', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: GrammarBreakdownScreen()));
    expect(_walkthroughText('Step 1 of 5'), findsOneWidget);
    final first = _highlights(tester);
    const object = 'the guide who knew where the trail stayed dry';
    expect(first.keys, ['We', 'followed', object]);
    expect(first.values.toSet(), hasLength(3));
    for (final entry in first.entries) {
      expect(
        tester.widget<Text>(_walkthroughText(entry.key)).style?.color,
        entry.value,
      );
    }
    final paintedSentence = find
        .ancestor(
          of: _annotatedSentence,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint && widget.foregroundPainter != null,
          ),
        )
        .first;
    expect(
      paintedSentence,
      paints
        ..path(color: first['We'])
        ..path(color: first['followed'])
        ..path(color: first[object]),
    );

    await tester.tap(find.byTooltip('Next clause'));
    await tester.pumpAndSettle();
    expect(_walkthroughText('Step 2 of 5'), findsOneWidget);
    expect(_walkthroughText('Main clause ›'), findsOneWidget);
    final relative = _highlights(tester);
    expect(relative.keys, ['who', 'knew', 'where the trail stayed dry']);
    expect(relative['who'], first['We']);
    expect(relative['knew'], first['followed']);

    await tester.tap(find.byTooltip('Next clause'));
    await tester.pumpAndSettle();
    expect(_walkthroughText('Relative clause ›'), findsOneWidget);
    final embedded = _highlights(tester);
    expect(embedded.keys, ['where', 'the trail', 'stayed', 'dry']);
    expect(embedded.values.toSet(), hasLength(4));

    await tester.tap(find.byTooltip('Previous clause'));
    await tester.pumpAndSettle();
    expect(_walkthroughText('Step 2 of 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Role cards match heights and a lone card fills the row', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkThemeFor(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.4,
          child: child!,
        ),
        home: const GrammarBreakdownScreen(),
      ),
    );

    Rect bounds(GrammarRole role) => tester.getRect(find.byKey(ValueKey(role)));

    final subject = bounds(GrammarRole.subject);
    final verb = bounds(GrammarRole.verb);
    final object = bounds(GrammarRole.object);
    expect(verb.size, subject.size);
    expect(object.height, subject.height);
    expect(object.left, subject.left);
    expect(object.right, verb.right);
    expect(object.top, greaterThan(subject.bottom));

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byTooltip('Next clause'));
      await tester.pumpAndSettle();
    }
    expect(_walkthroughText('Step 5 of 5'), findsOneWidget);
    final marker = bounds(GrammarRole.marker);
    final roads = bounds(GrammarRole.subject);
    final flood = bounds(GrammarRole.verb);
    expect(roads.size, marker.size);
    expect(flood.height, marker.height);
    expect(flood.left, marker.left);
    expect(flood.right, roads.right);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A narrow screen supports the structure and switching examples', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkThemeFor(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.4,
          child: child!,
        ),
        home: const GrammarBreakdownScreen(),
      ),
    );

    await _tapText(tester, 'The report');
    expect(find.text('Compound-complex sentence'), findsOneWidget);
    await _tapText(tester, 'View sentence structure');
    final sheet = find.byType(BottomSheet);
    final embedded = find.descendant(
      of: sheet,
      matching: find.text('how the data was collected'),
    );
    await tester.scrollUntilVisible(
      embedded,
      180,
      scrollable: find.descendant(of: sheet, matching: find.byType(Scrollable)),
    );
    await tester.pumpAndSettle();
    expect(embedded.hitTestable(), findsOneWidget);
    await tester.tap(embedded);
    await tester.pumpAndSettle();
    expect(_walkthroughText('Step 6 of 6'), findsOneWidget);
    expect(_walkthroughText('was collected'), findsOneWidget);
    expect(_walkthroughText('Infinitive clause ›'), findsOneWidget);
    await _tapText(tester, 'The library');
    expect(find.text('Complex sentence'), findsOneWidget);
    expect(_walkthroughText('Conditional clause'), findsOneWidget);
    expect(find.text('Sentence structure'), findsNothing);
    expect(_highlights(tester).keys, [
      'If',
      'the librarian',
      'confirms',
      'that the room we booked is free',
    ]);
    expect(tester.takeException(), isNull);
  });
}

final _annotatedSentence = find.byKey(
  const ValueKey('annotated-grammar-sentence'),
);

Finder _walkthroughText(String text) => find.descendant(
  of: find.byType(GrammarBreakdownWalkthrough),
  matching: find.text(text),
);

Map<String, Color> _highlights(WidgetTester tester) {
  final span = tester.widget<RichText>(_annotatedSentence).text as TextSpan;
  expect(span.toPlainText(), isNotEmpty);
  return {
    for (final part in span.children!.cast<TextSpan>())
      part.text!: ?part.style?.color,
  };
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}
