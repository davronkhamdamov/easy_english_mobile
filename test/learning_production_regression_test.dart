import 'dart:async';

import 'package:easy_english/features/grammar/domain/entities/grammar_evaluation.dart';
import 'package:easy_english/features/grammar/domain/repositories/grammar_repository.dart';
import 'package:easy_english/features/grammar/domain/usecases/evaluate_grammar.dart';
import 'package:easy_english/features/placement_test/domain/entities/placement_question.dart';
import 'package:easy_english/features/placement_test/domain/entities/placement_result.dart';
import 'package:easy_english/features/placement_test/domain/repositories/placement_repository.dart';
import 'package:easy_english/features/placement_test/domain/usecases/fetch_placement_questions.dart';
import 'package:easy_english/features/placement_test/domain/usecases/submit_placement_test.dart';
import 'package:easy_english/features/placement_test/presentation/providers/placement_test_provider.dart';
import 'package:easy_english/features/placement_test/presentation/screens/placement_test_screen.dart';
import 'package:easy_english/features/practice/presentation/screens/vocab_context_quiz_screen.dart';
import 'package:easy_english/features/sentence_builder/presentation/providers/sentence_builder_provider.dart';
import 'package:easy_english/features/word_bank/domain/repositories/word_bank_repository.dart';
import 'package:easy_english/features/word_bank/presentation/providers/word_bank_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const questions = [
  PlacementQuestion(
    id: 'one',
    section: 'grammar',
    questionText: 'Choose a word',
    options: ['A', 'B'],
    correctOptionIndex: 0,
  ),
];
const result = PlacementResult(
  id: 'result',
  estimatedCefrLevel: 'B1',
  estimatedIeltsBand: 5,
  accuracyPercentage: 60,
  sectionScores: {},
  recommendedStartingPoint: 'Grammar',
);

class PlacementFake implements PlacementRepository {
  bool fail = false;
  @override
  Future<List<PlacementQuestion>> fetchPlacementQuestions() async => questions;
  @override
  Future<PlacementResult> submitPlacementTest({
    required Map<String, int> answers,
    required int totalTimeSeconds,
  }) async {
    if (fail) throw Exception('internal host:5432 failed');
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DeferredGrammarFake implements GrammarRepository {
  final completer = Completer<GrammarEvaluation>();
  int calls = 0;
  @override
  Future<GrammarEvaluation> evaluateGrammar({
    required String sentence,
    String? targetWord,
    String? prompt,
  }) {
    calls++;
    return completer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DeleteFailureFake implements WordBankRepository {
  @override
  Future<bool> removeWord(String id) async => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('placement reload clears completed result and answers', () async {
    final repository = PlacementFake();
    final provider = PlacementTestProvider(
      initialQuestions: questions,
      fetchQuestionsUseCase: FetchPlacementQuestionsUseCase(repository),
      submitTestUseCase: SubmitPlacementTestUseCase(repository),
    );
    addTearDown(provider.dispose);
    provider.selectOption(0);
    await provider.submitTest();
    expect(provider.result, isNotNull);
    await provider.loadQuestions();
    expect(provider.result, isNull);
    expect(provider.userAnswers, isEmpty);
    expect(provider.state.elapsedSeconds, 0);
    provider.selectOption(-1);
    provider.selectOption(4);
    expect(provider.userAnswers, isEmpty);
  });

  testWidgets('placement submission failure is visible and preserves answers', (
    tester,
  ) async {
    final repository = PlacementFake()..fail = true;
    final provider = PlacementTestProvider(
      initialQuestions: questions,
      submitTestUseCase: SubmitPlacementTestUseCase(repository),
    );
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      MaterialApp(home: PlacementTestScreen(provider: provider)),
    );
    provider.selectOption(0);
    await provider.submitTest();
    await tester.pump();
    expect(
      find.text(
        'Unable to submit your test. Your answers are saved here. Please try again.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('5432'), findsNothing);
    expect(provider.userAnswers, {'one': 0});
    repository.fail = false;
    await provider.submitTest();
    await tester.pump();
    expect(provider.result, result);
    await tester.pumpWidget(const SizedBox());
  });

  test(
    'sentence request ignores double submit and finishes safely after dispose',
    () async {
      final repository = DeferredGrammarFake();
      final provider = SentenceBuilderProvider(
        evaluateGrammar: EvaluateGrammar(repository: repository),
      );
      final pending = provider.submitSentence('A sentence.');
      expect(await provider.submitSentence('Another sentence.'), isNull);
      expect(repository.calls, 1);
      provider.dispose();
      repository.completer.complete(
        const GrammarEvaluation(
          isCorrect: true,
          explanation: 'Good',
          correctedSentence: 'A sentence.',
        ),
      );
      expect(await pending, isNull);
    },
  );

  test('failed word deletion releases loading state for retry', () async {
    final provider = WordBankProvider(repository: DeleteFailureFake());
    addTearDown(provider.dispose);
    expect(await provider.deleteWord('one'), isFalse);
    expect(provider.state.isSubmitting, isFalse);
    expect(
      provider.state.errorMessage,
      'Unable to delete this word. Please try again.',
    );
    expect(await provider.deleteWord('one'), isFalse);
  });

  testWidgets('empty vocabulary quiz shows recovery message without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VocabContextQuizScreen(title: 'Practice', items: []),
      ),
    );
    expect(
      find.text('No questions available. Please choose another practice.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
