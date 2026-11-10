import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../badge/ds_badge.dart';
import '../interactive_text/ds_word_dropdown.dart';
import '../interactive_text/word_lookup_info.dart';
import 'ds_rich_markdown.dart';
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

  static final RegExp _tokenRegex = RegExp(r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)");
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

  Widget? _buildChild(BuildContext? ctx, md.Element element, TextStyle? preferredStyle) {
    final text = element.textContent;
    final style = (preferredStyle ?? const TextStyle()).copyWith(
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
                      onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
                      onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
          child: DSBadge(
            label: label,
            variant: variant,
            isSmall: true,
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
          return '<mark>$inner</mark>';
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
    final reconstructedMarkdown = (element.children ?? []).map(_extractElementMarkdown).join('').trim();
    final rawText = element.textContent.trim();
    final match = _alertHeaderRegex.firstMatch(reconstructedMarkdown.isNotEmpty ? reconstructedMarkdown : rawText);
    if (match != null) {
      final typeStr = (match.group(1) ?? 'NOTE').toLowerCase();
      final headerTail = (match.group(2) ?? '').trim();
      final fullMatchStr = match.group(0) ?? '';

      var bodyMarkdown = (reconstructedMarkdown.isNotEmpty ? reconstructedMarkdown : rawText)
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
                  Icon(
                    calloutType.icon,
                    size: 17,
                    color: primaryColor,
                  ),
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
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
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
          left: BorderSide(
            color: themeData.blockquoteBorder,
            width: 4,
          ),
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
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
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

  static final RegExp _tokenRegex = RegExp(r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)");
  static final RegExp _wordRegex = RegExp(r"^[a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?$");

  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    return null;
  }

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

  Widget? _buildChild(BuildContext? ctx, md.Element element, TextStyle? preferredStyle) {
    final rawCode = element.textContent;

    // Determine language from attributes
    String language = 'code';
    final classAttr = element.attributes['class'];
    if (classAttr != null && classAttr.startsWith('language-')) {
      language = classAttr.replaceFirst('language-', '');
    } else if (element.children != null) {
      for (final child in element.children!) {
        if (child is md.Element && child.attributes.containsKey('class')) {
          final cAttr = child.attributes['class']!;
          if (cAttr.startsWith('language-')) {
            language = cAttr.replaceFirst('language-', '');
            break;
          }
        }
      }
    }

    final isCodeBlock = element.tag == 'pre' || rawCode.contains('\n') || classAttr != null;

    if (!isCodeBlock) {
      final codeStyle = themeData.inlineCode;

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
                        onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
                        onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
              border: Border.all(color: themeData.inlineCodeBorder, width: 0.65),
            ),
            child: childWidget,
          ),
        ),
      );
    }

    return _CodeBlockCard(
      code: rawCode,
      language: language,
      themeData: themeData,
      isDark: isDark,
      showLineNumbers: showLineNumbers,
    );
  }
}

class _CodeBlockCard extends StatefulWidget {
  final String code;
  final String language;
  final DSRichMarkdownThemeData themeData;
  final bool isDark;
  final bool showLineNumbers;

  const _CodeBlockCard({
    required this.code,
    required this.language,
    required this.themeData,
    required this.isDark,
    this.showLineNumbers = false,
  });

  @override
  State<_CodeBlockCard> createState() => _CodeBlockCardState();
}

class _CodeBlockCardState extends State<_CodeBlockCard> {
  bool _copied = false;

  void _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (mounted) {
      setState(() => _copied = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _copied = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.code.split('\n');
    if (lines.isNotEmpty && lines.last.isEmpty) {
      lines.removeLast();
    }

    return Container(
      margin: EdgeInsets.symmetric(vertical: widget.themeData.blockSpacing * 0.6),
      decoration: BoxDecoration(
        color: widget.themeData.codeBlockBackground,
        borderRadius: BorderRadius.circular(widget.themeData.codeBlockBorderRadius),
        border: Border.all(color: widget.themeData.codeBlockBorder, width: 1.0),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: widget.themeData.codeBlockHeaderBackground,
              border: Border(
                bottom: BorderSide(color: widget.themeData.codeBlockBorder, width: 1.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      widget.language.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Courier',
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: widget.isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: _copyToClipboard,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _copied ? Icons.check_rounded : Icons.copy_rounded,
                          size: 13,
                          color: _copied
                              ? AppColors.success
                              : (widget.isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _copied ? 'Copied' : 'Copy',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _copied
                                ? AppColors.success
                                : (widget.isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Code Content
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.showLineNumbers) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(
                      lines.length,
                      (i) => Text(
                        '${i + 1} ',
                        style: widget.themeData.codeBlock.copyWith(
                          color: (widget.isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary)
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(
                    lines.length,
                    (i) => Text(
                      lines[i].isNotEmpty ? lines[i] : ' ',
                      style: widget.themeData.codeBlock,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Builder for responsive, interactive images.
class DSImageElementBuilder extends MarkdownElementBuilder {
  final DSRichMarkdownThemeData themeData;
  final bool isDark;

  DSImageElementBuilder({
    required this.themeData,
    required this.isDark,
  });

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final src = element.attributes['src'] ?? '';
    final alt = element.attributes['alt'] ?? '';

    if (src.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: themeData.blockSpacing * 0.7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 3.0,
                child: Image.network(
                  src,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 180,
                      width: double.infinity,
                      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                      child: const Center(
                        child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.broken_image_rounded,
                            size: 36,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            alt.isNotEmpty ? alt : 'Image failed to load',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          if (alt.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              alt,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Builder for paragraph elements (`<p>`, `<li>`, `h1`-`h6`) that wraps text into clickable [DSMarkdownWordChip]s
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

  static final RegExp _tokenRegex = RegExp(r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)");
  static final RegExp _wordRegex = RegExp(r"^[a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?$");

  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    if (!enableInteractiveWordLookup) return null;
    final trimmed = text.text.trim();
    if (trimmed.isEmpty) return null;

    final style = (preferredStyle ?? themeData.p).copyWith(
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
                    onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
                    onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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

  static final RegExp _tokenRegex = RegExp(r"([a-zA-Z0-9]+(?:'[a-zA-Z0-9]+)?|[^\s\w]+|\s+)");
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
                    onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
                    onWordTap?.call(WordLookupDictionaryService.cleanToken(token));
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
                  : Colors.transparent),
          borderRadius: BorderRadius.circular(3.5),
          border: Border.all(
            color: isActive
                ? widget.activeColor.withValues(alpha: 0.45)
                : Colors.transparent,
            width: 0.7,
          ),
        );

        const padding = EdgeInsets.symmetric(horizontal: 1.2, vertical: 0.5);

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
                style: widget.style.copyWith(
                  color: textColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
