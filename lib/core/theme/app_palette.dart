import 'package:flutter/material.dart';

/// Defines a color palette theme token specification.
class AppColorPalette {
  final String id;
  final String name;
  final String description;
  final String badge;
  final List<Color> previewColors;

  // Light Mode Colors
  final Color lightBackground;
  final Color lightSurface;
  final Color lightSurfaceVariant;
  final Color lightBorder;
  final Color lightTextPrimary;
  final Color lightTextSecondary;
  final Color lightTextMuted;
  final Color lightGlassBackground;
  final Color lightGlassBorder;

  // Dark Mode Colors
  final Color darkBackground;
  final Color darkSurface;
  final Color darkSurfaceVariant;
  final Color darkBorder;
  final Color darkTextPrimary;
  final Color darkTextSecondary;
  final Color darkTextMuted;
  final Color darkGlassBackground;
  final Color darkGlassBorder;

  // Accent and Brand Colors
  final Color primary;
  final Color primaryHover;
  final Color primaryLight;
  final Color secondary;
  final Color secondaryLight;

  final Color darkPrimary;
  final Color darkPrimaryHover;
  final Color darkPrimaryLight;

  const AppColorPalette({
    required this.id,
    required this.name,
    required this.description,
    required this.badge,
    required this.previewColors,
    required this.lightBackground,
    required this.lightSurface,
    required this.lightSurfaceVariant,
    required this.lightBorder,
    required this.lightTextPrimary,
    required this.lightTextSecondary,
    required this.lightTextMuted,
    required this.lightGlassBackground,
    required this.lightGlassBorder,
    required this.darkBackground,
    required this.darkSurface,
    required this.darkSurfaceVariant,
    required this.darkBorder,
    required this.darkTextPrimary,
    required this.darkTextSecondary,
    required this.darkTextMuted,
    required this.darkGlassBackground,
    required this.darkGlassBorder,
    required this.primary,
    required this.primaryHover,
    required this.primaryLight,
    required this.secondary,
    required this.secondaryLight,
    required this.darkPrimary,
    required this.darkPrimaryHover,
    required this.darkPrimaryLight,
  });

  /// Obsidian OLED - Ultra deep true pitch black minimal with crisp studio white contrast
  static const AppColorPalette obsidian = AppColorPalette(
    id: 'obsidian',
    name: 'Obsidian OLED',
    description: 'Pitch OLED pure black with crisp studio white contrast',
    badge: 'OLED Black',
    previewColors: [
      Color(0xFF000000),
      Color(0xFF333333),
      Color(0xFFD4D4D4),
      Color(0xFFFFFFFF),
    ],
    // Light
    lightBackground: Color(0xFFFFFFFF),
    lightSurface: Color(0xFFF5F5F7),
    lightSurfaceVariant: Color(0xFFEBEBEF),
    lightBorder: Color(0xFFDCDCE0),
    lightTextPrimary: Color(0xFF000000),
    lightTextSecondary: Color(0xFF505055),
    lightTextMuted: Color(0xFF8E8E93),
    lightGlassBackground: Color(0xCCFFFFFF),
    lightGlassBorder: Color(0x60DCDCE0),
    // Dark
    darkBackground: Color(0xFF000000),
    darkSurface: Color(0xFF121214),
    darkSurfaceVariant: Color(0xFF1C1C1F),
    darkBorder: Color(0xFF2C2C30),
    darkTextPrimary: Color(0xFFFFFFFF),
    darkTextSecondary: Color(0xFFAAAAAF),
    darkTextMuted: Color(0xFF707075),
    darkGlassBackground: Color(0x331C1C1F),
    darkGlassBorder: Color(0x20707075),
    // Accents
    primary: Color(0xFF000000),
    primaryHover: Color(0xFF1A1A1A),
    primaryLight: Color(0xFFF5F5F7),
    secondary: Color(0xFF505055),
    secondaryLight: Color(0xFFEBEBEF),
    darkPrimary: Color(0xFFFFFFFF),
    darkPrimaryHover: Color(0xFFF0F0F5),
    darkPrimaryLight: Color(0xFF1C1C1F),
  );

