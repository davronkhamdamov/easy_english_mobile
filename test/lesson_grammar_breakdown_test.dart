import 'dart:async';
import 'dart:convert';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/grammar/data/models/lesson_grammar_breakdown_model.dart';
import 'package:easy_english/features/grammar/data/repositories/lesson_grammar_breakdown_repository.dart';
import 'package:easy_english/features/grammar/presentation/screens/lesson_grammar_breakdown_screen.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_breakdown_preview.dart';
import 'package:easy_english/features/grammar/presentation/widgets/grammar_directive_syntax.dart';
import 'package:easy_english/features/grammar/presentation/widgets/lesson_grammar_markdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

String _block(String id) => ':::grammar{id="$id"}\n:::';

Map<String, Object?> _snapshot(String id, {int version = 1}) => {
  'id': id,
  'version': version,
  'content': {
    'title': 'The present perfect',
    'topic': 'Present perfect',
    'cefr_level': 'B1',
    'sentence': '📝 I have finished my work.',
    'translation': 'The work is done.',
    'short_explanation': 'What matters is the result.',
    'detailed_explanation': 'The action is complete and relevant now.',
    'sentence_structure': 'Subject + auxiliary + past participle + object',
    'tense': 'present_perfect',
    'aspect': 'perfect',
    'voice': 'active',
    'tokens': [
      _token('emoji', 0, '📝'),
      _token('subject', 2, 'I', role: 'subject'),
      _token('auxiliary', 4, 'have', role: 'auxiliary'),
      _token(
        'verb',
        9,
        'finished',
        role: 'main_verb',
        extras: {
          'part_of_speech': 'verb',
          'morphology': {'verb_form': 'past_participle'},
          'short_explanation': 'Finished names the completed action.',
          'detailed_explanation': 'Finished is the past participle of finish.',
          'examples': ['She has finished her homework.'],
        },
      ),
      _token('det', 18, 'my', role: 'possessive_determiner'),
      _token('noun', 21, 'work', role: 'head_noun'),
      _token('period', 25, '.', extras: {'part_of_speech': 'punctuation'}),
    ],
    'constituents': [
      {
        'id': 'object',
        'token_ids': ['det', 'noun'],
        'role': 'direct_object',
        'short_explanation': 'My work receives the action of finished.',
      },
      {
        'id': 'verb_phrase',
        'token_ids': ['auxiliary', 'verb', 'det', 'noun'],
        'role': 'verb_phrase',
        'short_explanation': 'The phrase contains the verb and its object.',
      },
    ],
    'timeline': {
      'events': [
        {'position': -35, 'label': 'Work completed'},
        {'position': 0, 'label': 'The result matters now'},
      ],
    },
    'transformations': [
      {'label': 'Negative', 'sentence': "I haven't finished my work."},
    ],
    'quiz': {
      'question': 'Which sentence uses the present perfect?',
      'options': ['I have finish.', 'I have finished.'],
      'correct_index': 1,
      'explanation': 'Use have and the past participle.',
    },
  },
};

Map<String, Object> _token(
  String id,
  int start,
  String text, {
  String role = '',
  Map<String, Object> extras = const {},
}) => {
  'id': id,
  'start': start,
  'end': start + text.runes.length,
  'text': text,
  'role': role,
  if (role == 'subject') 'short_explanation': 'I is the subject.',
  ...extras,
};

Map<String, Object?> _reference(
  String markdown,
  String block,
  int offset,
  int? version,
) {
  final start = markdown.indexOf(block, offset);
  assert(start >= 0);
  final before = markdown.substring(0, start);
  final id = RegExp(r'id="([^"]+)"').firstMatch(block)![1]!;
  return {
    'id': id,
    'mode': 'compact',
    'line': '\n'.allMatches(before).length + 1,
    'start': before.runes.length,
    'end': before.runes.length + block.runes.length,
    'version': version,
  };
}

http.Response _batch(
  List<Map<String, Object?>> references,
  Map<String, Object?> breakdowns,
) => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      'references': references,
      'breakdowns': breakdowns,
      'issues': [],
    }),
  ),
  200,
);

class _Api extends ApiClient {
  final requests = <String>[];
  final responses = <Future<http.Response>>[];

  @override
  Future<http.Response> get(String path) {
    requests.add(path);
    return responses.removeAt(0);
  }
}

Widget _lesson(String markdown, _Api api, {ScrollController? controller}) =>
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(12),
          child: LessonGrammarMarkdown(
            markdown,
            lessonId: 'lesson-1',
            repository: LessonGrammarBreakdownRepository(client: api),
          ),
        ),
      ),
    );

