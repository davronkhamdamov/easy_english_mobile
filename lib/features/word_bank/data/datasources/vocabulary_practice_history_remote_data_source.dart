import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../../practice/domain/entities/practice_history.dart';

class VocabularyPracticeHistoryRemoteDataSource {
  VocabularyPracticeHistoryRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PracticeHistoryPage> fetchHistory(String wordId, int offset) async {
    final response = await _client.get(
      '/api/v1/chatgpt-practice/vocabulary/${Uri.encodeComponent(wordId)}/history/?offset=$offset',
    );
    if (response.statusCode != 200) {
      throw StateError('Could not load ChatGPT sentences for this word.');
    }
    return PracticeHistoryPage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
