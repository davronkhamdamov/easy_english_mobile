import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../activity_heatmap_colors.dart';

/// Activity Progress Card ("Card 5" / Last progress card from image).
/// Features top title and a full-width monochrome activity matrix of squares.
class SkillActivityProgressCardWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  final List<DailyLearningActivity> dailyActivity;

  const SkillActivityProgressCardWidget({
    super.key,
    this.title = 'Learning activity',
    this.onTap,
    this.dailyActivity = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = theme.colorScheme.surface;
    final textPrimaryColor = theme.colorScheme.onSurface;

    final cardBorder = Border.all(
      color: theme.colorScheme.outline.withValues(alpha: isDark ? 0.15 : 0.25),
      width: 1,
    );
    final cardShadow = isDark
        ? null
        : [
            BoxShadow(
              color: AppColors.pitchBlack.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ];

    return Container(
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(22),
        border: cardBorder,
        boxShadow: cardShadow,
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row: Learning activity
                Text(
                  title,
                  style: TextStyle(
                    color: textPrimaryColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 16),

                // Main Content: Full-width Monochrome Activity Squares Matrix
                _buildActivityGrid(theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityGrid(ThemeData theme) {
    final today = DateTime.now();
    final lastMonday = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    final start = lastMonday.subtract(const Duration(days: 16 * 7));
    final levels = {
      for (final entry in dailyActivity)
        '${entry.date.year}-${entry.date.month}-${entry.date.day}':
            entry.intensityLevel,
    };
    final rows = List.generate(7, (weekday) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(17, (week) {
          final date = start.add(Duration(days: week * 7 + weekday));
          final level = levels['${date.year}-${date.month}-${date.day}'] ?? 0;
          return Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: activityHeatmapColor(theme, level),
              borderRadius: BorderRadius.circular(3),
            ),
          );
        }),
      );
    });
    return Column(
      children: rows
          .map(
            (row) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.5),
              child: row,
            ),
          )
          .toList(),
    );
  }
}
