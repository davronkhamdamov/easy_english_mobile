import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../../mock_exam/domain/entities/exam_enums.dart';
import '../../../speaking/domain/entities/speaking_prompt.dart';
import '../../../text_lab/domain/entities/ielts_test_models.dart';
import '../../../writing/domain/entities/writing_prompt.dart';
import '../../domain/entities/ielts_practice_test.dart';

class IeltsPracticeTestRemoteDataSource {
  final ApiClient _client;

  IeltsPracticeTestRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  Future<List<IeltsPracticeTest>> fetchTests() async {
    final response = await _client.get('/api/v1/practice/content');
    if (response.statusCode != 200) {
      throw Exception('Failed to load practice tests: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    final items = (decoded is Map ? decoded['items'] : decoded) as List;
    final groups =
        <
          ({ExamType type, String? name, String? itemId}),
          List<Map<String, dynamic>>
        >{};
    for (final item in items.whereType<Map<String, dynamic>>()) {
      if (!const {
        'reading',
        'listening',
        'writing',
        'speaking',
      }.contains(item['module'])) {
        continue;
      }
      final examType = ExamType.fromString(
        _text(item['exam_type'] ?? item['examType']).replaceAll('-', '_'),
      );
      final name = _text(item['test_name'] ?? item['testName']);
      final number = _text(item['test_number'] ?? item['testNumber']);
      final testName = name.isNotEmpty
          ? name
          : number.isNotEmpty
          ? 'Practice Test $number'
          : null;
      final key = (
        type: examType,
        name: testName,
        itemId: testName == null ? _text(item['id']) : null,
      );
      groups.putIfAbsent(key, () => []).add(item);
    }

    final tests = <IeltsPracticeTest>[];
    for (final group in groups.entries) {
      final reading = <IeltsArticleTestData>[];
      final listening = <ListeningExercise>[];
      final writing = <WritingPrompt>[];
      final speaking = <SpeakingPrompt>[];
      for (final item in group.value) {
        final prompt = _text(item['question_prompt'] ?? item['questionPrompt']);
        switch (item['module']) {
          case 'reading':
            final passage = _text(item['passage_text'] ?? item['passageText']);
            final exercise = _articleTest(
              item,
              prompt: prompt,
              content: passage,
            );
            if (passage.isNotEmpty && exercise.questions.isNotEmpty) {
              reading.add(exercise);
            }
          case 'listening':
            final audioUrl = _text(item['audio_url'] ?? item['audioUrl']);
            final imageUrl = _text(item['image_url'] ?? item['imageUrl']);
            final instructions = prompt.isEmpty
                ? 'Listen and answer the questions.'
                : prompt;
            final exercise = _articleTest(
              item,
              prompt: prompt,
              content: imageUrl.isEmpty
                  ? instructions
                  : '$instructions\n\n![Listening task figure](<$imageUrl>)',
              defaultMinutes: 10,
            );
            if (audioUrl.isNotEmpty && exercise.questions.isNotEmpty) {
              listening.add((test: exercise, audioUrl: audioUrl));
            }
          case 'writing':
            if (prompt.isNotEmpty) writing.add(_writingPrompt(item, prompt));
          case 'speaking':
            if (prompt.isNotEmpty) speaking.add(_speakingPrompt(item, prompt));
        }
      }

      if (reading.isEmpty &&
          listening.isEmpty &&
          writing.isEmpty &&
          speaking.isEmpty) {
        continue;
      }
      final key = group.key;
      final first = group.value.first;
      final standaloneReading = key.name == null && reading.isNotEmpty
          ? reading.single
          : null;
      tests.add(
        IeltsPracticeTest(
          id: key.name == null
              ? 'item:${key.itemId}'
              : '${key.type.name}:${key.name}',
          title: key.name ?? _title(first),
          category: standaloneReading?.category ?? key.type.displayName,
          description: standaloneReading?.subtitle ?? '',
          reading: reading,
          listening: listening,
          writing: writing,
          speaking: speaking,
        ),
      );
    }
    return tests;
  }

  IeltsArticleTestData _articleTest(
    Map<String, dynamic> item, {
    required String prompt,
    required String content,
    int defaultMinutes = 20,
  }) {
    final minutes =
        _positiveInt(item['duration_mins'] ?? item['durationMins']) ??
        defaultMinutes;
    final questions = (item['questions'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .indexed
        .map((entry) => _questionFromJson(entry.$2, entry.$1 + 1))
        .toList();

    return IeltsArticleTestData(
      id: _text(item['id']),
      title: _title(item),
      subtitle: prompt,
      category: _text(item['task_type'] ?? item['test_name'] ?? 'Reading'),
      cefrLevel: _text(item['difficulty']).replaceAll('_', ' '),
      readTime: '$minutes min',
      recommendedMinutes: minutes,
      markdownContent: content,
      questions: questions,
    );
  }

  WritingPrompt _writingPrompt(Map<String, dynamic> item, String prompt) {
    final part = _text(item['part'] ?? item['part_number']);
    final task = _text(item['task_type'] ?? item['taskType']);
    final isTaskOne =
        const {'1', 'task_1', 'task1', 'task_1_general'}.contains(part) ||
        const {
          'task_1',
          'task1',
          'letter',
          'line_graph',
          'bar_chart',
          'pie_chart',
          'table',
          'map',
          'process_diagram',
        }.contains(task);
    return WritingPrompt(
      id: _text(item['id']),
      taskType: isTaskOne ? 'task1' : 'task2',
      topic: _title(item),
      title: _title(item),
      promptText: prompt,
      minWordCount:
          _positiveInt(item['word_count'] ?? item['wordCount']) ??
          (isTaskOne ? 150 : 250),
      difficulty: _text(item['difficulty']),
      imageUrl: _text(item['image_url'] ?? item['imageUrl']),
    );
  }

  SpeakingPrompt _speakingPrompt(Map<String, dynamic> item, String prompt) {
    final points = _strings(item['cue_card_points'] ?? item['cueCardPoints']);
    final part = _text(
      item['part'] ?? item['part_number'],
    ).replaceFirst('part_', '');
    final partNumber = int.tryParse(part) ?? (points.isNotEmpty ? 2 : 1);
    return SpeakingPrompt(
      id: _text(item['id']),
      part: partNumber.clamp(1, 3),
      topic: _title(item),
      title: prompt,
      cueCardPoints: points,
      prepTimeSeconds:
          _positiveInt(item['prep_time_seconds'] ?? item['prepTimeSeconds']) ??
          (partNumber == 2 ? 60 : 0),
      speakTimeSeconds:
          _positiveInt(
            item['speak_time_seconds'] ?? item['speakTimeSeconds'],
          ) ??
          120,
    );
  }

  IeltsTestQuestion _questionFromJson(Map<String, dynamic> json, int index) {
    final options = _strings(json['options']);
    final type = _questionType(
      _text(json['type'] ?? json['question_type']),
      options.isNotEmpty,
    );
    final answer = json['correct_answer'] ?? json['correctAnswer'];
    final isChoice =
        type == IeltsQuestionType.multipleChoiceSingle ||
        type == IeltsQuestionType.multipleChoiceMulti;
    final optionLabels = [
      for (final (index, option) in options.indexed)
        (_choicePrefix.firstMatch(option)?.group(1) ??
                String.fromCharCode('A'.codeUnitAt(0) + index))
            .toUpperCase(),
    ];
    String choiceAnswer(Object? answer) {
      final value = _text(answer);
      final optionIndex = options.indexWhere(
        (option) =>
            option.toLowerCase() == value.toLowerCase() ||
            option.replaceFirst(_choicePrefix, '').trim().toLowerCase() ==
                value.toLowerCase(),
      );
      if (optionIndex >= 0) return optionLabels[optionIndex];
      return (_choicePrefix.firstMatch(value)?.group(1) ?? value).toUpperCase();
    }

    final questionText = json['question'] ?? json['question_text'];
    return IeltsTestQuestion(
      id: _text(
        json['id'] ?? json['order_index'] ?? json['orderIndex'] ?? index,
      ),
      questionNumber: _text(
        json['order_index'] ??
            json['orderIndex'] ??
            json['question_number'] ??
            index,
      ),
      type: type,
      prompt: _text(
        json['instruction'] ?? (questionText == null ? null : json['prompt']),
      ),
      questionText: _text(questionText ?? json['prompt']),
      options: isChoice
          ? [
              for (final (index, option) in options.indexed)
                '${optionLabels[index]}: ${option.replaceFirst(_choicePrefix, '').trim()}',
            ]
          : options,
      correctAnswer: switch (type) {
        IeltsQuestionType.multipleChoiceSingle => choiceAnswer(answer),
        IeltsQuestionType.multipleChoiceMulti => [
          for (final value
              in (answer is List ? answer : _text(answer).split(',')))
            if (_text(value).isNotEmpty) choiceAnswer(value),
        ],
        _ => _text(answer),
      },
      acceptableAnswers: _strings(json['acceptable_answers']),
      maxWords: _positiveInt(json['max_words']),
      explanation: _text(json['explanation']),
    );
  }

  IeltsQuestionType _questionType(String value, bool hasOptions) {
    return switch (value.toLowerCase()) {
      'true_false_not_given' => IeltsQuestionType.trueFalseNotGiven,
      'yes_no_not_given' => IeltsQuestionType.yesNoNotGiven,
      'gap_fill' || 'fill_in_the_blank' => IeltsQuestionType.fillInTheBlank,
      'short_answer' => IeltsQuestionType.shortAnswer,
      'multiple_choice_multi' => IeltsQuestionType.multipleChoiceMulti,
      _ =>
        hasOptions
            ? IeltsQuestionType.multipleChoiceSingle
            : IeltsQuestionType.fillInTheBlank,
    };
  }

  static final _choicePrefix = RegExp(r'^([A-Za-z])[:.)]\s*');

  String _text(Object? value) => value?.toString().trim() ?? '';

  String _title(Map<String, dynamic> item) =>
      _text(item['title'] ?? 'Practice exercise');

  List<String> _strings(Object? values) => values is List
      ? values.map(_text).where((value) => value.isNotEmpty).toList()
      : [];

  int? _positiveInt(Object? value) {
    final number = value is num ? value.toInt() : int.tryParse(_text(value));
    return number != null && number > 0 ? number : null;
  }
}