  /// Ocean Blue - a calm blue palette with teal accents.
  static const AppColorPalette ocean = AppColorPalette(
    id: 'ocean',
    name: 'Ocean Blue',
    description: 'Calm ocean blues with fresh teal accents',
    badge: 'Cool & Calm',
    previewColors: [
      Color(0xFF2563EB),
      Color(0xFF0F766E),
      Color(0xFFEAF2FB),
      Color(0xFF101D30),
    ],
    lightBackground: Color(0xFFF6FAFF),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceVariant: Color(0xFFEAF2FB),
    lightBorder: Color(0xFFD5E2F0),
    lightTextPrimary: Color(0xFF10233F),
    lightTextSecondary: Color(0xFF49617F),
    lightTextMuted: Color(0xFF7489A3),
    lightGlassBackground: Color(0xCCFFFFFF),
    lightGlassBorder: Color(0x60D5E2F0),
    darkBackground: Color(0xFF08111F),
    darkSurface: Color(0xFF101D30),
    darkSurfaceVariant: Color(0xFF172941),
    darkBorder: Color(0xFF263A55),
    darkTextPrimary: Color(0xFFF4F8FF),
    darkTextSecondary: Color(0xFFA9BCD4),
    darkTextMuted: Color(0xFF7186A3),
    darkGlassBackground: Color(0x33172941),
    darkGlassBorder: Color(0x207186A3),
    primary: Color(0xFF2563EB),
    primaryHover: Color(0xFF1D4ED8),
    primaryLight: Color(0xFFDCEBFF),
    secondary: Color(0xFF0F766E),
    secondaryLight: Color(0xFFD9F2EE),
    darkPrimary: Color(0xFF7DB3FF),
    darkPrimaryHover: Color(0xFFA3CBFF),
    darkPrimaryLight: Color(0xFF19345A),
  );

  /// Sunset Coral - warm coral and amber accents on soft neutral surfaces.
  static const AppColorPalette sunset = AppColorPalette(
    id: 'sunset',
    name: 'Sunset Coral',
    description: 'Warm coral and amber for an upbeat feel',
    badge: 'Warm & Bright',
    previewColors: [
      Color(0xFFC64F3D),
      Color(0xFFD28A32),
      Color(0xFFFFF3EC),
      Color(0xFF241816),
    ],
    lightBackground: Color(0xFFFFFAF7),
    lightSurface: Color(0xFFFFFFFF),
    lightSurfaceVariant: Color(0xFFFFF0E8),
    lightBorder: Color(0xFFF0D8CC),
    lightTextPrimary: Color(0xFF321C18),
    lightTextSecondary: Color(0xFF76544C),
    lightTextMuted: Color(0xFFA4877E),
    lightGlassBackground: Color(0xCCFFFFFF),
    lightGlassBorder: Color(0x60F0D8CC),
    darkBackground: Color(0xFF17100F),
    darkSurface: Color(0xFF241816),
    darkSurfaceVariant: Color(0xFF33211D),
    darkBorder: Color(0xFF4A302A),
    darkTextPrimary: Color(0xFFFFF5F0),
    darkTextSecondary: Color(0xFFD0B3A8),
    darkTextMuted: Color(0xFF9E7D72),
    darkGlassBackground: Color(0x3333211D),
    darkGlassBorder: Color(0x209E7D72),
    primary: Color(0xFFC64F3D),
    primaryHover: Color(0xFFAA3F31),
    primaryLight: Color(0xFFFFE2D7),
    secondary: Color(0xFFB66B18),
    secondaryLight: Color(0xFFFFEED2),
    darkPrimary: Color(0xFFFF9A82),
    darkPrimaryHover: Color(0xFFFFB19E),
    darkPrimaryLight: Color(0xFF4A2621),
  );

  /// Default active palette
  static const AppColorPalette defaultPalette = obsidian;

  /// Palettes available in the theme selector.
  static const List<AppColorPalette> allPalettes = [
    obsidian,
    ocean,
    sunset,
  ];

  /// Find palette by its unique string ID. Defaults to [obsidian].
  static AppColorPalette fromId(String? id) {
    if (id == null || id.isEmpty) return obsidian;
    return allPalettes.firstWhere(
      (p) => p.id == id,
      orElse: () => obsidian,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppColorPalette &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
