import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

/// Callout / Alert types supported in rich markdown (GitHub style).
enum DSAlertCalloutType {
  note,
  tip,
  important,
  warning,
  caution,
  info,
  success,
  question,
}

extension DSAlertCalloutTypeMeta on DSAlertCalloutType {
  String get title {
    switch (this) {
      case DSAlertCalloutType.note:
        return 'Note';
      case DSAlertCalloutType.tip:
        return 'Tip';
      case DSAlertCalloutType.important:
        return 'Important';
      case DSAlertCalloutType.warning:
        return 'Warning';
      case DSAlertCalloutType.caution:
        return 'Caution';
      case DSAlertCalloutType.info:
        return 'Info';
      case DSAlertCalloutType.success:
        return 'Success';
      case DSAlertCalloutType.question:
        return 'Question';
    }
  }

  IconData get icon {
    switch (this) {
      case DSAlertCalloutType.note:
        return Icons.info_outline_rounded;
      case DSAlertCalloutType.tip:
        return Icons.lightbulb_outline_rounded;
      case DSAlertCalloutType.important:
        return Icons.announcement_outlined;
      case DSAlertCalloutType.warning:
        return Icons.warning_amber_rounded;
      case DSAlertCalloutType.caution:
        return Icons.report_problem_outlined;
      case DSAlertCalloutType.info:
        return Icons.help_outline_rounded;
      case DSAlertCalloutType.success:
        return Icons.check_circle_outline_rounded;
      case DSAlertCalloutType.question:
        return Icons.quiz_outlined;
    }
  }

  Color getPrimaryColor(bool isDark) {
    switch (this) {
      case DSAlertCalloutType.note:
      case DSAlertCalloutType.info:
        return AppColors.info;
      case DSAlertCalloutType.tip:
      case DSAlertCalloutType.success:
        return AppColors.success;
      case DSAlertCalloutType.important:
        return AppColors.accentPurple;
      case DSAlertCalloutType.warning:
        return AppColors.warning;
      case DSAlertCalloutType.caution:
        return AppColors.danger;
      case DSAlertCalloutType.question:
        return AppColors.accentSky;
    }
  }

  Color getBackgroundColor(bool isDark) {
    final primary = getPrimaryColor(isDark);
    return primary.withValues(alpha: isDark ? 0.12 : 0.08);
  }

  Color getBorderColor(bool isDark) {
    final primary = getPrimaryColor(isDark);
    return primary.withValues(alpha: isDark ? 0.35 : 0.28);
  }
}

/// Comprehensive theme configuration for [DSRichMarkdown].
class DSRichMarkdownThemeData {
  static const double smallBaseFontSize = 15.0;
  static const double defaultBaseFontSize = 17.0;
  static const double largeBaseFontSize = 19.0;
  static const double extraLargeBaseFontSize = 21.0;

  final TextStyle p;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle h4;
  final TextStyle h5;
  final TextStyle h6;
  final TextStyle strong;
  final TextStyle em;
  final TextStyle del;
  final TextStyle a;
  final TextStyle inlineCode;
  final TextStyle codeBlock;
  final TextStyle blockquote;
  final TextStyle tableHeader;
  final TextStyle tableBody;

  // Colors
  final Color codeBlockBackground;
  final Color codeBlockBorder;
  final Color codeBlockHeaderBackground;
  final Color inlineCodeBackground;
  final Color inlineCodeBorder;
  final Color highlightBackground;
  final Color highlightText;
  final Color blockquoteBorder;
  final Color blockquoteBackground;
  final Color tableBorder;
  final Color tableHeaderBackground;
  final Color tableAltRowBackground;
  final Color hrColor;
  final Color checkboxActiveColor;

  // Dimensions
  final double blockSpacing;
  final double listIndent;
  final double codeBlockBorderRadius;
  final double tableBorderRadius;

  const DSRichMarkdownThemeData({
    required this.p,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.h4,
    required this.h5,
    required this.h6,
    required this.strong,
    required this.em,
    required this.del,
    required this.a,
    required this.inlineCode,
    required this.codeBlock,
    required this.blockquote,
    required this.tableHeader,
    required this.tableBody,
    required this.codeBlockBackground,
    required this.codeBlockBorder,
    required this.codeBlockHeaderBackground,
    required this.inlineCodeBackground,
    required this.inlineCodeBorder,
    required this.highlightBackground,
    required this.highlightText,
    required this.blockquoteBorder,
    required this.blockquoteBackground,
    required this.tableBorder,
    required this.tableHeaderBackground,
    required this.tableAltRowBackground,
    required this.hrColor,
    required this.checkboxActiveColor,
    this.blockSpacing = 14.0,
    this.listIndent = 24.0,
    this.codeBlockBorderRadius = 12.0,
    this.tableBorderRadius = 10.0,
  });

