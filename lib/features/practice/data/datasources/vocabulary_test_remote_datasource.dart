import 'dart:convert';

import 'package:markdown/markdown.dart' as md;

import '../../../../core/network/api_client.dart';
import '../../domain/entities/polysemy_vocab_item.dart';
import '../../domain/entities/vocabulary_test_category.dart';

class VocabularyTestRemoteDataSource {
  static const _path = '/api/v1/vocabulary/tests/';
  final ApiClient _client;

  VocabularyTestRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  Future<List<VocabularyTestCategory>> fetchCategories(String lessonId) async {
    final response = await _client.get(
      '$_path?lesson_id=${Uri.encodeQueryComponent(lessonId)}',
    );
    if (response.statusCode != 200) {
      throw StateError(
        'Could not load vocabulary tests: ${response.statusCode}',
      );
    }
    final categories = jsonDecode(response.body) as List<dynamic>;
    return categories.map((json) {
      final category = json as Map<String, dynamic>;
      return VocabularyTestCategory(
        id: category['id'] as String,
        title: category['title'] as String,
        description: category['description'] as String,
        wordCount: category['word_count'] as int,
      );
    }).toList();
  }

  Future<List<PolysemyVocabItem>> fetchWords(String categoryId) async {
    final response = await _client.get(
      '$_path${Uri.encodeComponent(categoryId)}/',
    );
    if (response.statusCode != 200) {
      throw StateError(
        'Could not load vocabulary test: ${response.statusCode}',
      );
    }
    final test = jsonDecode(response.body) as Map<String, dynamic>;
    final words = test['words'] as List<dynamic>;
    return words
        .map((json) => _wordFromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> submitAnswers(
    String categoryId,
    Map<String, int> answers,
  ) async {
    final response = await _client.post(
      '$_path${Uri.encodeComponent(categoryId)}/submit/',
      {'answers': answers},
    );
    if (response.statusCode != 204) {
      throw StateError('Could not save vocabulary progress.');
    }
  }

  PolysemyVocabItem _wordFromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final word = json['word'] as String;
    final partOfSpeech = json['part_of_speech'] as String;
    final level = json['cefr_level'] as String;
    final sentence = json['context_sentence'] as String;
    final highlight = json['highlighted_word'] as String;
    final options = List<String>.from(json['options'] as List);
    final answer = json['correct_option_index'] as int;
    return PolysemyVocabItem(
      id: id,
      word: word,
      phonetic: json['phonetic'] as String,
      generalPartOfSpeech: partOfSpeech,
      cefrLevel: level,
      senses: [
        VocabSense(
          definition: options[answer],
          partOfSpeech: partOfSpeech,
          exampleSentence: _plainExample(sentence),
          cefrLevel: level,
          isPrimary: true,
        ),
      ],
      questions: [
        VocabContextQuestion(
          id: id,
          targetWord: word,
          contextSentence: sentence,
          highlightedWord: highlight.isEmpty ? word : highlight,
          options: options,
          correctOptionIndex: answer,
          targetSenseIndex: 0,
          explanation: json['explanation'] as String,
          sourceContextType: 'Vocabulary in Context',
        ),
      ],
    );
  }

  String _plainExample(String sentence) {
    final markdown = sentence.replaceAllMapped(
      RegExp(r'==([^=]+)==|<mark>(.*?)</mark>'),
      (match) => match.group(1) ?? match.group(2)!,
    );
    return md.Document(
      extensionSet: md.ExtensionSet.gitHubFlavored,
      encodeHtml: false,
    ).parse(markdown).map((node) => node.textContent).join('\n');
  }
}
