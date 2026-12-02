/// Quality rating choices for SM-2 spaced repetition review.
enum ReviewRating {
  again, // Rating 1: Complete blackout, 1 day interval
  hard, // Rating 3: Correct response with difficulty
  good, // Rating 4: Correct response after hesitating
  easy, // Rating 5: Perfect recall without hesitation
}

extension ReviewRatingExtension on ReviewRating {
  /// Maps rating enum to SM-2 quality score (0 to 5).
  int get qualityScore {
    switch (this) {
      case ReviewRating.again:
        return 1;
      case ReviewRating.hard:
        return 3;
      case ReviewRating.good:
        return 4;
      case ReviewRating.easy:
        return 5;
    }
  }

  /// Human-readable rating button label.
  String get label {
    switch (this) {
      case ReviewRating.again:
        return 'Again';
      case ReviewRating.hard:
        return 'Hard';
      case ReviewRating.good:
        return 'Good';
      case ReviewRating.easy:
        return 'Easy';
    }
  }

  /// Baseline for a new card; review buttons calculate the actual interval.
  String get intervalLabel {
    switch (this) {
      case ReviewRating.again:
        return '1d';
      case ReviewRating.hard:
        return '1d';
      case ReviewRating.good:
        return '1d';
      case ReviewRating.easy:
        return '4d';
    }
  }

  /// Full button label combining text and interval e.g. "Again (1d)".
  String get fullButtonLabel => '$label ($intervalLabel)';

  /// Default baseline interval in days for first successful repetition.
  int get defaultIntervalDays {
    switch (this) {
      case ReviewRating.again:
        return 1;
      case ReviewRating.hard:
        return 1;
      case ReviewRating.good:
        return 1;
      case ReviewRating.easy:
        return 4;
    }
  }
}