void main() {
  test('finds top-level directives with Unicode and CRLF source ranges', () {
    const actual = '  :::grammar{mode="compact" id="actual-1"} \r\n :::';
    final literal = _block('literal');
    final quoted = literal.split('\n').map((line) => '> $line').join('\n');
    final indented = literal.split('\n').map((line) => '    $line').join('\n');
    final markdown = [
      '# 📖 Lesson',
      '````md\n```\n$literal\n````',
      '~~~~\n$literal\n~~~~',
      '<!--\n$literal\n-->',
      '<pre>\n$literal\n</pre>',
      '<script>\n$literal\n</script>',
      '<style>\n$literal\n</style>',
      '<textarea>\n$literal\n</textarea>',
      quoted,
      indented,
      ':::grammar{id="double" id="second"}\n:::',
      ':::grammar{id="bad" mode="expanded"}\n:::',
      ':::grammar{id="body"}\nText\n:::',
      '$actual\r',
      _block('next'),
    ].join('\n\n');
    final directives = GrammarDirectiveSyntax.findIn(markdown).values.toList();
    expect(directives.map((item) => item.id), ['actual-1', 'next']);
    final runes = markdown.runes.toList();
    final first = directives.first;
    expect(
      String.fromCharCodes(runes.sublist(first.start, first.end)),
      '$actual\r',
    );
  });

  test('keeps sentence offsets, overlapping groups and optional fields', () {
    final model = LessonGrammarBreakdownModel.fromJson(_snapshot('one'))!;
    expect(model.tokens[1].start, 3);
    expect(model.constituents.map((item) => item.text), [
      'my work',
      'have finished my work',
    ]);
    expect(model.structureParts.map((item) => item.text), [
      '📝',
      'I',
      'have finished my work',
    ]);
    final minimal = LessonGrammarBreakdownModel.fromJson({
      'id': 'old',
      'version': 2,
      'content': {'sentence': 'A sentence.'},
    })!;
    expect(minimal.quiz, isNull);
    expect(minimal.timeline, isEmpty);
    expect(minimal.transformations, isEmpty);
  });

  test(
    'caches snapshots at the pinned version and validates reference versions',
    () async {
      final first = _block('one');
      final reference = _reference(first, first, 0, 1);
      final api = _Api()
        ..responses.addAll([
          Future.value(_batch([reference], {'one': _snapshot('one')})),
          Future.value(_batch([reference], {'one': _snapshot('one')})),
          Future.value(
            _batch([reference], {'one': _snapshot('one', version: 2)}),
          ),
          Future.value(
            _batch(
              [
                {...reference, 'version': 2},
              ],
              {'one': _snapshot('one', version: 2)},
            ),
          ),
        ]);
      final repository = LessonGrammarBreakdownRepository(client: api);
      final snapshot = (await repository.loadLesson(
        'first/lesson',
      )).values.single;
      expect(
        api.requests.first,
        contains('first%2Flesson/grammar-breakdowns/'),
      );
      expect(
        (await repository.loadLesson('second')).values.single,
        same(snapshot),
      );
      expect(await repository.loadLesson('mismatched'), isEmpty);
      expect((await repository.loadLesson('updated')).values.single.version, 2);
    },
  );

  testWidgets('renders repeated and missing references in one lesson batch', (
    tester,
  ) async {
    final block = _block('one');
    final missing = _block('missing');
    final markdown =
        '[Read the note][note]\n\n$block\n\n$missing\n\n$block\n\n'
        '**After the example**\n\n[note]: https://example.org/note';
    final pending = Completer<http.Response>();
    final api = _Api()..responses.add(pending.future);
    await tester.pumpWidget(_lesson(markdown, api));
    expect(find.text('Loading grammar breakdown…'), findsNWidgets(3));
    expect(find.text('After the example', findRichText: true), findsOneWidget);
    expect(api.requests, [
      '/api/v1/grammar/topics/lesson-1/grammar-breakdowns/',
    ]);

    pending.complete(
      _batch(
        [
          _reference(markdown, block, 0, 1),
          _reference(markdown, missing, 0, null),
          _reference(markdown, block, markdown.indexOf(block) + 1, 1),
        ],
        {'one': _snapshot('one')},
      ),
    );
    await tester.pumpAndSettle();
    final previews = find.byType(GrammarBreakdownPreview);
    expect(previews, findsNWidgets(2));
    final contentBounds = tester
        .getRect(find.byType(SingleChildScrollView))
        .deflate(12);
    for (var index = 0; index < 2; index++) {
      final cardBounds = tester.getRect(
        find.descendant(of: previews.at(index), matching: find.byType(Card)),
      );
      expect(cardBounds.left, contentBounds.left);
      expect(cardBounds.right, contentBounds.right);
    }
    expect(find.text('Grammar breakdown unavailable.'), findsOneWidget);
    expect(find.text('Read the note', findRichText: true), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an API failure leaves the article readable and retry works', (
    tester,
  ) async {
    final block = _block('one');
    final markdown = '# Keep reading\n\n$block';
    final api = _Api()
      ..responses.addAll([
        Future.value(http.Response('Service unavailable', 503)),
        Future.value(
          _batch(
            [_reference(markdown, block, 0, 1)],
            {'one': _snapshot('one')},
          ),
        ),
      ]);
    await tester.pumpWidget(_lesson(markdown, api));
    await tester.pumpAndSettle();
    expect(find.text('Keep reading', findRichText: true), findsOneWidget);
    expect(find.text('Could not load the grammar breakdown.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(GrammarBreakdownPreview), findsOneWidget);
    expect(api.requests, hasLength(2));
  });

  testWidgets('literal directives never cause a request', (tester) async {
    final api = _Api();
    await tester.pumpWidget(_lesson('```md\n${_block('one')}\n```', api));
    await tester.pumpAndSettle();
    expect(api.requests, isEmpty);
    expect(find.byType(GrammarBreakdownPreview), findsNothing);
  });

  testWidgets(
    'selects tokens and phrases locally, answers quiz and returns to the article',
    (tester) async {
      final block = _block('one');
      final intro = List.generate(
        12,
        (i) => '## Heading $i\n\nText for this paragraph.',
      ).join('\n\n');
      final markdown = '$intro\n\n$block\n\nThe lesson continues.';
      final api = _Api()
        ..responses.add(
          Future.value(
            _batch(
              [_reference(markdown, block, 0, 1)],
              {'one': _snapshot('one')},
            ),
          ),
        );
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_lesson(markdown, api, controller: controller));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Explore breakdown'));
      await tester.pumpAndSettle();
      final scrollPosition = controller.offset;
      await tester.tap(find.text('I'));
      await tester.pumpAndSettle();
      expect(find.text('I is the subject.'), findsOneWidget);
      await tester.tap(find.text('Explore breakdown'));
      await tester.pumpAndSettle();
      expect(find.byType(LessonGrammarBreakdownScreen), findsOneWidget);
      expect(find.text('I is the subject.'), findsOneWidget);

      await tester.tap(find.text('finished'));
      await tester.pumpAndSettle();
      expect(
        find.text('finished · Main verb', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Finished names the completed action.'), findsOneWidget);
      expect(find.text('Part of speech'), findsNothing);
      expect(
        find.text('Finished is the past participle of finish.'),
        findsNothing,
      );

      await tester.ensureVisible(find.text('More details'));
      await tester.tap(find.text('More details'));
      await tester.pumpAndSettle();
      expect(
        find.text('Finished is the past participle of finish.'),
        findsOneWidget,
      );
      expect(find.text('Part of speech'), findsOneWidget);
      expect(find.text('Verb form · Past participle'), findsOneWidget);
      expect(find.text('She has finished her homework.'), findsOneWidget);
      await tester.tap(find.text('Hide details'));
      await tester.pumpAndSettle();
      expect(find.text('She has finished her homework.'), findsNothing);

      await tester.ensureVisible(find.text('my work · Direct object'));
      await tester.tap(find.text('my work · Direct object'));
      await tester.pumpAndSettle();
      expect(
        find.text('My work receives the action of finished.'),
        findsOneWidget,
      );
      await tester.tap(find.text('have finished my work · Verb phrase'));
      await tester.pumpAndSettle();
      expect(
        find.text('The phrase contains the verb and its object.'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Whole sentence'));
      await tester.tap(find.text('Whole sentence'));
      await tester.pumpAndSettle();
      expect(
        find.text('The action is complete and relevant now.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Selected text'));
      await tester.pumpAndSettle();
      expect(
        find.text('The phrase contains the verb and its object.'),
        findsOneWidget,
      );
      expect(find.text('Work completed'), findsOneWidget);
      expect(find.text("I haven't finished my work."), findsOneWidget);

      await tester.ensureVisible(find.text('I have finish.'));
      await tester.tap(find.text('I have finish.'));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect'), findsOneWidget);
      await tester.tap(find.text('I have finished.'));
      await tester.pumpAndSettle();
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Use have and the past participle.'), findsOneWidget);

      await tester.ensureVisible(find.text('finished').first);
      await tester.tap(find.text('finished').first);
      await tester.pumpAndSettle();
      expect(find.text('Correct'), findsOneWidget);
      expect(api.requests, hasLength(1));

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(LessonGrammarBreakdownScreen), findsNothing);
      expect(find.text('I is the subject.'), findsOneWidget);
      expect(controller.offset, scrollPosition);
    },
  );

  testWidgets(
    'preview and detail fit a narrow dark viewport at 2x text scale',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final breakdown = LessonGrammarBreakdownModel.fromJson(_snapshot('one'))!;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: GrammarBreakdownPreview(breakdown: breakdown),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('finished, Main verb'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Explore breakdown'));
      await tester.tap(find.text('Explore breakdown'));
      await tester.pumpAndSettle();
      expect(find.byType(LessonGrammarBreakdownScreen), findsOneWidget);
      final detailContext = tester.element(
        find.byType(LessonGrammarBreakdownScreen),
      );
      expect(Theme.of(detailContext).brightness, Brightness.dark);
      expect(MediaQuery.textScalerOf(detailContext).scale(16), 32);
      expect(tester.takeException(), isNull);
    },
  );
}
