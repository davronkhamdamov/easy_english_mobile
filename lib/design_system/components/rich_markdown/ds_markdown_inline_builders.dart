import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../core/theme/app_colors.dart';
import '../badge/ds_badge.dart';
import '../interactive_text/ds_word_dropdown.dart';
import '../interactive_text/word_lookup_info.dart';
import 'ds_markdown_interactive_builders.dart';
import 'ds_rich_markdown_theme.dart';

/// Builder for highlighted text (`<mark>` and `==text==`).
class DSHighlightBuilder extends MarkdownElementBuilder {
  final BuildContext? context;
  final DSRichMarkdownThemeData themeData;
  final bool isDark;
  final bool enableInteractiveWordLookup;
  final ValueChanged<String>? onWordTap;
  final void Function(WordLookupInfo, bool)? onWordSaved;

  DSHighlightBuilder({
    this.context,
    required this.themeData,
    this.isDark = false,
    this.enableInteractiveWordLookup = false,
    this.onWordTap,
    this.onWordSaved,
  });

  static final RegExp _tokenRegex = RegExp(
    r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)",
  );
  static final RegExp _wordRegex = RegExp(r"^[a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?$");

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return _buildChild(context, element, preferredStyle);
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return _buildChild(context, element, preferredStyle ?? parentStyle);
  }

  Widget? _buildChild(
    BuildContext? ctx,
    md.Element element,
    TextStyle? preferredStyle,
  ) {
    final text = element.textContent;
    final style = themeData.p
        .merge(preferredStyle)
        .copyWith(
          fontSize: themeData.p.fontSize,
          height: themeData.p.height,
          color: themeData.highlightText,
          fontWeight: FontWeight.w600,
        );

    Widget childWidget;
    if (enableInteractiveWordLookup) {
      final matches = _tokenRegex.allMatches(text);
      final wordSpans = <InlineSpan>[];
      for (final match in matches) {
        final token = match.group(0) ?? '';
        if (token.isEmpty) continue;
        if (_wordRegex.hasMatch(token)) {
          final chipId = Object();
          Offset? tapPosition;
          wordSpans.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Listener(
                onPointerDown: (event) => tapPosition = event.position,
                child: DSMarkdownWordChip(
                  word: token,
                  style: style,
                  activeColor: isDark ? AppColors.info : AppColors.primary,
                  isDark: isDark,
                  chipId: chipId,
                  onTap: () {
                    final pos = tapPosition;
                    if (pos != null && ctx != null) {
                      DSWordLookupPopover.showAtPosition(
                        context: ctx,
                        rawWord: token,
                        anchorPosition: pos,
                        activeChipId: chipId,
                        onWordTap: onWordTap,
                        onWordSaved: onWordSaved,
                      );
                    } else {
                      onWordTap?.call(
                        WordLookupDictionaryService.cleanToken(token),
                      );
                    }
                  },
                  onTapWithRect: (rect) {
                    if (ctx != null) {
                      DSWordLookupPopover.showAtPosition(
                        context: ctx,
                        rawWord: token,
                        anchorPosition: rect.center,
                        targetRect: rect,
                        activeChipId: chipId,
                        onWordTap: onWordTap,
                        onWordSaved: onWordSaved,
                      );
                    } else {
                      onWordTap?.call(
                        WordLookupDictionaryService.cleanToken(token),
                      );
                    }
                  },
                ),
              ),
            ),
          );
        } else {
          wordSpans.add(TextSpan(text: token, style: style));
        }
      }
      childWidget = Text.rich(TextSpan(children: wordSpans));
    } else {
      childWidget = Text(text, style: style);
    }

    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: themeData.highlightBackground,
            borderRadius: BorderRadius.circular(3),
          ),
          child: childWidget,
        ),
      ),
    );
  }
}

/// Builder for Superscript (`<sup>` and `^text^`).
class DSSuperscriptBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final text = element.textContent;
    final baseStyle = preferredStyle ?? const TextStyle();
    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Transform.translate(
          offset: Offset(0, -(baseStyle.fontSize ?? 14) * 0.35),
          child: Text(
            text,
            style: baseStyle.copyWith(
              fontSize: (baseStyle.fontSize ?? 14) * 0.75,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return visitElementAfter(element, preferredStyle ?? parentStyle);
  }
}

/// Builder for Subscript (`<sub>` and `~text~`).
class DSSubscriptBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final text = element.textContent;
    final baseStyle = preferredStyle ?? const TextStyle();
    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Transform.translate(
          offset: Offset(0, (baseStyle.fontSize ?? 14) * 0.25),
          child: Text(
            text,
            style: baseStyle.copyWith(
              fontSize: (baseStyle.fontSize ?? 14) * 0.75,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return visitElementAfter(element, preferredStyle ?? parentStyle);
  }
}

/// Builder for Badges (`<ds-badge variant="..." label="...">`).
class DSBadgeElementBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final variantStr = element.attributes['variant'] ?? 'neutral';
    final label = element.attributes['label'] ?? element.textContent;

    DSBadgeVariant variant;
    switch (variantStr) {
      case 'primary':
        variant = DSBadgeVariant.primary;
        break;
      case 'success':
        variant = DSBadgeVariant.success;
        break;
      case 'warning':
        variant = DSBadgeVariant.warning;
        break;
      case 'danger':
        variant = DSBadgeVariant.danger;
        break;
      default:
        variant = DSBadgeVariant.neutral;
    }

    return Text.rich(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: DSBadge(label: label, variant: variant, isSmall: true),
        ),
      ),
    );
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return visitElementAfter(element, preferredStyle ?? parentStyle);
  }
}