  DSRichMarkdownThemeData copyWith({
    TextStyle? p,
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? h3,
    TextStyle? h4,
    TextStyle? h5,
    TextStyle? h6,
    TextStyle? strong,
    TextStyle? em,
    TextStyle? del,
    TextStyle? a,
    TextStyle? inlineCode,
    TextStyle? codeBlock,
    TextStyle? blockquote,
    TextStyle? tableHeader,
    TextStyle? tableBody,
    Color? codeBlockBackground,
    Color? codeBlockBorder,
    Color? codeBlockHeaderBackground,
    Color? inlineCodeBackground,
    Color? inlineCodeBorder,
    Color? highlightBackground,
    Color? highlightText,
    Color? blockquoteBorder,
    Color? blockquoteBackground,
    Color? tableBorder,
    Color? tableHeaderBackground,
    Color? tableAltRowBackground,
    Color? hrColor,
    Color? checkboxActiveColor,
    double? blockSpacing,
    double? listIndent,
    double? codeBlockBorderRadius,
    double? tableBorderRadius,
  }) {
    return DSRichMarkdownThemeData(
      p: p ?? this.p,
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      h3: h3 ?? this.h3,
      h4: h4 ?? this.h4,
      h5: h5 ?? this.h5,
      h6: h6 ?? this.h6,
      strong: strong ?? this.strong,
      em: em ?? this.em,
      del: del ?? this.del,
      a: a ?? this.a,
      inlineCode: inlineCode ?? this.inlineCode,
      codeBlock: codeBlock ?? this.codeBlock,
      blockquote: blockquote ?? this.blockquote,
      tableHeader: tableHeader ?? this.tableHeader,
      tableBody: tableBody ?? this.tableBody,
      codeBlockBackground: codeBlockBackground ?? this.codeBlockBackground,
      codeBlockBorder: codeBlockBorder ?? this.codeBlockBorder,
      codeBlockHeaderBackground: codeBlockHeaderBackground ?? this.codeBlockHeaderBackground,
      inlineCodeBackground: inlineCodeBackground ?? this.inlineCodeBackground,
      inlineCodeBorder: inlineCodeBorder ?? this.inlineCodeBorder,
      highlightBackground: highlightBackground ?? this.highlightBackground,
      highlightText: highlightText ?? this.highlightText,
      blockquoteBorder: blockquoteBorder ?? this.blockquoteBorder,
      blockquoteBackground: blockquoteBackground ?? this.blockquoteBackground,
      tableBorder: tableBorder ?? this.tableBorder,
      tableHeaderBackground: tableHeaderBackground ?? this.tableHeaderBackground,
      tableAltRowBackground: tableAltRowBackground ?? this.tableAltRowBackground,
      hrColor: hrColor ?? this.hrColor,
      checkboxActiveColor: checkboxActiveColor ?? this.checkboxActiveColor,
      blockSpacing: blockSpacing ?? this.blockSpacing,
      listIndent: listIndent ?? this.listIndent,
      codeBlockBorderRadius: codeBlockBorderRadius ?? this.codeBlockBorderRadius,
      tableBorderRadius: tableBorderRadius ?? this.tableBorderRadius,
    );
  }

