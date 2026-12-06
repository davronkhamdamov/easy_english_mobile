import 'package:flutter/material.dart';

import '../../domain/grammar_breakdown.dart';

extension ClauseTypeColors on ClauseType {
  Color colorFor(Brightness brightness) {
    final (light, dark) = switch (this) {
      ClauseType.main => (0xFF3730A3, 0xFFB1BAFF),
      ClauseType.concession => (0xFF9D174D, 0xFFFF9AC4),
      ClauseType.condition => (0xFF9A3412, 0xFFFFA875),
      ClauseType.reason => (0xFF795000, 0xFFF6C75D),
      ClauseType.time => (0xFF155E75, 0xFF74D9EC),
      ClauseType.relative => (0xFF6B21A8, 0xFFD3ADFF),
      ClauseType.content => (0xFF1E40AF, 0xFF95BEFF),
      ClauseType.embeddedQuestion => (0xFF86198F, 0xFFF0A8F3),
      ClauseType.infinitive => (0xFF4D641A, 0xFFBDDE79),
    };
    return Color(brightness == Brightness.dark ? dark : light);
  }
}

extension GrammarRoleColors on GrammarRole {
  Color colorFor(Brightness brightness) {
    final (light, dark) = switch (this) {
      GrammarRole.subject => (0xFF006343, 0xFF72E1B0),
      GrammarRole.verb => (0xFFAD2925, 0xFFFF9189),
      GrammarRole.marker => (0xFF334155, 0xFFB9CAEB),
      GrammarRole.object => (0xFF0B546E, 0xFF71D3F2),
      GrammarRole.complement => (0xFF63368B, 0xFFDFC3FF),
      GrammarRole.adverbial => (0xFF825300, 0xFFFCD886),
    };
    return Color(brightness == Brightness.dark ? dark : light);
  }
}
