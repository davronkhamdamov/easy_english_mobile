import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/dashboard_stats.dart';

/// Full-screen 12-Month Activity Heatmap Screen inspired by habit tracking apps.
/// Displays month-by-month activity grids (3x4 layout) for the full year.
class YearlyActivityScreen extends StatelessWidget {
  final String title;
  final String? year;
  final List<DailyLearningActivity> dailyActivity;

  const YearlyActivityScreen({
    super.key,
    this.title = 'Learning Activity',
    this.year,
    this.dailyActivity = const [],
  });

  String get _displayYear => year ?? DateTime.now().year.toString();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = theme.scaffoldBackgroundColor;
    final textPrimaryColor = theme.colorScheme.onSurface;
    final textSecondaryColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.chevron_left_rounded,
            color: textPrimaryColor,
            size: 30,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textPrimaryColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Title & Year
              Text(
                title,
                style: TextStyle(
                  color: textPrimaryColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _displayYear,
                style: TextStyle(
                  color: textSecondaryColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),

              // 3x4 Grid of 12 Months
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 12,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 24,
                  childAspectRatio: 0.82,
                ),
                itemBuilder: (context, monthIndex) {
                  final monthName = _months[monthIndex];
                  return _buildMonthBlock(
                    context,
                    theme,
                    monthIndex,
                    monthName,
                    isDark,
                  );
                },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthBlock(
    BuildContext context,
    ThemeData theme,
    int monthIndex,
    String monthName,
    bool isDark,
  ) {
    final textPrimaryColor = theme.colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          monthName,
          style: TextStyle(
            color: textPrimaryColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tileSize = (constraints.maxWidth - (6 * 3.0)) / 7;
              final yearNumber =
                  int.tryParse(_displayYear) ?? DateTime.now().year;
              final firstWeekday =
                  DateTime(yearNumber, monthIndex + 1, 1).weekday - 1;
              final daysInMonth = DateTime(yearNumber, monthIndex + 2, 0).day;
              final levelByDate = {
                for (final activity in dailyActivity)
                  '${activity.date.year}-${activity.date.month}-${activity.date.day}':
                      activity.intensityLevel,
              };
              return Wrap(
                spacing: 3,
                runSpacing: 3,
                children: List.generate(42, (cellIndex) {
                  final day = cellIndex - firstWeekday + 1;
                  if (day < 1 || day > daysInMonth) {
                    return SizedBox(
                      width: tileSize.clamp(6.0, 14.0),
                      height: tileSize.clamp(6.0, 14.0),
                    );
                  }
                  final level =
                      levelByDate['$yearNumber-${monthIndex + 1}-$day'] ?? 0;
                  return Container(
                    width: tileSize.clamp(6.0, 14.0),
                    height: tileSize.clamp(6.0, 14.0),
                    decoration: BoxDecoration(
                      color: _getHeatmapColor(theme, level, isDark),
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getHeatmapColor(ThemeData theme, int level, bool isDark) {
    if (level == 0) {
      return isDark
          ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35)
          : theme.colorScheme.outline.withValues(alpha: 0.15);
    }
    return theme.colorScheme.primary.withValues(
      alpha: const [0.0, 0.25, 0.45, 0.7, 1.0][level],
    );
  }
}
