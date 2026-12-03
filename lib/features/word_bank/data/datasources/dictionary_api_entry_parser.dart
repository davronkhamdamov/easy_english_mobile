import '../../domain/entities/word_definition_entry.dart';

/// Maps Free Dictionary API entries to the learner dictionary's sense format.
WordDefinitionEntry? parseDictionaryApiEntry(
  Object? decoded, {
  required String clean,
  required String raw,
}) {
  if (decoded is! List || decoded.isEmpty) return null;

  final List<WordSense> parsedSenses = [];
  final Set<String> posSet = {};
  String ukPhonetic = '';
  String? ukAudioUrl;
  String usPhonetic = '';
  String? usAudioUrl;

  for (final entry in decoded) {
    if (entry is! Map<String, dynamic>) continue;

    final phonetics = entry['phonetics'];
    if (phonetics is List) {
      for (final phonetic in phonetics.whereType<Map<String, dynamic>>()) {
        final text = phonetic['text']?.toString() ?? '';
        final audio = phonetic['audio']?.toString() ?? '';
        final resolvedAudio = audio.isNotEmpty
            ? (audio.startsWith('http') ? audio : 'https:$audio')
            : null;

        if (audio.contains('-uk') || audio.contains('/uk/')) {
          if (ukPhonetic.isEmpty && text.isNotEmpty) ukPhonetic = text;
          ukAudioUrl ??= resolvedAudio;
        } else if (audio.contains('-us') || audio.contains('/us/')) {
          if (usPhonetic.isEmpty && text.isNotEmpty) usPhonetic = text;
          usAudioUrl ??= resolvedAudio;
        } else {
          if (ukPhonetic.isEmpty && text.isNotEmpty) ukPhonetic = text;
          if (usPhonetic.isEmpty && text.isNotEmpty) usPhonetic = text;
          ukAudioUrl ??= resolvedAudio;
          usAudioUrl ??= resolvedAudio;
        }
      }
    }

    final meanings = entry['meanings'];
    if (meanings is! List) continue;
    for (final meaning in meanings.whereType<Map<String, dynamic>>()) {
      final partOfSpeech = meaning['partOfSpeech']?.toString() ?? 'noun';
      posSet.add(partOfSpeech);

      final definitions = meaning['definitions'];
      if (definitions is! List) continue;
      // Use the original index even when a row is a heading or is incomplete.
      for (var index = 0; index < definitions.length; index++) {
        final row = definitions[index];
        if (row is! Map<String, dynamic>) continue;
        final sense = _parseSense(row, clean, partOfSpeech, index);
        if (sense != null) parsedSenses.add(sense);
      }
    }
  }

  if (parsedSenses.isEmpty) return null;

  ukPhonetic = ukPhonetic.isNotEmpty ? ukPhonetic : '/$clean/';
  usPhonetic = usPhonetic.isNotEmpty ? usPhonetic : '/$clean/';
  ukAudioUrl ??=
      'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(clean)}&type=1';
  usAudioUrl ??=
      'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(clean)}&type=2';

  final primaryPos = posSet.isNotEmpty ? posSet.first : 'noun';

  return WordDefinitionEntry(
    word: raw.trim(),
    partOfSpeech: primaryPos,
    allPartsOfSpeech: posSet.toList(),
    ukPhonetic: ukPhonetic,
    ukAudioUrl: ukAudioUrl,
    usPhonetic: usPhonetic,
    usAudioUrl: usAudioUrl,
    senses: parsedSenses,
    collocations: [],
    isSaved: false,
  );
}

WordSense? _parseSense(
  Map<String, dynamic> row,
  String word,
  String partOfSpeech,
  int index,
) {
  var definition = row['definition']?.toString().trim() ?? '';
  if (definition.isEmpty || definition.startsWith('(heading)')) return null;

  var guideWord = '';
  if (definition.startsWith('(') && definition.contains(')')) {
    final closingParenthesis = definition.indexOf(')');
    final qualifier = definition.substring(1, closingParenthesis).trim();
    if (qualifier.length < 25) {
      guideWord = qualifier.toUpperCase();
      definition = definition.substring(closingParenthesis + 1).trim();
    }
  }
  if (guideWord.isEmpty) {
    guideWord = _inferGuideWord(definition, index, partOfSpeech);
  }

  final exampleText = row['example']?.toString().trim();
  final examples = <WordSenseExample>[
    if (exampleText != null && exampleText.isNotEmpty)
      WordSenseExample(
        pattern: _examplePattern(word, exampleText),
        sentence: exampleText,
        audioUrl:
            'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(exampleText)}&type=1',
      ),
  ];

  final synonyms = row['synonyms'];
  final parsedSynonyms = synonyms is List
      ? synonyms
            .map((synonym) => synonym.toString().trim())
            .where(
              (synonym) => synonym.isNotEmpty && synonym.toLowerCase() != word,
            )
            .take(4)
            .toList()
      : <String>[];

  return WordSense(
    id: '${word}_${partOfSpeech}_$index',
    word: word,
    partOfSpeech: partOfSpeech,
    guideWord: guideWord,
    cefrLevel: _inferCefrLevel(index),
    grammaticalCode: _inferGrammarCode(partOfSpeech, definition),
    definition: definition,
    examples: examples,
    synonyms: parsedSynonyms,
    collocations: const [],
  );
}

String _inferGuideWord(String def, int index, String pos) {
  final words = def.split(RegExp(r'\s+'));
  if (words.isNotEmpty && words.first.length > 3) {
    return words.first.replaceAll(RegExp(r'[^a-zA-Z]'), '').toUpperCase();
  }
  return pos == 'verb' ? 'ACTION ${index + 1}' : 'MEANING ${index + 1}';
}

String _inferGrammarCode(String pos, String def) {
  if (pos == 'noun') {
    if (def.contains('substance') ||
        def.contains('quality') ||
        def.contains('material') ||
        def.contains('effort')) {
      return '[ U ]';
    }
    return '[ C ]';
  } else if (pos == 'verb') {
    return '[ I or T ]';
  } else if (pos == 'adjective') {
    return '[ adj ]';
  }
  return '';
}

String _inferCefrLevel(int index) {
  if (index == 0) return 'A1';
  if (index == 1) return 'A2';
  if (index == 2) return 'B1';
  if (index == 3) return 'B2';
  return 'C1';
}

String _examplePattern(String word, String sentence) {
  final lower = sentence.toLowerCase();
  final collocations = [
    'hard $word',
    'do $word',
    'at $word',
    'to $word',
    '$word by',
    '$word on',
    '$word in',
    '$word with',
    '$word out',
  ];
  for (final col in collocations) {
    if (lower.contains(col)) {
      return col;
    }
  }
  return '';
}
