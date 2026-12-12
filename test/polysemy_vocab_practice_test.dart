import 'dart:convert';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/core/theme/app_colors.dart';
import 'package:easy_english/core/theme/app_theme.dart';
import 'package:easy_english/design_system/components/choice/ds_choice_option_tile.dart';
import 'package:easy_english/design_system/components/rich_markdown/ds_rich_markdown.dart';
import 'package:easy_english/features/practice/data/datasources/vocabulary_test_remote_datasource.dart';
import 'package:easy_english/features/practice/presentation/screens/vocab_context_quiz_screen.dart';
import 'package:easy_english/features/practice/presentation/widgets/vocabulary_lesson_tests.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

const catalogPath = '/api/v1/vocabulary/tests/';
const lessonId = 'vocab_academic_arguments';
const linkedCatalogPath = '$catalogPath?lesson_id=$lessonId';
const category = {
  'id': 'academic-verbs',
  'title': 'Academic verbs',
  'description': 'Meanings in context',
  'word_count': 1,
};
const testWord = {
  'id': 'word-1',
  'word': 'run',
  'phonetic': '',
  'part_of_speech': 'verb',
  'cefr_level': 'B2',
  'context_sentence': 'She runs the research laboratory.',
  'highlighted_word': 'runs',
  'options': ['Move fast', 'Manage', 'Flow', 'Campaign'],
  'correct_option_index': 1,
  'explanation': 'Here, runs means manages the laboratory.',
};

class VocabularyTestClient extends ApiClient {
  VocabularyTestClient(this.respond);

  final http.Response Function(String path) respond;
  final List<String> requests = [];
  final List<({String path, Map<String, dynamic> body})> submissions = [];

  @override
  Future<http.Response> get(String path) async {
    requests.add(path);
    return respond(path);
  }

  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    submissions.add((path: path, body: body));
    return http.Response('', submissions.length == 1 ? 503 : 204);
  }
}

void main() {
  testWidgets(
    'authored context renders Markdown and supplies a plain Word Bank example',
    (tester) async {
      const sentence = 'Please ==close== the window. It is **cold** in here.';
      final client = VocabularyTestClient(
        (_) => http.Response(
          jsonEncode({
            'words': [
              {
                ...testWord,
                'word': 'close',
                'highlighted_word': 'close',
                'context_sentence': sentence,
              },
            ],
          }),
          200,
        ),
      );
      final items = await VocabularyTestRemoteDataSource(
        client: client,
      ).fetchWords('everyday-actions');
      await tester.pumpWidget(
        MaterialApp(
          home: VocabContextQuizScreen(title: 'Everyday Actions', items: items),
        ),
      );
      await tester.pumpAndSettle();

      final context = find.byType(DSRichMarkdown);
      expect(tester.widget<DSRichMarkdown>(context).data, sentence);
      expect(
        find.descendant(of: context, matching: find.text('close')),
        findsOneWidget,
      );
      expect(
        find.textContaining('It is cold in here.', findRichText: true),
        findsOneWidget,
      );
      expect(
        items.single.senses.single.exampleSentence,
        'Please close the window. It is cold in here.',
      );
    },
  );

  testWidgets(
    'the quiz target word is readable in dark mode and preserves light mode',
    (tester) async {
      final client = VocabularyTestClient(
        (_) => http.Response(
          jsonEncode({
            'words': [testWord],
          }),
          200,
        ),
      );
      final items = await VocabularyTestRemoteDataSource(
        client: client,
      ).fetchWords('academic-verbs');
      final darkTheme = AppTheme.darkThemeFor();
      for (final theme in [AppTheme.lightThemeFor(), darkTheme]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: VocabContextQuizScreen(title: 'Academic verbs', items: items),
          ),
        );
        await tester.pumpAndSettle();
        final highlightedWord = tester.widget<Text>(find.text('runs'));
        final highlight = tester.widget<Container>(
          find.byWidgetPredicate(
            (widget) =>
                widget is Container && identical(widget.child, highlightedWord),
          ),
        );
        final decoration = highlight.decoration! as BoxDecoration;

        if (theme.brightness == Brightness.dark) {
          final foreground = highlightedWord.style!.color!;
          final background = Color.alphaBlend(
            decoration.color!,
            AppColors.darkSurfaceVariant,
          );
          final contrast =
              (foreground.computeLuminance() + 0.05) /
              (background.computeLuminance() + 0.05);
          expect(contrast, greaterThanOrEqualTo(4.5));
          expect(foreground, darkTheme.colorScheme.primary);
        } else {
          expect(highlightedWord.style!.color, AppColors.primary);
          expect(decoration.color, AppColors.lightSurfaceVariant);
        }
      }
    },
  );

  testWidgets('a published category opens a quiz with its authored answers', (
    tester,
  ) async {
    final client = VocabularyTestClient((path) {
      final body = switch (path) {
        linkedCatalogPath => [
          category,
          {
            ...category,
            'id': 'evidence',
            'title': 'Working with evidence',
            'description': 'Evidence and arguments',
          },
        ],
        '${catalogPath}academic-verbs/' => {
          'words': [testWord],
        },
        _ => throw StateError('Unexpected request $path'),
      };
      return http.Response(jsonEncode(body), 200);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VocabularyLessonTests(
            lessonId: lessonId,
            dataSource: VocabularyTestRemoteDataSource(client: client),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Academic verbs'), findsOneWidget);
    expect(find.text('Working with evidence'), findsOneWidget);
    expect(find.text('Meanings in context\n1 word'), findsOneWidget);
    await tester.tap(find.text('Academic verbs'));
    await tester.pumpAndSettle();

    expect(client.requests, [
      linkedCatalogPath,
      '${catalogPath}academic-verbs/',
    ]);
    final quiz = tester.widget<VocabContextQuizScreen>(
      find.byType(VocabContextQuizScreen),
    );
    expect(quiz.items.single.questions.single.highlightedWord, 'runs');
    expect(quiz.items.single.senses.single.definition, 'Manage');
    expect(find.byType(DSChoiceOptionTile), findsNWidgets(4));
    final manage = find.widgetWithText(DSChoiceOptionTile, 'Manage');
    expect(
      find.descendant(of: manage, matching: find.text('B')),
      findsOneWidget,
    );
    await tester.tap(manage);
    await tester.pumpAndSettle();
    expect(
      find.text('Here, runs means manages the laboratory.'),
      findsOneWidget,
    );

    final results = find.text('See Results');
    await tester.ensureVisible(results);
    await tester.tap(results);
    await tester.pumpAndSettle();
    expect(find.text('Practice Complete!'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('Could not save vocabulary progress.'), findsOneWidget);
    await tester.tap(find.text('Retry save'));
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary progress saved.'), findsOneWidget);
    expect(client.submissions, hasLength(2));
    for (final submission in client.submissions) {
      expect(submission.path, '${catalogPath}academic-verbs/submit/');
      expect(submission.body, {
        'answers': {'word-1': 1},
      });
    }
  });

  testWidgets('lesson tests retry a failed request and hide an empty list', (
    tester,
  ) async {
    var requests = 0;
    final client = VocabularyTestClient((_) {
      requests++;
      return requests == 1 ? http.Response('', 503) : http.Response('[]', 200);
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VocabularyLessonTests(
            lessonId: lessonId,
            dataSource: VocabularyTestRemoteDataSource(client: client),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Vocabulary tests could not be loaded.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Test yourself'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(client.requests, [linkedCatalogPath, linkedCatalogPath]);
  });
}
