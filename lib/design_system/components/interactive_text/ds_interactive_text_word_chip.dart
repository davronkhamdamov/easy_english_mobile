part of 'ds_interactive_text.dart';

/// Renders an individual token while preserving the interaction and visual
/// states used by [DSInteractiveText].
class _InteractiveWordChip extends StatefulWidget {
  final String word;
  final TextStyle baseStyle;
  final TextStyle? customWordStyle;
  final DSWordHighlightStyle highlightStyle;
  final Color activeColor;
  final bool isActive;
  final bool isSearchHighlighted;
  final Color? searchHighlightColor;
  final Color? searchHighlightBackgroundColor;
  final bool isInteractive;
  final bool isDark;
  final VoidCallback onTap;

  const _InteractiveWordChip({
    super.key,
    required this.word,
    required this.baseStyle,
    this.customWordStyle,
    required this.highlightStyle,
    required this.activeColor,
    required this.isActive,
    this.isSearchHighlighted = false,
    this.searchHighlightColor,
    this.searchHighlightBackgroundColor,
    required this.isInteractive,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_InteractiveWordChip> createState() => _InteractiveWordChipState();
}

class _InteractiveWordChipState extends State<_InteractiveWordChip> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color? textColor;
    FontWeight? fontWeight;

    if (widget.isActive) {
      textColor = widget.activeColor;
      fontWeight = FontWeight.w700;
    } else if (widget.isSearchHighlighted) {
      textColor =
          widget.searchHighlightColor ??
          (widget.isDark ? AppColors.warningLight : AppColors.warning);
      fontWeight = FontWeight.w700;
    } else if (_isHovered) {
      textColor = widget.activeColor;
      fontWeight =
          widget.customWordStyle?.fontWeight ?? widget.baseStyle.fontWeight;
    } else {
      textColor = widget.customWordStyle?.color ?? widget.baseStyle.color;
      fontWeight =
          widget.customWordStyle?.fontWeight ?? widget.baseStyle.fontWeight;
    }

    final mergedStyle = (widget.customWordStyle ?? widget.baseStyle).copyWith(
      color: textColor,
      fontWeight: fontWeight,
      decoration: _getDecoration(),
      decorationColor: widget.isActive
          ? widget.activeColor
          : (widget.isSearchHighlighted ? textColor : widget.activeColor),
      decorationStyle: _getDecorationStyle(),
    );

    Decoration? containerDecoration;
    if (widget.isActive) {
      containerDecoration = BoxDecoration(
        color: widget.activeColor.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: widget.activeColor.withValues(alpha: 0.5),
          width: 1.0,
        ),
      );
    } else if (widget.isSearchHighlighted) {
      containerDecoration = BoxDecoration(
        color:
            widget.searchHighlightBackgroundColor ??
            (widget.isDark
                ? AppColors.warning.withValues(alpha: 0.25)
                : AppColors.warningLight),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: widget.isDark
              ? AppColors.warning.withValues(alpha: 0.6)
              : AppColors.warning,
          width: 1.2,
        ),
      );
    } else if (_isHovered ||
        widget.highlightStyle == DSWordHighlightStyle.backgroundHighlight) {
      containerDecoration = BoxDecoration(
        color: widget.activeColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(4),
      );
    }

    final padding = widget.isSearchHighlighted
        ? const EdgeInsets.symmetric(horizontal: 4.0, vertical: 1.0)
        : const EdgeInsets.symmetric(horizontal: 1.5, vertical: 0.5);

    return MouseRegion(
      cursor: widget.isInteractive
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.isInteractive ? widget.onTap : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: padding,
          decoration: containerDecoration,
          child: Text(widget.word, style: mergedStyle),
        ),
      ),
    );
  }

  TextDecoration? _getDecoration() {
    if (widget.isActive) return TextDecoration.underline;
    if (widget.isSearchHighlighted) {
      return _isHovered ? TextDecoration.underline : TextDecoration.none;
    }
    switch (widget.highlightStyle) {
      case DSWordHighlightStyle.solidUnderline:
      case DSWordHighlightStyle.dottedUnderline:
        return TextDecoration.underline;
      case DSWordHighlightStyle.backgroundHighlight:
      case DSWordHighlightStyle.plain:
        return _isHovered ? TextDecoration.underline : TextDecoration.none;
    }
  }

  TextDecorationStyle _getDecorationStyle() =>
      widget.highlightStyle == DSWordHighlightStyle.dottedUnderline
      ? TextDecorationStyle.dotted
      : TextDecorationStyle.solid;
}
