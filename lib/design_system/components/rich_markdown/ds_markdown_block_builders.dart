import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../interactive_text/ds_word_dropdown.dart';
import '../interactive_text/word_lookup_info.dart';
import 'ds_markdown_interactive_builders.dart';
import 'ds_rich_markdown.dart';
import 'ds_rich_markdown_theme.dart';

/// Builder for blockquotes, including GitHub Alert Callouts (`> [!NOTE]`, `> [!TIP]`, etc.).
class DSBlockquoteBuilder extends MarkdownElementBuilder {
  final BuildContext? context;
  final DSRichMarkdownThemeData themeData;
  final bool isDark;
  final ValueChanged<String>? onWordTap;
  final void Function(WordLookupInfo, bool)? onWordSaved;
  final bool enableInteractiveWordLookup;

  DSBlockquoteBuilder({
    this.context,
    required this.themeData,
    required this.isDark,
    this.onWordTap,
    this.onWordSaved,
    this.enableInteractiveWordLookup = false,
  });

  static final RegExp _alertHeaderRegex = RegExp(
    r'\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION|INFO|SUCCESS|QUESTION)\]\s*(.*)',
    caseSensitive: false,
  );

  static String _extractElementMarkdown(md.Node node) {
    if (node is md.Text) {
      return node.text;
    }
    if (node is md.Element) {
      final inner = (node.children ?? []).map(_extractElementMarkdown).join('');
      switch (node.tag) {
        case 'p':
          return '$inner\n\n';
        case 'strong':
        case 'b':
          return '**$inner**';
        case 'em':
        case 'i':
          return '*$inner*';
        case 'del':
          return '~~$inner~~';
        case 'code':
          return '`$inner`';
        case 'mark':
          // Re-emit the supported Markdown syntax when reparsing callout bodies.
          // Raw HTML can be treated differently by the nested Markdown parser.
          return '==$inner==';
        case 'li':
          return '- $inner\n';
        case 'ul':
        case 'ol':
          return '$inner\n';
        default:
          return inner;
      }
    }
    return '';
  }

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final reconstructedMarkdown = (element.children ?? [])
        .map(_extractElementMarkdown)
        .join('')
        .trim();
    final rawText = element.textContent.trim();
    final match = _alertHeaderRegex.firstMatch(
      reconstructedMarkdown.isNotEmpty ? reconstructedMarkdown : rawText,
    );
    if (match != null) {
      final typeStr = (match.group(1) ?? 'NOTE').toLowerCase();
      final headerTail = (match.group(2) ?? '').trim();
      final fullMatchStr = match.group(0) ?? '';

      var bodyMarkdown =
          (reconstructedMarkdown.isNotEmpty ? reconstructedMarkdown : rawText)
              .replaceFirst(fullMatchStr, '')
              .trim();
      String title;
      if (bodyMarkdown.isEmpty) {
        bodyMarkdown = headerTail;
        title = _getTypeTitle(typeStr);
      } else {
        title = headerTail.isNotEmpty ? headerTail : _getTypeTitle(typeStr);
      }

      final calloutType = _parseCalloutType(typeStr);
      final primaryColor = calloutType.getPrimaryColor(isDark);
      final bgColor = calloutType.getBackgroundColor(isDark);
      final borderColor = calloutType.getBorderColor(isDark);

      return Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(vertical: themeData.blockSpacing * 0.7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: isDark ? 0.16 : 0.1),
                border: Border(
                  bottom: BorderSide(color: borderColor.withValues(alpha: 0.5)),
                ),
              ),
              child: Row(
                children: [
                  Icon(calloutType.icon, size: 17, color: primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: DSRichMarkdown(
                bodyMarkdown,
                shrinkWrap: true,
                enableInteractiveWordLookup: enableInteractiveWordLookup,
                onWordTap: onWordTap,
                onWordSaved: onWordSaved,
                themeData: themeData.copyWith(
                  blockSpacing: 4.0,
                  p: themeData.p.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Standard Blockquote
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: themeData.blockSpacing * 0.5),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: themeData.blockquoteBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: themeData.blockquoteBorder, width: 4),
        ),
      ),
      child: DSRichMarkdown(
        reconstructedMarkdown.isNotEmpty ? reconstructedMarkdown : rawText,
        shrinkWrap: true,
        enableInteractiveWordLookup: enableInteractiveWordLookup,
        onWordTap: onWordTap,
        onWordSaved: onWordSaved,
        themeData: themeData.copyWith(
          blockSpacing: 4.0,
          p: themeData.blockquote.copyWith(
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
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

  String _getTypeTitle(String typeStr) {
    switch (typeStr.toLowerCase()) {
      case 'tip':
        return 'Tip';
      case 'important':
        return 'Important';
      case 'warning':
        return 'Warning';
      case 'caution':
        return 'Caution';
      case 'info':
        return 'Info';
      case 'success':
        return 'Success';
      case 'question':
        return 'Question';
      default:
        return 'Note';
    }
  }

  DSAlertCalloutType _parseCalloutType(String typeStr) {
    switch (typeStr.toLowerCase()) {
      case 'tip':
        return DSAlertCalloutType.tip;
      case 'important':
        return DSAlertCalloutType.important;
      case 'warning':
        return DSAlertCalloutType.warning;
      case 'caution':
        return DSAlertCalloutType.caution;
      case 'info':
        return DSAlertCalloutType.info;
      case 'success':
        return DSAlertCalloutType.success;
      case 'question':
        return DSAlertCalloutType.question;
      default:
        return DSAlertCalloutType.note;
    }
  }
}

/// Builder for Code elements: handles both Fenced Code Blocks (`<pre>` / `<code>`) and Inline Code.
class DSCodeBuilder extends MarkdownElementBuilder {
  final BuildContext? context;
  final DSRichMarkdownThemeData themeData;
  final bool isDark;
  final bool showLineNumbers;
  final bool enableInteractiveWordLookup;
  final ValueChanged<String>? onWordTap;
  final void Function(WordLookupInfo, bool)? onWordSaved;

  DSCodeBuilder({
    this.context,
    required this.themeData,
    required this.isDark,
    this.showLineNumbers = false,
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
    return null;
  }

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return _buildChild(context, element, null);
  }

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return _buildChild(context, element, parentStyle);
  }

  Widget? _buildChild(
    BuildContext? ctx,
    md.Element element,
    TextStyle? parentStyle,
  ) {
    final rawCode = element.textContent;

    final classAttr = element.attributes['class'];
    final isCodeBlock =
        element.tag == 'pre' || rawCode.contains('\n') || classAttr != null;

    if (!isCodeBlock) {
      final codeStyle = themeData.inlineCode.copyWith(
        fontSize: themeData.inlineCode.fontSize ??
            parentStyle?.fontSize ??
            themeData.p.fontSize,
      );

      Widget childWidget;
      if (enableInteractiveWordLookup) {
        final matches = _tokenRegex.allMatches(rawCode);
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
                    style: codeStyle,
                    activeColor: isDark ? AppColors.info : AppColors.primary,
                    isDark: isDark,
                    chipId: chipId,
                    onTap: () {
                      final effectiveCtx = ctx ?? context;
                      final pos = tapPosition;
                      if (pos != null && effectiveCtx != null) {
                        DSWordLookupPopover.showAtPosition(
                          context: effectiveCtx,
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
                      final effectiveCtx = ctx ?? context;
                      if (effectiveCtx != null) {
                        DSWordLookupPopover.showAtPosition(
                          context: effectiveCtx,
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
            wordSpans.add(TextSpan(text: token, style: codeStyle));
          }
        }
        childWidget = Text.rich(TextSpan(children: wordSpans));
      } else {
        childWidget = Text(rawCode, style: codeStyle);
      }

      return Text.rich(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 0.0),
            margin: const EdgeInsets.symmetric(horizontal: 0.5),
            decoration: BoxDecoration(
              color: themeData.inlineCodeBackground,
              borderRadius: BorderRadius.circular(3.0),
              border: Border.all(
                color: themeData.inlineCodeBorder,
                width: 0.65,
              ),
            ),
            child: childWidget,
          ),
        ),
      );
    }

    return _CodeBlockCard(code: rawCode, themeData: themeData);
  }
}

class _CodeBlockCard extends StatelessWidget {
  final String code;
  final DSRichMarkdownThemeData themeData;

  const _CodeBlockCard({required this.code, required this.themeData});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: themeData.blockSpacing * 0.6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: themeData.codeBlockBackground,
        borderRadius: BorderRadius.circular(themeData.codeBlockBorderRadius),
        border: Border.all(color: themeData.codeBlockBorder, width: 1),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SelectableText(code, style: themeData.codeBlock),
      ),
    );
  }
}
