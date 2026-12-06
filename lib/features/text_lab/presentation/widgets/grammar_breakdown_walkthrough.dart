import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/grammar_breakdown.dart';
import 'grammar_concept_colors.dart';

class GrammarBreakdownWalkthrough extends StatelessWidget {
  const GrammarBreakdownWalkthrough({
    super.key,
    required this.example,
    required this.clause,
    required this.step,
    required this.stepCount,
    required this.onPrevious,
    required this.onNext,
    required this.onAncestorSelected,
  });

  final GrammarBreakdownExample example;
  final GrammarClause clause;
  final int step;
  final int stepCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final ValueChanged<GrammarClause> onAncestorSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = clause.type.colorFor(theme.brightness);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Step $step of $stepCount',
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                IconButton.outlined(
                  onPressed: onPrevious,
                  tooltip: 'Previous clause',
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                AppSpacing.gapHorizontalXs,
                IconButton.filled(
                  onPressed: onNext,
                  tooltip: 'Next clause',
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ],
            ),
            AppSpacing.gapVerticalSm,
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(
                clause.type.label,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AppSpacing.gapVerticalXs,
            Text(
              example.sentenceType,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            AppSpacing.gapVerticalMd,
            _AnnotatedSentence(sentence: example.sentence, clause: clause),
            AppSpacing.gapVerticalMd,
            _PartCardGrid(
              children: [
                for (final part in clause.parts)
                  _PartCard(key: ValueKey(part.role), part: part),
              ],
            ),
            AppSpacing.gapVerticalMd,
            const Divider(height: 1),
            AppSpacing.gapVerticalMd,
            _ClauseConnection(
              clause: clause,
              ancestors: example.ancestorsOf(clause).toList(),
              onAncestorSelected: onAncestorSelected,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClauseConnection extends StatelessWidget {
  const _ClauseConnection({
    required this.clause,
    required this.ancestors,
    required this.onAncestorSelected,
  });

  final GrammarClause clause;
  final List<GrammarClause> ancestors;
  final ValueChanged<GrammarClause> onAncestorSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = clause.type.colorFor(theme.brightness);
    final attachment = clause.attachment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('How it fits', style: theme.textTheme.titleMedium),
        ),
        if (ancestors.isNotEmpty)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              for (final ancestor in ancestors)
                TextButton(
                  onPressed: () => onAncestorSelected(ancestor),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    minimumSize: const Size(0, 44),
                    foregroundColor: ancestor.type.colorFor(theme.brightness),
                  ),
                  child: Text('${ancestor.type.label} ›'),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  clause.type.label,
                  style: theme.textTheme.labelLarge?.copyWith(color: accent),
                ),
              ),
            ],
          )
        else
          AppSpacing.gapVerticalSm,
        if (attachment != null) ...[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$attachment → '),
                TextSpan(
                  text: clause.text,
                  style: TextStyle(color: accent),
                ),
              ],
            ),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            semanticsLabel: '$attachment connects to ${clause.text}',
          ),
          AppSpacing.gapVerticalSm,
        ],
        Text(clause.explanation, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class _PartCard extends StatelessWidget {
  const _PartCard({super.key, required this.part});

  final GrammarPart part;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = part.role.colorFor(theme.brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              part.isExplicit ? part.role.label : 'Understood subject',
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            AppSpacing.gapVerticalXs,
            Text(
              part.text,
              style: theme.textTheme.titleMedium?.copyWith(color: accent),
            ),
            AppSpacing.gapVerticalXs,
            Text(
              part.isExplicit
                  ? part.role.explanation
                  : '“${part.text}” tells us who performs the action. The clause leaves its subject unstated.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PartCardGrid extends MultiChildRenderObjectWidget {
  const _PartCardGrid({required super.children});

  @override
  _RenderPartCardGrid createRenderObject(BuildContext context) =>
      _RenderPartCardGrid(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPartCardGrid renderObject,
  ) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _PartCardParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderPartCardGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PartCardParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PartCardParentData> {
  _RenderPartCardGrid(this._textDirection);

  TextDirection _textDirection;

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _PartCardParentData) {
      child.parentData = _PartCardParentData();
    }
  }

  @override
  void performLayout() {
    final cards = getChildrenAsList();
    final width = constraints.maxWidth;
    const gap = AppSpacing.sm;
    final columns = width >= 430 && cards.length == 3 ? 3 : 2;
    final cardWidth = (width - gap * (columns - 1)) / columns;
    final lastCardIsAlone = cards.length % columns == 1;
    double widthFor(RenderBox card) =>
        lastCardIsAlone && card == lastChild ? width : cardWidth;

    // Use the tallest card's natural height, including wrapped and scaled text.
    var cardHeight = 0.0;
    for (final card in cards) {
      final naturalSize = card.getDryLayout(
        BoxConstraints.tightFor(width: widthFor(card)),
      );
      cardHeight = math.max(cardHeight, naturalSize.height);
    }

    for (final (index, card) in cards.indexed) {
      final itemWidth = widthFor(card);
      card.layout(
        BoxConstraints.tightFor(width: itemWidth, height: cardHeight),
        parentUsesSize: true,
      );
      final column = index % columns;
      final visualColumn = _textDirection == TextDirection.ltr
          ? column
          : columns - 1 - column;
      final data = card.parentData! as _PartCardParentData;
      data.offset = Offset(
        itemWidth == width ? 0 : visualColumn * (cardWidth + gap),
        (index ~/ columns) * (cardHeight + gap),
      );
    }

    final rows = (cards.length + columns - 1) ~/ columns;
    size = constraints.constrain(
      Size(width, rows * cardHeight + math.max(0, rows - 1) * gap),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

typedef _WordHighlight = ({int start, int end, Color color});

class _AnnotatedSentence extends StatelessWidget {
  const _AnnotatedSentence({required this.sentence, required this.clause});

  final String sentence;
  final GrammarClause clause;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = clause.type.colorFor(theme.brightness);
    final clauseStart = sentence.indexOf(clause.text);
    final highlights = <_WordHighlight>[];
    for (final part in clause.parts.where((part) => part.isExplicit)) {
      final start = clauseStart + clause.text.indexOf(part.text);
      highlights.add((
        start: start,
        end: start + part.text.length,
        color: part.role.colorFor(theme.brightness),
      ));
    }
    highlights.sort((a, b) => a.start.compareTo(b.start));

    final span = TextSpan(
      style: (theme.textTheme.titleLarge ?? const TextStyle(fontSize: 22))
          .copyWith(color: theme.colorScheme.onSurface, height: 1.75),
      children: _sentenceSpans(clauseStart, accent, highlights),
    );
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      label: sentence,
      excludeSemantics: true,
      child: CustomPaint(
        foregroundPainter: _SentencePointers(span, highlights, scaler),
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: RichText(
            key: const ValueKey('annotated-grammar-sentence'),
            text: span,
            textDirection: TextDirection.ltr,
            textScaler: scaler,
          ),
        ),
      ),
    );
  }

  List<TextSpan> _sentenceSpans(
    int clauseStart,
    Color clauseColor,
    List<_WordHighlight> highlights,
  ) {
    final clauseStyle = TextStyle(
      backgroundColor: clauseColor.withValues(alpha: 0.13),
    );
    var start = clauseStart;
    final spans = [TextSpan(text: sentence.substring(0, start))];
    for (final highlight in highlights) {
      spans.add(
        TextSpan(
          text: sentence.substring(start, highlight.start),
          style: clauseStyle,
        ),
      );
      spans.add(
        TextSpan(
          text: sentence.substring(highlight.start, highlight.end),
          style: TextStyle(
            backgroundColor: highlight.color.withValues(alpha: 0.19),
            color: highlight.color,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = highlight.end;
    }
    final clauseEnd = clauseStart + clause.text.length;
    spans.add(
      TextSpan(text: sentence.substring(start, clauseEnd), style: clauseStyle),
    );
    spans.add(TextSpan(text: sentence.substring(clauseEnd)));
    return spans;
  }
}

class _SentencePointers extends CustomPainter {
  const _SentencePointers(this.span, this.highlights, this.scaler);

  final TextSpan span;
  final List<_WordHighlight> highlights;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: size.width);

    for (final highlight in highlights) {
      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: highlight.start, extentOffset: highlight.end),
      );
      if (boxes.isEmpty) continue;

      // Anchor the arrow under the first line when a phrase wraps.
      final box = boxes.first;
      final x = (box.left + box.right) / 2;
      final y = box.bottom + 1;
      final arrow = Path()
        ..moveTo(x, y)
        ..lineTo(x - 4, y + 4)
        ..moveTo(x, y)
        ..lineTo(x + 4, y + 4)
        ..moveTo(x, y)
        ..lineTo(x, y + 8);
      canvas.drawPath(
        arrow,
        Paint()
          ..color = highlight.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round,
      );
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_SentencePointers oldDelegate) =>
      span != oldDelegate.span || scaler != oldDelegate.scaler;
}
