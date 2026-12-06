import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/grammar/data/datasources/grammar_remote_datasource.dart';
import 'package:easy_english/features/grammar/data/repositories/grammar_repository_impl.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_evaluation.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_mistake_record.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_topic.dart';
import 'package:easy_english/features/grammar/domain/entities/grammar_lesson_category.dart';
import 'package:easy_english/features/grammar/domain/repositories/grammar_repository.dart';
import 'package:easy_english/features/grammar/domain/usecases/evaluate_grammar.dart';
import 'package:easy_english/features/sentence_builder/data/datasources/sentence_builder_remote_data_source.dart';
import 'package:easy_english/features/sentence_builder/presentation/providers/sentence_builder_provider.dart';
import 'package:easy_english/features/sentence_builder/presentation/screens/sentence_builder_screen.dart';
import 'package:easy_english/features/sentence_builder/presentation/widgets/evaluation_result_card.dart';
import 'package:easy_english/features/sentence_builder/presentation/widgets/sentence_input_field.dart';
import 'package:easy_english/features/sentence_builder/presentation/widgets/target_word_card.dart';

class FakeGrammarRepository implements GrammarRepository {
  final bool shouldFail;
  final GrammarEvaluation? evaluationToReturn;
  String? lastPrompt;

  FakeGrammarRepository({this.shouldFail = false, this.evaluationToReturn});

  @override
  Future<GrammarEvaluation> evaluateGrammar({
    required String sentence,
    String? targetWord,
    String? prompt,
  }) async {
    lastPrompt = prompt;
    if (shouldFail) {
      throw Exception('Network timeout during evaluation');
    }
    return evaluationToReturn ??
        const GrammarEvaluation(
          isCorrect: true,
          explanation: 'Excellent use of the target word in academic context.',
          correctedSentence: 'Foster academic innovation.',
        );
  }

  @override
  Future<List<GrammarTopic>> getGrammarRoadmap() async => [];

  @override
  Future<List<GrammarTopic>> getTopicsByType(String type) async => [];

  @override
  Future<List<GrammarLessonCategory>> getLessonCategories() async => [];

  @override
  Future<GrammarTopic> getGrammarTopic(String id) async => const GrammarTopic(
    id: 'test_topic',
    title: 'Test topic',
    description: '',
    cefrLevel: 'A1',
  );

  @override
  Future<List<GrammarMistakeRecord>> getGrammarMistakes() async => [];
}

