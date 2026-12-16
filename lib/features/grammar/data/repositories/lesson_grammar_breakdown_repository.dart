import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';
import '../models/lesson_grammar_breakdown_model.dart';

class LessonGrammarBreakdownRepository {
  LessonGrammarBreakdownRepository({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;
  final _snapshots = <(String, int), LessonGrammarBreakdown>{};

  Future<Map<GrammarDirective, LessonGrammarBreakdown>> loadLesson(
    String lessonId,
  ) async {
    final response = await _client.get(
      '/api/v1/grammar/topics/${Uri.encodeComponent(lessonId)}/grammar-breakdowns/',
    );
    if (response.statusCode != 200) {
      throw StateError(
        'Could not load lesson breakdowns: ${response.statusCode}',
      );
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! Map ||
        json['breakdowns'] is! Map ||
        json['references'] is! List) {
      throw const FormatException('Invalid lesson grammar breakdown response');
    }
    final snapshots = json['breakdowns'] as Map;
    final resolved = <GrammarDirective, LessonGrammarBreakdown>{};
    for (final reference in (json['references'] as List).whereType<Map>()) {
      final id = reference['id'];
      final version = reference['version'];
      final line = reference['line'];
      final start = reference['start'];
      final end = reference['end'];
      if (id is! String ||
          version is! int ||
          line is! int ||
          start is! int ||
          end is! int ||
          reference['mode'] != 'compact') {
        continue;
      }
      final snapshot = snapshots[id];
      if (snapshot is! Map ||
          snapshot['id'] != id ||
          snapshot['version'] != version) {
        continue;
      }
      final key = (id, version);
      final breakdown =
          _snapshots[key] ?? LessonGrammarBreakdownModel.fromJson(snapshot);
      if (breakdown == null) continue;
      _snapshots[key] = breakdown;
      resolved[(id: id, line: line, start: start, end: end)] = breakdown;
    }
    return Map.unmodifiable(resolved);
  }
}
