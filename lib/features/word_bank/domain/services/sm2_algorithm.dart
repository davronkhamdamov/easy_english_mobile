import 'review_rating.dart';

/// Calculation output returned after applying SM-2 algorithm to a review rating.
class SM2CalculationResult {
  final int repetitionCount;
  final double easinessFactor;
  final int intervalDays;
  final int masteryLevel;
  final DateTime nextReviewAt;

  const SM2CalculationResult({
    required this.repetitionCount,
    required this.easinessFactor,
    required this.intervalDays,
    required this.masteryLevel,
    required this.nextReviewAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'repetition_count': repetitionCount,
      'easiness_factor': easinessFactor,
      'interval_days': intervalDays,
      'mastery_level': masteryLevel,
      'next_review_at': nextReviewAt.toIso8601String(),
    };
  }
}

/// Implementation of the SuperMemo SM-2 Spaced Repetition Algorithm.
class SM2Algorithm {
  SM2Algorithm._();

  static const double minEasinessFactor = 1.3;

  static SM2CalculationResult calculate({
    required double currentEF,
    required int currentRepetition,
    required int currentInterval,
    required ReviewRating rating,
    int currentMastery = 0,
    DateTime? referenceTime,
  }) {
    final now = referenceTime ?? DateTime.now();
    var newEF = currentEF;
    var newRepetition = currentRepetition;
    var newInterval = currentInterval;
    var masteryLevel = currentMastery;
    switch (rating) {
      case ReviewRating.again:
        newRepetition = 0;
        newInterval = 1;
        masteryLevel = (currentMastery - 1).clamp(0, 5);
        newEF = (currentEF - .2).clamp(minEasinessFactor, double.infinity);
        break;
      case ReviewRating.hard:
        newInterval = (currentInterval * 1.2).floor().clamp(1, 1000000);
        newEF = (currentEF - .15).clamp(minEasinessFactor, double.infinity);
        break;
      case ReviewRating.good:
        newRepetition++;
        masteryLevel = (currentMastery + 1).clamp(0, 5);
        newInterval = newRepetition == 1
            ? 1
            : newRepetition == 2
            ? 6
            : (currentInterval * newEF).floor().clamp(1, 1000000);
        break;
      case ReviewRating.easy:
        newRepetition++;
        masteryLevel = (currentMastery + 2).clamp(0, 5);
        newEF += .15;
        newInterval = (currentInterval * newEF * 1.3).floor().clamp(4, 1000000);
        break;
    }

    final nextReviewAt = now.add(Duration(days: newInterval));

    return SM2CalculationResult(
      repetitionCount: newRepetition,
      easinessFactor: newEF,
      intervalDays: newInterval,
      masteryLevel: masteryLevel,
      nextReviewAt: nextReviewAt,
    );
  }
}
