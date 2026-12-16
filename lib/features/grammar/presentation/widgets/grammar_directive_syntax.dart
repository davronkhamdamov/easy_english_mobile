import 'dart:convert';

import 'package:markdown/markdown.dart' as md;

import '../../domain/entities/lesson_grammar_breakdown.dart';

class GrammarDirectiveSyntax extends md.BlockSyntax {
  const GrammarDirectiveSyntax();

  static const tag = 'lesson-grammar';
  static final _attributes = RegExp(
    r'^ {0,3}:::grammar\{[ \t]*([a-z_]+="[^"]*"(?:[ \t]+[a-z_]+="[^"]*")*)[ \t]*\}[ \t]*$',
  );
  static final _attribute = RegExp(r'([a-z_]+)="([^"]*)"');
  static final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
  static final _closing = RegExp(r'^ {0,3}:::[ \t]*$');

  @override
  RegExp get pattern => _attributes;

  @override
  bool canParse(md.BlockParser parser) =>
      parser.parentSyntax == null &&
      parser.next != null &&
      _closing.hasMatch(parser.next!.content) &&
      _parseId(parser.current.content) != null;

  @override
  md.Node parse(md.BlockParser parser) {
    final id = _parseId(parser.current.content)!;
    final line = parser.lines.indexOf(parser.current) + 1;
    parser.advance();
    parser.advance();
    return md.Element.empty(tag)
      ..attributes['id'] = id
      ..attributes['line'] = '$line';
  }

  static String? _parseId(String line) {
    final match = _attributes.firstMatch(line);
    if (match == null) return null;
    final values = <String, String>{};
    for (final attribute in _attribute.allMatches(match[1]!)) {
      final key = attribute[1]!;
      if ((key != 'id' && key != 'mode') || values.containsKey(key)) {
        return null;
      }
      values[key] = attribute[2]!;
    }
    final id = values['id'];
    if (id == null || !_id.hasMatch(id)) return null;
    return (values['mode'] ?? 'compact') == 'compact' ? id : null;
  }

  static Map<int, GrammarDirective> findIn(String markdown) {
    if (!markdown.contains(':::grammar')) return const {};
    final nodes = md.Document(
      extensionSet: md.ExtensionSet.gitHubFlavored,
      blockSyntaxes: [const GrammarDirectiveSyntax()],
      encodeHtml: false,
    ).parseLines(const LineSplitter().convert(markdown));

    // Django measures source positions in Unicode code points, including CRLF.
    final offsets = [0];
    for (final line in markdown.split('\n')) {
      offsets.add(offsets.last + line.runes.length + 1);
    }

    return {
      for (final node in nodes.whereType<md.Element>())
        if (node.tag == tag)
          if (int.parse(node.attributes['line']!) case final line
              when line + 1 < offsets.length)
            line: (
              id: node.attributes['id']!,
              line: line,
              start: offsets[line - 1],
              end: offsets[line + 1] - 1,
            ),
    };
  }
}
