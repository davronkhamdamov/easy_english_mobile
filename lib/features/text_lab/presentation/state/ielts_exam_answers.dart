import 'package:flutter/widgets.dart';

import '../../domain/entities/ielts_test_models.dart';
import '../../domain/ielts_test_score.dart';

/// Keeps an attempt's selections and text fields together across exam pages.
class IeltsExamAnswers {
  IeltsExamAnswers(this._questions);

  final List<IeltsTestQuestion> _questions;

  // Strings for single choices and text, sets for multi-choice, and maps for matching.
  final Map<String, Object?> values = {};
  final Map<String, TextEditingController> textControllers = {};

  void reset() {
    values.clear();
    _clearTextControllers();

    for (final question in _questions) {
      switch (question.type) {
        case IeltsQuestionType.fillInTheBlank:
        case IeltsQuestionType.shortAnswer:
          textControllers[question.id] = TextEditingController();
        case IeltsQuestionType.matchingHeadings:
        case IeltsQuestionType.matchingFeatures:
          values[question.id] = <String, String>{};
        case IeltsQuestionType.multipleChoiceMulti:
          values[question.id] = <String>{};
        default:
          break;
      }
    }
  }

  void dispose() => _clearTextControllers();

  void _clearTextControllers() {
    for (final controller in textControllers.values) {
      controller.dispose();
    }
    textControllers.clear();
  }

  void recordAnswer(String questionId, String answer) {
    values[questionId] = answer;
  }

  /// Returns false when adding another option would exceed the pick limit.
  bool toggleChoice(String questionId, String option, int maxPicks) {
    final selected = Set<String>.from((values[questionId] as Set?) ?? {});
    var changed = true;
    if (!selected.remove(option)) {
      if (selected.length < maxPicks) {
        selected.add(option);
      } else {
        changed = false;
      }
    }
    values[questionId] = selected;
    return changed;
  }

  void recordMatch(String questionId, String item, String option) {
    final selections = Map<String, String>.from(
      (values[questionId] as Map?) ?? {},
    );
    selections[item] = option;
    values[questionId] = selections;
  }

  /// Counts a section as answered as soon as it has any answer.
  int get answeredCount => _questions.where((question) {
    final id = question.id;
    final answer = values[id];
    return switch (question.type) {
      IeltsQuestionType.matchingHeadings ||
      IeltsQuestionType.matchingFeatures =>
        (answer as Map?)?.isNotEmpty ?? false,
      IeltsQuestionType.multipleChoiceMulti =>
        (answer as Set?)?.isNotEmpty ?? false,
      IeltsQuestionType.fillInTheBlank || IeltsQuestionType.shortAnswer =>
        textControllers[id]?.text.trim().isNotEmpty ?? false,
      _ => answer != null,
    };
  }).length;

  IeltsTestScore score() {
    return IeltsTestScore.fromAnswers(_questions, {
      for (final entry in textControllers.entries) entry.key: entry.value.text,
      ...values,
    });
  }

  /// The server submission callback takes strings keyed by question ID.
  Map<String, String> toSubmission() {
    final answers = <String, String>{};
    for (final question in _questions) {
      final id = question.id;
      final value = textControllers[id]?.text ?? values[id];
      answers[id] = value?.toString().trim() ?? '';
    }
    return answers;
  }
}
