class PracticeHistoryEntry {
  const PracticeHistoryEntry({
    required this.id,
    required this.savedAt,
    required this.words,
    required this.usages,
  });

  final String id;
  final DateTime savedAt;
  final List<String> words;
  final List<PracticeHistoryUsage> usages;
}

class PracticeHistoryUsage {
  const PracticeHistoryUsage({
    required this.word,
    required this.sentence,
    required this.isCorrect,
    required this.correction,
    required this.explanation,
  });

  final String word;
  final String sentence;
  final bool isCorrect;
  final String correction;
  final String explanation;
}

class PracticeHistoryPage {
  const PracticeHistoryPage({
    required this.count,
    required this.entries,
    this.progressPercent,
    this.status,
  });

  factory PracticeHistoryPage.fromJson(Map<String, dynamic> data) {
    return PracticeHistoryPage(
      count: data['count'] as int,
      progressPercent: data['progress_percent'] as int?,
      status: data['status'] as String?,
      entries: [
        for (final row
            in (data['results'] as List).cast<Map<String, dynamic>>())
          PracticeHistoryEntry(
            id: row['session_id'] as String,
            savedAt: DateTime.parse(row['imported_at'] as String).toLocal(),
            words: (row['words'] as List).cast<String>(),
            usages: [
              for (final item
                  in (row['items'] as List).cast<Map<String, dynamic>>())
                for (final usage
                    in (item['usages'] as List).cast<Map<String, dynamic>>())
                  PracticeHistoryUsage(
                    word: item['label'] as String,
                    sentence: usage['original_text'] as String,
                    isCorrect: usage['is_correct'] as bool,
                    correction: usage['corrected_text'] as String? ?? '',
                    explanation: usage['explanation'] as String? ?? '',
                  ),
            ],
          ),
      ],
    );
  }

  final int count;
  final List<PracticeHistoryEntry> entries;
  final int? progressPercent;
  final String? status;
}
