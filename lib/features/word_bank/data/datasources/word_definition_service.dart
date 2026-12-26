import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../domain/entities/word_definition_entry.dart';
import 'dictionary_api_entry_parser.dart';

/// Service responsible for providing comprehensive, multi-sense dictionary entries.
/// Retrieves live entries from the Open-Source Dictionary API.
class WordDefinitionService {
  static final WordDefinitionService _instance =
      WordDefinitionService._internal();
  factory WordDefinitionService({http.Client? httpClient}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    return _instance;
  }
  WordDefinitionService._internal();

  http.Client? _httpClient;
  http.Client get _client => _httpClient ?? http.Client();

  final Map<String, WordDefinitionEntry> _cache = {};
  int _cacheGeneration = 0;

  void clearCache() {
    _cacheGeneration++;
    _cache.clear();
  }

  /// Retrieves full definition entry for a word.
  Future<WordDefinitionEntry> getDefinition(String rawWord) async {
    final generation = _cacheGeneration;
    final clean = WordLookupDictionaryService.cleanToken(rawWord);
    if (clean.isEmpty) {
      return _buildEmptyEntry(rawWord);
    }

    // 1. Check in-memory cache
    if (_cache.containsKey(clean)) {
      final cached = _cache[clean]!;
      final isSaved = WordLookupDictionaryService().isWordSaved(clean);
      return cached.copyWith(isSaved: isSaved);
    }

    // 2. Dynamic lookup via Open-Source Free Dictionary API
    try {
      final dynamicEntry = await _fetchFromApi(clean, rawWord);
      if (dynamicEntry != null) {
        final isSaved = WordLookupDictionaryService().isWordSaved(clean);
        final resolved = dynamicEntry.copyWith(isSaved: isSaved);
        if (generation == _cacheGeneration) _cache[clean] = resolved;
        return resolved;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('WordDefinitionService API fetch error for "$clean": $e');
      }
    }

    // 3. Fallback structured entry when the external provider has no entry.
    final fallback = _buildFallbackEntry(clean, rawWord);
    if (generation == _cacheGeneration) _cache[clean] = fallback;
    return fallback;
  }

  /// Fetches and parses full multi-sense dictionary entry from API.
  Future<WordDefinitionEntry?> _fetchFromApi(String clean, String raw) async {
    final url = Uri.parse(
      'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(clean)}',
    );
    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;

    return parseDictionaryApiEntry(
      jsonDecode(response.body),
      clean: clean,
      raw: raw,
    );
  }

  WordDefinitionEntry _buildEmptyEntry(String word) {
    return WordDefinitionEntry(
      word: word,
      partOfSpeech: 'noun',
      senses: const [],
      isSaved: false,
    );
  }

  WordDefinitionEntry _buildFallbackEntry(String clean, String raw) {
    return WordDefinitionEntry(
      word: raw,
      partOfSpeech: 'noun',
      allPartsOfSpeech: const ['noun'],
      ukPhonetic: '/$clean/',
      ukAudioUrl:
          'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(clean)}&type=1',
      usPhonetic: '/$clean/',
      usAudioUrl:
          'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(clean)}&type=2',
      senses: [
        WordSense(
          id: '${clean}_1',
          word: clean,
          partOfSpeech: 'noun',
          guideWord: 'GENERAL',
          grammaticalCode: '[ C or U ]',
          definition:
              'A term denoting a core concept or entity in academic and everyday English.',
          examples: [
            WordSenseExample(
              pattern: clean,
              sentence:
                  'Understanding "$clean" enhances vocabulary comprehension and communication.',
            ),
          ],
        ),
      ],
      isSaved: false,
    );
  }
}
