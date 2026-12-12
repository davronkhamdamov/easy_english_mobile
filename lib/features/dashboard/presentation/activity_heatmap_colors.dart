import 'package:flutter/material.dart';

Color activityHeatmapColor(ThemeData theme, int level) {
  final colors = theme.colorScheme;
  if (level == 0) {
    // Keep the inactive fill consistent across the calendar and card surfaces.
    return Color.alphaBlend(
      colors.onSurface.withValues(alpha: 0.14),
      theme.scaffoldBackgroundColor,
    );
  }
  return colors.primary.withValues(
    alpha: const [0.0, 0.25, 0.45, 0.7, 1.0][level],
  );
}
