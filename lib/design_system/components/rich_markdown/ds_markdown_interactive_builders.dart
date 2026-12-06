import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../core/theme/app_colors.dart';
import '../interactive_text/ds_word_dropdown.dart';
import '../interactive_text/word_lookup_info.dart';
import 'ds_rich_markdown_theme.dart';

/// Builder for paragraphs and list items that wraps text into clickable [DSMarkdownWordChip]s
/// when interactive word lookup is enabled.
///
/// Returning a [Text.rich] composed of [WidgetSpan] chips allows `flutter_markdown` to merge all adjacent inline
/// spans into a single continuous [RichText] widget, preventing line fracturing and ensuring inline badges flow naturally.
class DSInteractiveParagraphBuilder extends MarkdownElementBuilder {
  final BuildContext? context;
  final DSRichMarkdownThemeData themeData;
  final bool isDark;
  final bool enableInteractiveWordLookup;
  final ValueChanged<String>? onWordTap;
  final void Function(WordLookupInfo, bool)? onWordSaved;

  DSInteractiveParagraphBuilder({
    this.context,
    required this.themeData,
    required this.isDark,
    required this.enableInteractiveWordLookup,
    this.onWordTap,
    this.onWordSaved,
  });

  static final RegExp _tokenRegex = RegExp(
    r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)",
  );
  static final RegExp _wordRegex = RegExp(r"^[a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?$");

  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    if (!enableInteractiveWordLookup) return null;
    final trimmed = text.text.trim();
    if (trimmed.isEmpty) return null;

    final style = (preferredStyle ?? themeData.p).copyWith(
      fontSize: themeData.p.fontSize,
      height: themeData.p.height,
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );

    final matches = _tokenRegex.allMatches(text.text);
    final spans = <InlineSpan>[];

    for (final match in matches) {
      final token = match.group(0) ?? '';
      if (token.isEmpty) continue;

      if (_wordRegex.hasMatch(token)) {
        final chipId = Object();
        Offset? tapPosition;
        spans.add(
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
                  if (pos != null && context != null) {
                    DSWordLookupPopover.showAtPosition(
                      context: context!,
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
                  if (context != null) {
                    DSWordLookupPopover.showAtPosition(
                      context: context!,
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
        spans.add(TextSpan(text: token, style: style));
      }
    }

    if (spans.isEmpty) return null;
    return Text.rich(TextSpan(children: spans));
  }

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return null;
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

/// Builder for Table Rows (`<tr>`): provides interactive word lookup within all table cells (`th` and `td`).
class DSTableRowBuilder extends MarkdownElementBuilder {
  final BuildContext? context;
  final DSRichMarkdownThemeData themeData;
  final bool isDark;
  final bool enableInteractiveWordLookup;
  final ValueChanged<String>? onWordTap;
  final void Function(WordLookupInfo, bool)? onWordSaved;

  DSTableRowBuilder({
    this.context,
    required this.themeData,
    required this.isDark,
    this.enableInteractiveWordLookup = false,
    this.onWordTap,
    this.onWordSaved,
  });

  static final RegExp _tokenRegex = RegExp(
    r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)",
  );
  static final RegExp _wordRegex = RegExp(r"^[a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?$");

  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    if (!enableInteractiveWordLookup) return null;
    final trimmed = text.text.trim();
    if (trimmed.isEmpty) return null;

    final baseStyle = preferredStyle ?? themeData.tableBody;
    final style = baseStyle.copyWith(
      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
    );

    final matches = _tokenRegex.allMatches(text.text);
    final spans = <InlineSpan>[];

    for (final match in matches) {
      final token = match.group(0) ?? '';
      if (token.isEmpty) continue;

      if (_wordRegex.hasMatch(token)) {
        final chipId = Object();
        Offset? tapPosition;
        spans.add(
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
                  if (pos != null && context != null) {
                    DSWordLookupPopover.showAtPosition(
                      context: context!,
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
                  if (context != null) {
                    DSWordLookupPopover.showAtPosition(
                      context: context!,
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
        spans.add(TextSpan(text: token, style: style));
      }
    }

    if (spans.isEmpty) return null;
    return Text.rich(TextSpan(children: spans));
  }

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return null;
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

/// Interactive word chip that highlights with a subtle pill container while active (peeking)
/// or hovered, and launches the word lookup popover on tap.
class DSMarkdownWordChip extends StatefulWidget {
  final String word;
  final TextStyle style;
  final Color activeColor;
  final bool isDark;
  final Object chipId;
  final VoidCallback onTap;
  final void Function(Rect targetRect)? onTapWithRect;

  const DSMarkdownWordChip({
    super.key,
    required this.word,
    required this.style,
    required this.activeColor,
    required this.isDark,
    required this.chipId,
    required this.onTap,
    this.onTapWithRect,
  });

  @override
  State<DSMarkdownWordChip> createState() => _DSMarkdownWordChipState();
}

class _DSMarkdownWordChipState extends State<DSMarkdownWordChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Object?>(
      valueListenable: DSWordLookupPopover.activeChipIdNotifier,
      builder: (context, activeId, _) {
        final isActive = activeId != null && activeId == widget.chipId;

        final Color textColor = isActive
            ? widget.activeColor
            : (_isHovered
                  ? widget.activeColor
                  : (widget.style.color ??
                        (widget.isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary)));

        final decoration = BoxDecoration(
          color: isActive
              ? widget.activeColor.withValues(alpha: 0.16)
              : (_isHovered
                    ? widget.activeColor.withValues(alpha: 0.08)
                    : AppColors.transparent),
          borderRadius: BorderRadius.circular(3.5),
          border: Border.all(
            color: isActive
                ? widget.activeColor.withValues(alpha: 0.45)
                : AppColors.transparent,
            width: 0.7,
            // Keep the highlight border from adding space around each word.
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        );

        const padding = EdgeInsets.symmetric(vertical: 0.5);

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null && box.hasSize) {
                final targetRect = box.localToGlobal(Offset.zero) & box.size;
                if (widget.onTapWithRect != null) {
                  widget.onTapWithRect!(targetRect);
                  return;
                }
              }
              widget.onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: decoration,
              padding: padding,
              child: Text(
                widget.word,
                style: widget.style.copyWith(color: textColor),
              ),
            ),
          ),
        );
      },
    );
  }
}
