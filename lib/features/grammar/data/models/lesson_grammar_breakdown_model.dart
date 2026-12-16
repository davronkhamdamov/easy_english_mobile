import '../../domain/entities/lesson_grammar_breakdown.dart';

String _string(Object? value) => value is String ? value : '';

List<Map> _objects(Object? value) =>
    value is List ? value.whereType<Map>().toList() : const [];

List<String> _strings(Object? value) => value is List
    ? value.whereType<String>().where((text) => text.isNotEmpty).toList()
    : const [];

class LessonGrammarBreakdownModel {
  static LessonGrammarBreakdown? fromJson(Map json) {
    final content = json['content'];
    final id = _string(json['id']);
    final version = json['version'];
    if (content is! Map || id.isEmpty || version is! int || version < 1) {
      return null;
    }
    final sentence = _string(content['sentence']);
    if (sentence.trim().isEmpty) return null;

    final offsets = [0];
    for (final rune in sentence.runes) {
      offsets.add(offsets.last + (rune > 0xffff ? 2 : 1));
    }

    final tokens = <GrammarAnnotation>[];
    final tokensById = <String, GrammarAnnotation>{};
    for (final token in _objects(content['tokens'])) {
      final tokenId = _string(token['id']);
      final start = token['start'];
      final end = token['end'];
      if (tokenId.isEmpty ||
          tokensById.containsKey(tokenId) ||
          start is! int ||
          end is! int ||
          start < 0 ||
          start >= end ||
          end >= offsets.length) {
        continue;
      }
      final text = sentence.substring(offsets[start], offsets[end]);
      if (text != token['text'] ||
          (tokens.isNotEmpty && offsets[start] < tokens.last.end)) {
        continue;
      }
      final annotation = _annotation(token, text, offsets[start], offsets[end]);
      tokens.add(annotation);
      tokensById[tokenId] = annotation;
    }

    final constituents = <GrammarAnnotation>[];
    final ids = tokensById.keys.toSet();
    for (final group in _objects(content['constituents'])) {
      final groupId = _string(group['id']);
      final tokenIds = _strings(group['token_ids']);
      final members = tokenIds.map((id) => tokensById[id]).nonNulls.toList();
      if (groupId.isEmpty ||
          members.isEmpty ||
          members.length != tokenIds.length ||
          members.first.start >= members.last.end ||
          !ids.add(groupId)) {
        continue;
      }
      final start = members.first.start;
      final end = members.last.end;
      constituents.add(
        _annotation(group, sentence.substring(start, end), start, end),
      );
    }

    final timeline = content['timeline'];
    final events = <GrammarTimelineEvent>[];
    if (timeline is Map) {
      for (final event in _objects(timeline['events'])) {
        final position = event['position'];
        final label = _string(event['label']);
        if (position is int &&
            position >= -100 &&
            position <= 100 &&
            label.isNotEmpty) {
          events.add((
            position: position,
            label: label,
            description: _string(event['description']),
          ));
        }
      }
      events.sort((a, b) => a.position.compareTo(b.position));
    }

    final transformations = [
      for (final form in _objects(content['transformations']))
        if (_string(form['label']).isNotEmpty &&
            _string(form['sentence']).isNotEmpty)
          (label: _string(form['label']), sentence: _string(form['sentence'])),
    ];

    return LessonGrammarBreakdown(
      id: id,
      version: version,
      title: _string(content['title']),
      topic: _string(content['topic']),
      level: _string(content['cefr_level']),
      sentence: sentence,
      translation: _string(content['translation']),
      shortExplanation: _string(content['short_explanation']),
      detailedExplanation: _string(content['detailed_explanation']),
      structure: _string(content['sentence_structure']),
      sentenceFeatures: Map.unmodifiable({
        for (final feature in ['tense', 'aspect', 'voice', 'sentence_type'])
          if (_string(content[feature]).isNotEmpty)
            feature: _string(content[feature]),
      }),
      tokens: List.unmodifiable(tokens),
      constituents: List.unmodifiable(constituents),
      timeline: List.unmodifiable(events),
      transformations: List.unmodifiable(transformations),
      quiz: _quiz(content['quiz']),
    );
  }

  static GrammarAnnotation _annotation(
    Map json,
    String text,
    int start,
    int end,
  ) {
    final morphology = json['morphology'];
    return GrammarAnnotation(
      id: _string(json['id']),
      text: text,
      start: start,
      end: end,
      role: _string(json['role']),
      partOfSpeech: _string(json['part_of_speech']),
      highlightCategory: _string(json['highlight_category']),
      shortExplanation: _string(json['short_explanation']),
      detailedExplanation: _string(json['detailed_explanation']),
      relatedRule: _string(json['related_rule']),
      morphology: Map.unmodifiable({
        if (morphology is Map)
          for (final entry in morphology.entries)
            if (entry.key is String && entry.value is String)
              entry.key as String: entry.value as String,
      }),
      examples: List.unmodifiable(_strings(json['examples'])),
    );
  }

  static GrammarBreakdownQuiz? _quiz(Object? json) {
    if (json is! Map) return null;
    final question = _string(json['question']);
    final explanation = _string(json['explanation']);
    final rawOptions = json['options'];
    if (rawOptions is! List) return null;
    final options = _strings(rawOptions);
    final index = json['correct_index'];
    if (question.isEmpty ||
        explanation.isEmpty ||
        options.length < 2 ||
        options.length != rawOptions.length ||
        index is! int ||
        index < 0 ||
        index >= options.length) {
      return null;
    }
    return GrammarBreakdownQuiz(
      question: question,
      options: List.unmodifiable(options),
      correctIndex: index,
      explanation: explanation,
    );
  }
}
