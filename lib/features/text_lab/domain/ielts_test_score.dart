import 'entities/ielts_test_models.dart';

/// Local scoring for the Reading and Listening exam screen.
class IeltsTestScore {
  const IeltsTestScore._(this.points, this.possiblePoints);

  final int points;
  final int possiblePoints;

  int get accuracyPercent => (_ratio * 100).toInt();

  double get _ratio => possiblePoints > 0 ? points / possiblePoints : 0.0;

  double get band {
    return switch (_ratio) {
      >= 0.92 => 9.0,
      >= 0.84 => 8.5,
      >= 0.76 => 8.0,
      >= 0.68 => 7.5,
      >= 0.60 => 7.0,
      >= 0.52 => 6.5,
      >= 0.44 => 6.0,
      >= 0.36 => 5.5,
      _ => 5.0,
    };
  }

  /// Awards one point per correct option or item in grouped questions.
  factory IeltsTestScore.fromAnswers(
    List<IeltsTestQuestion> questions,
    Map<String, Object?> answers,
  ) {
    int points = 0;
    int total = 0;

    for (final question in questions) {
      switch (question.type) {
        case IeltsQuestionType.multipleChoiceSingle:
        case IeltsQuestionType.trueFalseNotGiven:
        case IeltsQuestionType.yesNoNotGiven:
          total += 1;
          final selectedAnswer = (answers[question.id] as String?)
              ?.trim()
              .toUpperCase();
          final correctAnswer = (question.correctAnswer as String)
              .trim()
              .toUpperCase();
          if (selectedAnswer == correctAnswer) points += 1;
          break;

        case IeltsQuestionType.multipleChoiceMulti:
          final expected = Set<String>.from(question.correctAnswer as List);
          total += expected.length;
          final selectedOptions = Set<String>.from(
            (answers[question.id] as Set?) ?? {},
          );
          for (final option in selectedOptions) {
            if (expected.contains(option)) points += 1;
          }
          break;

        case IeltsQuestionType.fillInTheBlank:
        case IeltsQuestionType.shortAnswer:
          total += 1;
          final normalizedAnswer = ((answers[question.id] as String?) ?? '')
              .trim()
              .toLowerCase()
              .replaceAll(RegExp(r'\s+'), ' ');
          final acceptedAnswers = [
            (question.correctAnswer as String).trim().toLowerCase(),
            ...question.acceptableAnswers.map((a) => a.trim().toLowerCase()),
          ];
          if (acceptedAnswers.contains(normalizedAnswer)) {
            points += 1;
          }
          break;

        case IeltsQuestionType.matchingHeadings:
          final items = question.headingMatchItems ?? [];
          total += items.length;
          final selections = Map<String, String>.from(
            (answers[question.id] as Map?) ?? {},
          );
          for (final item in items) {
            if (selections[item.paragraphId] == item.correctHeadingId) {
              points += 1;
            }
          }
          break;

        case IeltsQuestionType.matchingFeatures:
          final items = question.featureMatchItems ?? [];
          total += items.length;
          final selections = Map<String, String>.from(
            (answers[question.id] as Map?) ?? {},
          );
          for (final item in items) {
            if (selections[item.statement] == item.correctOptionKey) {
              points += 1;
            }
          }
          break;
      }
    }
    return IeltsTestScore._(points, total);
  }
}
