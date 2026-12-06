import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../../grammar/domain/entities/grammar_evaluation.dart';
import '../../../practice/domain/entities/practice_history.dart';
import '../../domain/entities/sentence_builder_prompt.dart';

class SentenceBuilderRemoteDataSource {
  SentenceBuilderRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<PracticeHistoryPage> fetchHistory(int offset) async {
    final response = await _client.get(
      '/api/v1/chatgpt-practice/sentence-builder/sessions/?offset=$offset',
    );
    if (response.statusCode != 200) {
      throw StateError('Could not load Sentence Builder history.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return PracticeHistoryPage.fromJson(data);
  }

  Future<SentenceBuilderPrompt?> fetchPrompt({String? afterWordId}) async {
    final path = Uri(
      path: '/api/v1/sentence-builder/prompt/',
      queryParameters: afterWordId == null
          ? null
          : {'after_word_id': afterWordId},
    );
    final response = await _client.get(path.toString());
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw StateError('Sentence Builder prompt request failed.');
    }
    final data = jsonDecode(response.body);
    return SentenceBuilderPrompt(
      wordId: _requiredText(data, 'word_id'),
      word: _requiredText(data, 'target_word'),
      instructions: _requiredText(data, 'prompt_instructions'),
    );
  }

  Future<String> createLaunchPrompt(
    String wordId, {
    List<String> selectedWords = const [],
  }) async {
    final response = await _client.post(
      '/api/v1/chatgpt-practice/sentence-builder/sessions/',
      selectedWords.isEmpty
          ? {'word_id': wordId}
          : {'selected_words': selectedWords},
    );
    if (response.statusCode != 201) {
      throw StateError('Sentence Builder session creation failed.');
    }
    return _requiredText(jsonDecode(response.body), 'launch_prompt');
  }

  Future<({GrammarEvaluation evaluation, List<String> words})>
  checkFreeSentence(String sentence) async {
    final response = await _client.post(
      '/api/v1/sentence-builder/free-check/',
      {'sentence': sentence},
    );
    if (response.statusCode != 200) {
      throw StateError('Free sentence check failed.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (
      evaluation: GrammarEvaluation.fromJson(
        data['evaluation'] as Map<String, dynamic>,
      ),
      words: (data['word_bank_matches'] as List)
          .map((match) => _requiredText(match, 'word'))
          .toList(),
    );
  }

  String _requiredText(Object? data, String key) {
    final value = data is Map ? data[key] : null;
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Missing Sentence Builder field: $key');
    }
    return value;
  }
}
