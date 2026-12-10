import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../../practice/domain/entities/practice_history.dart';

class GrammarPracticeRemoteDataSource {
  final ApiClient _client;

  GrammarPracticeRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  Future<PracticeHistoryPage> fetchHistory(String lessonId, int offset) async {
    final response = await _client.get(
      '/api/v1/chatgpt-practice/grammar/${Uri.encodeComponent(lessonId)}/history/?offset=$offset',
    );
    if (response.statusCode != 200) {
      throw StateError('Could not load grammar history.');
    }
    return PracticeHistoryPage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> submitKnowledgeCheck(
    String topicId,
    Map<String, String> answers, {
    String? idempotencyKey,
  }) async {
    final response = await _client.post(
      '/api/v1/grammar/exercise/submit/',
      {'topic_id': topicId, 'answers': answers},
      idempotencyKey: idempotencyKey,
    );
    if (response.statusCode != 200) {
      throw StateError('Could not save the knowledge check.');
    }
  }

  Future<String> createLaunchPrompt(String lessonId) async {
    final response = await _client.post('/api/v1/chatgpt-practice/sessions/', {
      'grammar_ids': [lessonId],
      'delivery': 'plugin',
    });
    if (response.statusCode != 201) {
      throw StateError(
        'Practice session creation failed: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body);
    final prompt = data is Map ? data['launch_prompt'] : null;
    if (prompt is! String || prompt.trim().isEmpty) {
      throw const FormatException('Practice launch prompt is missing.');
    }
    return prompt;
  }
}
