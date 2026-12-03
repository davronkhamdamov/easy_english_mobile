import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../../text_lab/domain/entities/ielts_test_models.dart';

/// Loads reading tests created in the admin Practice Content library.
class IeltsPracticeTestRemoteDataSource {
  final ApiClient _client;

  IeltsPracticeTestRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  Future<List<IeltsArticleTestData>> fetchReadingTests() async {
    final response = await _client.get(
      '/api/v1/practice/content?module=reading',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load practice tests: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    final items = decoded is Map && decoded['items'] is List
        ? decoded['items'] as List<dynamic>
        : decoded is List
        ? decoded
        : const <dynamic>[];

    return items
        .whereType<Map>()
        .map((item) => _fromJson(Map<String, dynamic>.from(item)))
        .where(
          (test) =>
              test.markdownContent.isNotEmpty && test.questions.isNotEmpty,
        )
        .toList();
  }

  IeltsArticleTestData _fromJson(Map<String, dynamic> json) {
    final questions = (json['questions'] as List? ?? const <dynamic>[])
        .whereType<Map>()
        .map(
          (question) => _questionFromJson(Map<String, dynamic>.from(question)),
        )
        .toList();
    final prompt = '${json['question_prompt'] ?? ''}';

    final minutes = json['duration_mins'];
    final duration = minutes is num
        ? minutes.toInt()
        : int.tryParse('$minutes') ?? 20;
    final difficulty = '${json['difficulty'] ?? ''}'.replaceAll('_', ' ');

    return IeltsArticleTestData(
      id: '${json['id']}',
      title: '${json['title'] ?? 'Practice test'}',
      subtitle: prompt,
      category: '${json['task_type'] ?? json['test_name'] ?? 'Reading'}',
      cefrLevel: difficulty.isEmpty ? 'Academic' : difficulty,
      readTime: '$duration min read',
      recommendedMinutes: duration,
      markdownContent: '${json['passage_text'] ?? ''}',
      questions: questions,
    );
  }

  IeltsTestQuestion _questionFromJson(Map<String, dynamic> json) {
    final type = _questionType(
      '${json['type'] ?? json['question_type'] ?? ''}',
    );
    final options = (json['options'] as List? ?? const <dynamic>[])
        .map((option) => '$option')
        .toList();
    final answer = json['correct_answer'] ?? json['correctAnswer'] ?? '';

    return IeltsTestQuestion(
      id: '${json['id'] ?? json['order_index'] ?? 'question'}',
      questionNumber: '${json['order_index'] ?? json['question_number'] ?? ''}',
      type: type,
      prompt: '${json['prompt'] ?? ''}',
      questionText: '${json['prompt'] ?? json['question'] ?? ''}',
      options: options,
      correctAnswer: answer,
      explanation: '${json['explanation'] ?? ''}',
    );
  }

  IeltsQuestionType _questionType(String value) {
    switch (value.toLowerCase()) {
      case 'true_false_not_given':
        return IeltsQuestionType.trueFalseNotGiven;
      case 'yes_no_not_given':
        return IeltsQuestionType.yesNoNotGiven;
      case 'gap_fill':
      case 'fill_in_the_blank':
        return IeltsQuestionType.fillInTheBlank;
      case 'matching':
      case 'matching_headings':
        return IeltsQuestionType.matchingHeadings;
      case 'multiple_choice_multi':
        return IeltsQuestionType.multipleChoiceMulti;
      default:
        return IeltsQuestionType.multipleChoiceSingle;
    }
  }
}