class _SentenceApiClient extends ApiClient {
  final submissions = <String>[];

  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    expect(path, '/api/v1/ai/evaluate-sentence-builder');
    expect(body['target_word'], 'Foster');
    expect(
      body['prompt'],
      'Include a subordinate clause or use passive voice.',
    );
    final sentence = body['user_sentence'] as String;
    submissions.add(sentence);
    final isCorrect = sentence == 'Growth was fostered by the new policy.';
    return http.Response(
      jsonEncode({
        'is_correct': isCorrect,
        'feedback': isCorrect
            ? 'Natural use of the target word in passive voice.'
            : 'Write a complete academic sentence using “Foster”.',
        'corrections': isCorrect ? [] : ['Add a subject and a verb.'],
        'band_8_expressions': isCorrect
            ? ['Innovation was fostered through public investment.']
            : [],
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
}

class _PromptApiClient extends ApiClient {
  static const firstWordId = 'f95f7946-fd2c-4847-8c11-b52712ea6437';
  static const secondWordId = 'db19bac8-00be-4403-89ba-d824565f3b54';
  bool unavailable = false;

  @override
  Future<http.Response> get(String path) async {
    if (path ==
        '/api/v1/chatgpt-practice/sentence-builder/sessions/?offset=0') {
      return http.Response('{"count":0,"results":[]}', 200);
    }
    if (unavailable) return http.Response('{}', 503);
    final next = Uri.parse(path).queryParameters['after_word_id'];
    expect(Uri.parse(path).path, '/api/v1/sentence-builder/prompt/');
    expect(next, anyOf(isNull, firstWordId));
    return http.Response(
      jsonEncode({
        'word_id': next == null ? firstWordId : secondWordId,
        'target_word': next == null ? 'Elucidate' : 'Develop',
        'prompt_instructions': 'Use a relative clause.',
      }),
      200,
    );
  }

  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    if (path == '/api/v1/sentence-builder/free-check/') {
      expect(body, {'sentence': 'The early bird arrived.'});
      return http.Response(
        '{"evaluation":{"is_correct":true,"feedback":"Clear sentence."},'
        '"word_bank_matches":[{"word":"early bird"}]}',
        200,
      );
    }
    expect(path, '/api/v1/chatgpt-practice/sentence-builder/sessions/');
    expect(
      body,
      anyOf(
        {'word_id': secondWordId},
        {
          'selected_words': ['Elucidate', 'Develop'],
        },
      ),
    );
    return http.Response('{"launch_prompt":"Start this saved exercise."}', 201);
  }
}

void main() {
  testWidgets(
    'vocabulary practice starts with a target word and can retry loading',
    (tester) async {
      final client = _PromptApiClient()..unavailable = true;
      final provider = SentenceBuilderProvider(
        remote: SentenceBuilderRemoteDataSource(client: client),
      );
      addTearDown(provider.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: SentenceBuilderScreen(
            startWithTarget: true,
            provider: provider,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SentenceInputField), findsNothing);

      client.unavailable = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Elucidate'), findsOneWidget);
      expect(find.text('Evaluate with ChatGPT'), findsOneWidget);
    },
  );

  group('SentenceBuilderProvider Tests', () {
    test('Checks all selected words in one sentence evaluation', () async {
      final repository = FakeGrammarRepository();
      final provider = SentenceBuilderProvider(
        evaluateGrammar: EvaluateGrammar(repository: repository),
      );
      addTearDown(provider.dispose);
      provider.useSelectedWords(['Foster', 'Develop']);

      await provider.submitSentence('We foster creativity and develop skills.');

      expect(repository.lastPrompt, contains('“Foster”, “Develop”'));
      expect(repository.lastPrompt, contains('Check each word individually'));
    });

    test('Creates one ChatGPT session for all selected words', () async {
      final provider = SentenceBuilderProvider(
        remote: SentenceBuilderRemoteDataSource(client: _PromptApiClient()),
      );
      addTearDown(provider.dispose);
      expect(
        await provider.createLaunchPrompt(
          '',
          selectedWords: ['Elucidate', 'Develop'],
        ),
        'Start this saved exercise.',
      );
    });

    test(
      'Free Writing checks grammar and Word Bank without a prompt',
      () async {
        final provider = SentenceBuilderProvider(
          remote: SentenceBuilderRemoteDataSource(client: _PromptApiClient()),
        );
        addTearDown(provider.dispose);
        final result = await provider.submitSentence(
          'The early bird arrived.',
          freeWriting: true,
        );
        expect(provider.prompt, isNull);
        expect(result?.feedback, 'Clear sentence.');
        expect(provider.wordBankMatches, ['early bird']);
      },
    );

    test('Loads backend exercises and launches the selected word', () async {
      final client = _PromptApiClient();
      final provider = SentenceBuilderProvider(
        remote: SentenceBuilderRemoteDataSource(client: client),
      );
      addTearDown(provider.dispose);
      expect(provider.prompt, isNull);
      expect(await provider.loadPrompt(), isTrue);
      expect(provider.targetWord, 'Elucidate');
      expect(provider.promptInstructions, 'Use a relative clause.');
      expect(provider.isEvaluating, false);
      expect(provider.evaluation, null);
      expect(provider.errorMessage, null);
      client.unavailable = true;
      expect(await provider.loadPrompt(next: true), isFalse);
      expect(provider.targetWord, 'Elucidate');
      expect(provider.promptError, isNotNull);
      client.unavailable = false;
      expect(await provider.loadPrompt(next: true), isTrue);
      expect(provider.targetWord, 'Develop');
      expect(
        await provider.createLaunchPrompt(provider.prompt!.wordId),
        'Start this saved exercise.',
      );
    });

    test('Initial state with custom parameters', () {
      final provider = SentenceBuilderProvider(
        initialWord: 'Paramount',
        initialPrompt: 'Write a sentence with Paramount.',
      );
      expect(provider.targetWord, 'Paramount');
      expect(provider.promptInstructions, 'Write a sentence with Paramount.');
    });

    test('Empty sentence submission returns null', () async {
      final provider = SentenceBuilderProvider();
      final result = await provider.submitSentence('   ');
      expect(result, null);
      expect(provider.isEvaluating, false);
      expect(provider.evaluation, null);
    });

    test(
      'Successful sentence evaluation via EvaluateGrammar usecase',
      () async {
        final repository = FakeGrammarRepository(
          evaluationToReturn: const GrammarEvaluation(
            isCorrect: true,
            explanation: 'Great sentence structure.',
            correctedSentence: 'It is paramount to foster education.',
          ),
        );
        final evaluateGrammar = EvaluateGrammar(repository: repository);
        final provider = SentenceBuilderProvider(
          initialWord: 'Foster',
          evaluateGrammar: evaluateGrammar,
        );

        final result = await provider.submitSentence(
          'It is necessary to foster growth in local communities.',
        );

        expect(result, isNotNull);
        expect(result!.isCorrect, true);
        expect(result.feedback, 'Great sentence structure.');
        expect(provider.evaluation, isNotNull);
        expect(provider.evaluation!.isCorrect, true);
        expect(provider.isEvaluating, false);
        expect(provider.errorMessage, null);
      },
    );

    test('Failed sentence evaluation sets error message', () async {
      final repository = FakeGrammarRepository(shouldFail: true);
      final evaluateGrammar = EvaluateGrammar(repository: repository);
      final provider = SentenceBuilderProvider(
        initialWord: 'Foster',
        evaluateGrammar: evaluateGrammar,
      );

      final result = await provider.submitSentence('Some invalid sentence');

      expect(result, null);
      expect(provider.evaluation, null);
      expect(provider.isEvaluating, false);
      expect(
        provider.errorMessage,
        'Unable to check your sentence. Please try again.',
      );

      provider.clearError();
      expect(provider.errorMessage, null);
    });
  });

  group('SentenceBuilder Widget Tests', () {
    testWidgets('Opening without an exercise shows the editor and history', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: SentenceBuilderScreen()));
      expect(find.byType(SegmentedButton<bool>), findsNothing);
      expect(find.text('Target Word'), findsNothing);
      expect(find.text('Free Writing'), findsNothing);
      expect(find.text('Write a sentence about anything.'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('TargetWordCard displays word and instructions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TargetWordCard(
              targetWord: 'Elucidate',
              promptInstructions: 'Elucidate your argument clearly.',
            ),
          ),
        ),
      );

      expect(find.text('Elucidate'), findsOneWidget);
      expect(find.text('Target Word'), findsNothing);
      expect(find.text('Elucidate your argument clearly.'), findsOneWidget);
    });

