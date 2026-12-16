import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_grammar_breakdown.dart';

String grammarLabel(String code) {
  if (code.isEmpty) return '';
  final label = code.replaceAll('_', ' ');
  return '${label[0].toUpperCase()}${label.substring(1)}';
}

class GrammarSentenceView extends StatelessWidget {
  const GrammarSentenceView({
    super.key,
    required this.breakdown,
    required this.onSelect,
    this.selected,
  });

  final LessonGrammarBreakdown breakdown;
  final GrammarAnnotation? selected;
  final ValueChanged<GrammarAnnotation> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spans = <InlineSpan>[];
    final active = selected;
    var offset = 0;
    for (final token in breakdown.tokens) {
      if (offset < token.start) {
        spans.add(
          TextSpan(text: breakdown.sentence.substring(offset, token.start)),
        );
      }
      final isSelected = active?.id == token.id;
      final inGroup =
          !isSelected &&
          active != null &&
          active.start <= token.start &&
          active.end >= token.end;
      if (token.isSelectable) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _GrammarTokenButton(
              annotation: token,
              selected: isSelected,
              inGroup: inGroup,
              onTap: () => onSelect(token),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: token.text,
            style: inGroup
                ? const TextStyle(
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w800,
                  )
                : null,
          ),
        );
      }
      offset = token.end;
    }
    if (offset < breakdown.sentence.length) {
      spans.add(TextSpan(text: breakdown.sentence.substring(offset)));
    }
    return Text.rich(
      TextSpan(children: spans),
      style: theme.textTheme.titleLarge,
    );
  }
}

class _GrammarTokenButton extends StatelessWidget {
  const _GrammarTokenButton({
    required this.annotation,
    required this.selected,
    required this.inGroup,
    required this.onTap,
  });

  final GrammarAnnotation annotation;
  final bool selected;
  final bool inGroup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _annotationColor(annotation, theme);
    final label = grammarLabel(
      annotation.role.isEmpty ? annotation.partOfSpeech : annotation.role,
    );
    return Semantics(
      label: label.isEmpty ? annotation.text : '${annotation.text}, $label',
      button: true,
      selected: selected || inGroup,
      onTap: onTap,
      excludeSemantics: true,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          foregroundColor: color,
          backgroundColor: color.withValues(
            alpha: selected || inGroup ? .19 : .09,
          ),
          side: BorderSide(
            color: color.withValues(alpha: selected || inGroup ? 1 : .38),
            width: selected || inGroup ? 2 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          textStyle: theme.textTheme.titleMedium?.copyWith(
            fontWeight: selected || inGroup ? FontWeight.w800 : FontWeight.w600,
            decoration: selected || inGroup ? TextDecoration.underline : null,
          ),
        ),
        child: Text(annotation.text, textAlign: TextAlign.center),
      ),
    );
  }
}

Color _annotationColor(GrammarAnnotation annotation, ThemeData theme) {
  final category = annotation.highlightCategory.isEmpty
      ? annotation.role
      : annotation.highlightCategory;
  final (light, dark) = switch (category) {
    'subject' => (0xFF006343, 0xFF72E1B0),
    'auxiliary' || 'auxiliary_verb' => (0xFF63368B, 0xFFDFC3FF),
    'main_verb' || 'verb' => (0xFFAD2925, 0xFFFF9189),
    'object' ||
    'direct_object' ||
    'indirect_object' ||
    'head_noun' => (0xFF0B546E, 0xFF71D3F2),
    'determiner' || 'possessive_determiner' => (0xFF825300, 0xFFFCD886),
    _ => (null, null),
  };
  if (light == null || dark == null) return theme.colorScheme.onSurfaceVariant;
  return Color(theme.brightness == Brightness.dark ? dark : light);
}