  factory DSRichMarkdownThemeData.light({
    Color? primaryColor,
    double baseFontSize = defaultBaseFontSize,
  }) {
    final primary = primaryColor ?? AppColors.primary;
    final textPrimary = AppColors.lightTextPrimary;
    final textSecondary = AppColors.lightTextSecondary;

    return DSRichMarkdownThemeData(
      p: AppTypography.bodyMd.copyWith(
        fontSize: baseFontSize,
        height: 1.65,
        color: textPrimary,
      ),
      h1: AppTypography.h1.copyWith(
        fontSize: baseFontSize * 1.6,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        height: 1.3,
      ),
      h2: AppTypography.h2.copyWith(
        fontSize: baseFontSize * 1.35,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        height: 1.35,
      ),
      h3: AppTypography.h3.copyWith(
        fontSize: baseFontSize * 1.15,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      ),
      h4: TextStyle(
        fontSize: baseFontSize * 1.05,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      ),
      h5: TextStyle(
        fontSize: baseFontSize,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      ),
      h6: TextStyle(
        fontSize: baseFontSize * 0.9,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        height: 1.4,
      ),
      strong: TextStyle(
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      em: TextStyle(
        fontStyle: FontStyle.italic,
        color: textPrimary,
      ),
      del: TextStyle(
        decoration: TextDecoration.lineThrough,
        color: textSecondary,
      ),
      a: TextStyle(
        color: primary,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
      inlineCode: TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['SF Mono', 'Menlo', 'Monaco', 'Courier'],
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.accentPink,
      ),
      codeBlock: TextStyle(
        fontFamily: 'Courier',
        fontSize: baseFontSize * 0.88,
        height: 1.5,
        color: AppColors.pitchBlack,
      ),
      blockquote: TextStyle(
        fontSize: baseFontSize,
        height: 1.6,
        fontStyle: FontStyle.italic,
        color: textSecondary,
      ),
      tableHeader: TextStyle(
        fontSize: baseFontSize * 0.9,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      tableBody: TextStyle(
        fontSize: baseFontSize * 0.88,
        color: textPrimary,
      ),
      codeBlockBackground: AppColors.lightSurfaceVariant,
      codeBlockBorder: AppColors.lightBorder,
      codeBlockHeaderBackground: AppColors.lightGrey,
      inlineCodeBackground: AppColors.lightSurfaceVariant,
      inlineCodeBorder: AppColors.lightBorder,
      highlightBackground: AppColors.warningLight,
      highlightText: AppColors.warning,
      blockquoteBorder: primary,
      blockquoteBackground: primary.withValues(alpha: 0.05),
      tableBorder: AppColors.lightBorder,
      tableHeaderBackground: AppColors.lightSurface,
      tableAltRowBackground: AppColors.lightSurface,
      hrColor: AppColors.lightBorder,
      checkboxActiveColor: primary,
    );
  }

  factory DSRichMarkdownThemeData.dark({
    Color? primaryColor,
    double baseFontSize = defaultBaseFontSize,
  }) {
    final primary = primaryColor ?? AppColors.primary;
    final textPrimary = AppColors.darkTextPrimary;
    final textSecondary = AppColors.darkTextSecondary;

    return DSRichMarkdownThemeData(
      p: AppTypography.bodyMd.copyWith(
        fontSize: baseFontSize,
        height: 1.65,
        color: textPrimary,
      ),
      h1: AppTypography.h1.copyWith(
        fontSize: baseFontSize * 1.6,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        height: 1.3,
      ),
      h2: AppTypography.h2.copyWith(
        fontSize: baseFontSize * 1.35,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        height: 1.35,
      ),
      h3: AppTypography.h3.copyWith(
        fontSize: baseFontSize * 1.15,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      ),
      h4: TextStyle(
        fontSize: baseFontSize * 1.05,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      ),
      h5: TextStyle(
        fontSize: baseFontSize,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        height: 1.4,
      ),
      h6: TextStyle(
        fontSize: baseFontSize * 0.9,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        height: 1.4,
      ),
      strong: TextStyle(
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      em: TextStyle(
        fontStyle: FontStyle.italic,
        color: textPrimary,
      ),
      del: TextStyle(
        decoration: TextDecoration.lineThrough,
        color: textSecondary,
      ),
      a: TextStyle(
        color: AppColors.info,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.underline,
      ),
      inlineCode: TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['SF Mono', 'Menlo', 'Monaco', 'Courier'],
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.accentPink,
      ),
      codeBlock: TextStyle(
        fontFamily: 'Courier',
        fontSize: baseFontSize * 0.88,
        height: 1.5,
        color: AppColors.lightGrey,
      ),
      blockquote: TextStyle(
        fontSize: baseFontSize,
        height: 1.6,
        fontStyle: FontStyle.italic,
        color: textSecondary,
      ),
      tableHeader: TextStyle(
        fontSize: baseFontSize * 0.9,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
      tableBody: TextStyle(
        fontSize: baseFontSize * 0.88,
        color: textPrimary,
      ),
      codeBlockBackground: AppColors.darkSurfaceVariant,
      codeBlockBorder: AppColors.darkBorder,
      codeBlockHeaderBackground: AppColors.obsidianDark,
      inlineCodeBackground: AppColors.darkSurfaceVariant,
      inlineCodeBorder: AppColors.darkBorder,
      highlightBackground: AppColors.warning.withValues(alpha: 0.35),
      highlightText: AppColors.warningLight,
      blockquoteBorder: primary,
      blockquoteBackground: primary.withValues(alpha: 0.1),
      tableBorder: AppColors.darkBorder,
      tableHeaderBackground: AppColors.darkSurfaceVariant,
      tableAltRowBackground: AppColors.darkSurface,
      hrColor: AppColors.darkBorder,
      checkboxActiveColor: primary,
    );
  }
}