    for (final (label, selectedWords, initialWord, expectedPrompt) in [
      (
        'free writing',
        <String>[],
        null,
        'You are my English Sentence Builder tutor.',
      ),
      (
        'selected words',
        ['Elucidate', 'Develop'],
        null,
        'Start this saved exercise.',
      ),
      ('a target word', <String>[], 'Elucidate', 'Write a sentence using'),
    ]) {
      testWidgets('Evaluate with ChatGPT submits the draft for $label', (
        tester,
      ) async {
        final provider = SentenceBuilderProvider(
          initialWord: initialWord,
          remote: SentenceBuilderRemoteDataSource(client: _PromptApiClient()),
        );
        addTearDown(provider.dispose);
        final messenger = tester.binding.defaultBinaryMessenger;
        const channel = MethodChannel('plugins.flutter.io/url_launcher');
        final launched = <Uri>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'launch');
          launched.add(Uri.parse(call.arguments['url'] as String));
          return true;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

        await tester.pumpWidget(
          MaterialApp(
            home: SentenceBuilderScreen(
              provider: provider,
              selectedWords: selectedWords,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final button = find.widgetWithText(
          ElevatedButton,
          'Evaluate with ChatGPT',
        );
        expect(button, findsOneWidget);
        expect(
          find.ancestor(of: button, matching: find.byType(SentenceInputField)),
          findsOneWidget,
        );
        expect(find.text('Submit & Evaluate'), findsNothing);
        expect(tester.widget<ElevatedButton>(button).onPressed, isNotNull);

        const draft = 'I will elucidate the topic and develop the argument.';
        await tester.enterText(find.byType(TextField), draft);
        await tester.tap(button);
        await tester.pumpAndSettle();

        expect(launched.single.host, 'chatgpt.com');
        expect(
          launched.single.queryParameters['q'],
          allOf(contains(expectedPrompt), endsWith(jsonEncode(draft))),
        );
        expect(find.text('Copy ChatGPT prompt'), findsOneWidget);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller?.text,
          draft,
        );
      });
    }

    testWidgets('EvaluationResultCard renders evaluation details', (
      WidgetTester tester,
    ) async {
      const evaluation = GrammarEvaluation(
        isCorrect: false,
        explanation: 'Minor grammar issues detected.',
        correctedSentence: 'Use passive voice here.',
        suggestedExercises: ['Growth was fostered by policies.'],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: EvaluationResultCard(evaluation: evaluation)),
        ),
      );

      expect(find.text('Needs Improvement'), findsOneWidget);
      expect(find.text('Minor grammar issues detected.'), findsOneWidget);
      expect(find.text('Corrections:'), findsOneWidget);
      expect(find.text('Use passive voice here.'), findsOneWidget);
      expect(find.text('Model Expressions:'), findsOneWidget);
      expect(find.text('Growth was fostered by policies.'), findsOneWidget);
    });

    test(
      'Sentence Builder provider uses the API verdict for each submission',
      () async {
        final client = _SentenceApiClient();
        final repository = GrammarRepositoryImpl(
          remoteDataSource: GrammarRemoteDataSourceImpl(client: client),
        );
        final provider = SentenceBuilderProvider(
          initialWord: 'Foster',
          initialPrompt: 'Include a subordinate clause or use passive voice.',
          evaluateGrammar: EvaluateGrammar(repository: repository),
        );
        addTearDown(provider.dispose);

        final first = await provider.submitSentence('fuh');
        expect(first?.isCorrect, isFalse);
        expect(
          first?.feedback,
          'Write a complete academic sentence using “Foster”.',
        );
        expect(first?.corrections, ['Add a subject and a verb.']);

        final second = await provider.submitSentence(
          'Growth was fostered by the new policy.',
        );
        expect(second?.isCorrect, isTrue);
        expect(second?.corrections, isEmpty);
        expect(second?.modelExpressions, [
          'Innovation was fostered through public investment.',
        ]);
        expect(provider.evaluation, same(second));
        expect(client.submissions, [
          'fuh',
          'Growth was fostered by the new policy.',
        ]);
      },
    );
  });
}
