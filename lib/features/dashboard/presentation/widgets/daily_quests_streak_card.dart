import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/achievement_motivation.dart';

/// The type of daily test quest (either Reading or Listening).
enum DailyTestQuestType {
  reading,
  listening,
}

/// A model representing an individual daily quest.
class DailyQuestItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final bool isCompleted;

  const DailyQuestItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.isCompleted = false,
  });

  DailyQuestItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    IconData? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
    bool? isCompleted,
  }) {
    return DailyQuestItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBackgroundColor: iconBackgroundColor ?? this.iconBackgroundColor,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// A dedicated Home Dashboard Card displaying the Daily Quest
/// (scheduled as either 1 reading test OR 1 listening test per day) alongside the user's Daily Streak.
/// Quests cannot be manually checked off; students must open and solve the test to complete it.
class DailyQuestsStreakCard extends StatefulWidget {
  final int streakCount;
  final bool isStreakActiveToday;
  final int streakFreezeCount;
  final List<DayStreakInfo>? weeklyDays;
  final DailyTestQuestType? testType;
  final String? questTitle;
  final String? questSubtitle;
  final bool isCompleted;
  final VoidCallback? onReadingTap;
  final VoidCallback? onListeningTap;
  final VoidCallback? onStreakTap;

  const DailyQuestsStreakCard({
    super.key,
    this.streakCount = 0,
    this.isStreakActiveToday = false,
    this.streakFreezeCount = 0,
    this.weeklyDays,
    this.testType,
    this.questTitle,
    this.questSubtitle,
    this.isCompleted = false,
    this.onReadingTap,
    this.onListeningTap,
    this.onStreakTap,
  });

  @override
  State<DailyQuestsStreakCard> createState() => _DailyQuestsStreakCardState();
}

class _DailyQuestsStreakCardState extends State<DailyQuestsStreakCard> {
  late DailyTestQuestType _currentTestType;

  @override
  void initState() {
    super.initState();
    _currentTestType = widget.testType ?? _resolveTodayTestType();
  }

  @override
  void didUpdateWidget(covariant DailyQuestsStreakCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.testType != null && widget.testType != oldWidget.testType) {
      _currentTestType = widget.testType!;
    }
  }

  /// Determines whether today is a Reading day or a Listening day.
  /// Alternates by day of the month so each day has strictly one assigned test.
  DailyTestQuestType _resolveTodayTestType() {
    final now = DateTime.now();
    return now.day.isEven ? DailyTestQuestType.listening : DailyTestQuestType.reading;
  }

  DailyQuestItem _buildCurrentQuest() {
    final title = widget.questTitle ??
        (_currentTestType == DailyTestQuestType.reading
            ? '1 Reading Test'
            : '1 Listening Test');
    final subtitle = widget.questSubtitle ??
        (_currentTestType == DailyTestQuestType.reading
            ? 'Academic Passage • ~15 mins'
            : 'Section 1 Practice • ~12 mins');

    if (_currentTestType == DailyTestQuestType.reading) {
      return DailyQuestItem(
        id: 'reading',
        title: title,
        subtitle: subtitle,
        icon: Icons.auto_stories_rounded,
        iconColor: AppColors.accentSky,
        iconBackgroundColor: const Color(0x1F0EA5E9),
        isCompleted: widget.isCompleted,
      );
    } else {
      return DailyQuestItem(
        id: 'listening',
        title: title,
        subtitle: subtitle,
        icon: Icons.headphones_rounded,
        iconColor: AppColors.accentPurple,
        iconBackgroundColor: const Color(0x1F8B5CF6),
        isCompleted: widget.isCompleted,
      );
    }
  }

  void _handleQuestTap() {
    if (_currentTestType == DailyTestQuestType.reading) {
      widget.onReadingTap?.call();
    } else {
      widget.onListeningTap?.call();
    }
  }

  List<DayStreakInfo> _getWeeklyDays() {
    if (widget.weeklyDays != null && widget.weeklyDays!.isNotEmpty) {
      return widget.weeklyDays!;
    }

    final now = DateTime.now();
    final todayWeekday = now.weekday; // 1 = Monday, 7 = Sunday
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return List.generate(7, (index) {
      final dayNumber = index + 1;
      final isToday = dayNumber == todayWeekday;
      final isFuture = dayNumber > todayWeekday;

      // When no weekly streak breakdown is provided, only today is marked active if completed
      final isActive = isToday && (widget.isStreakActiveToday || widget.isCompleted);

      return DayStreakInfo(
        day: dayNames[index],
        date: now.subtract(Duration(days: todayWeekday - dayNumber)).toIso8601String().split('T')[0],
        isActive: isActive,
        isToday: isToday,
        isFuture: isFuture,
        isFrozen: false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = theme.colorScheme.surface;
    final textPrimaryColor = theme.colorScheme.onSurface;
    final textSecondaryColor = theme.colorScheme.onSurfaceVariant;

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

    final quest = _buildCurrentQuest();

    return Container(
      key: const Key('daily_quests_streak_card'),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(22),
        border: cardBorder,
        boxShadow: cardShadow,
      ),
      child: Material(
        color: AppColors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Streak & Header Section
              _buildHeaderAndStreak(theme, isDark, textPrimaryColor, textSecondaryColor),
              const SizedBox(height: 16),

              // Weekly Streak Bubbles (Mon - Sun)
              _buildWeeklyStreakTracker(theme, isDark),
              const SizedBox(height: 18),

              // Quest Progress Bar & Header
              _buildQuestsProgressHeader(theme, textPrimaryColor, textSecondaryColor),
              const SizedBox(height: 12),

              // Single Dedicated Quest Tile for Today (Either Reading OR Listening)
              _buildQuestTile(context, quest, theme, isDark, textPrimaryColor, textSecondaryColor),

              // Quest Completed Celebration Banner
              if (widget.isCompleted) ...[
                const SizedBox(height: 10),
                _buildCelebrationBanner(theme, isDark),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Top row with title, motivation subtitle, and Daily Streak pill
  Widget _buildHeaderAndStreak(
    ThemeData theme,
    bool isDark,
    Color textPrimaryColor,
    Color textSecondaryColor,
  ) {
    final effectiveStreakCount = widget.streakCount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Title & Subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Daily Quest',
                    style: TextStyle(
                      color: textPrimaryColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accentOrange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'DAILY',
                      style: TextStyle(
                        color: isDark ? AppColors.accentOrange : const Color(0xFFC2410C),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Solve today\'s test to extend your streak',
                style: TextStyle(
                  color: textSecondaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),

        // Right Streak Pill (Clickable to view Yearly Activity)
        InkWell(
          key: const Key('streak_pill'),
          onTap: widget.onStreakTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.accentOrange.withValues(alpha: 0.16),
                  AppColors.accentAmber.withValues(alpha: 0.22),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accentOrange.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.accentOrange,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '$effectiveStreakCount Days',
                  style: const TextStyle(
                    color: AppColors.accentOrange,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Weekly day indicators showing consistency across Mon-Sun
  Widget _buildWeeklyStreakTracker(ThemeData theme, bool isDark) {
    final days = _getWeeklyDays();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: isDark ? 0.08 : 0.15),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: days.map((dayInfo) => _buildDayBubble(dayInfo, theme, isDark)).toList(),
      ),
    );
  }

  Widget _buildDayBubble(DayStreakInfo dayInfo, ThemeData theme, bool isDark) {
    final bool isActive = dayInfo.isActive;
    final bool isToday = dayInfo.isToday;
    final bool isFrozen = dayInfo.isFrozen;

    Color bubbleBg;
    Border? bubbleBorder;
    Widget iconChild;

    if (isFrozen) {
      bubbleBg = AppColors.accentCyan;
      iconChild = const Icon(
        Icons.ac_unit_rounded,
        color: AppColors.pureWhite,
        size: 14,
      );
    } else if (isActive) {
      bubbleBg = AppColors.accentOrange;
      iconChild = const Icon(
        Icons.local_fire_department_rounded,
        color: AppColors.pureWhite,
        size: 14,
      );
    } else if (isToday) {
      bubbleBg = AppColors.accentOrange.withValues(alpha: 0.18);
      bubbleBorder = Border.all(
        color: AppColors.accentOrange,
        width: 1.5,
      );
      iconChild = const Icon(
        Icons.local_fire_department_rounded,
        color: AppColors.accentOrange,
        size: 13,
      );
    } else {
      bubbleBg = isDark
          ? AppColors.pureWhite.withValues(alpha: 0.06)
          : AppColors.pitchBlack.withValues(alpha: 0.05);
      iconChild = Text(
        dayInfo.day.isNotEmpty ? dayInfo.day[0] : '',
        style: TextStyle(
          color: isDark
              ? AppColors.pureWhite.withValues(alpha: 0.35)
              : AppColors.pitchBlack.withValues(alpha: 0.35),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: bubbleBg,
            shape: BoxShape.circle,
            border: bubbleBorder,
          ),
          child: Center(child: iconChild),
        ),
        const SizedBox(height: 4),
        Text(
          dayInfo.day,
          style: TextStyle(
            color: isToday
                ? (isDark ? AppColors.pureWhite : AppColors.pitchBlack)
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
            fontSize: 10,
            fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Progress header showing "Today's Quest" • "0 of 1 completed" / "1 of 1 completed"
  Widget _buildQuestsProgressHeader(
    ThemeData theme,
    Color textPrimaryColor,
    Color textSecondaryColor,
  ) {
    final completedCount = widget.isCompleted ? 1 : 0;
    final progress = widget.isCompleted ? 1.0 : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Goal',
              style: TextStyle(
                color: textPrimaryColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$completedCount of 1 completed',
              style: TextStyle(
                color: textSecondaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.isCompleted ? AppColors.accentGreen : AppColors.accentOrange,
            ),
          ),
        ),
      ],
    );
  }

  /// The single dedicated quest tile for today.
  /// Tapping the tile or 'Start' launches the test so the student can solve it.
  Widget _buildQuestTile(
    BuildContext context,
    DailyQuestItem quest,
    ThemeData theme,
    bool isDark,
    Color textPrimaryColor,
    Color textSecondaryColor,
  ) {
    final isCompleted = quest.isCompleted;

    return Container(
      key: Key('quest_item_${quest.id}'),
      decoration: BoxDecoration(
        color: isDark
            ? (isCompleted
                ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2)
                : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3))
            : (isCompleted
                ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35)
                : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? AppColors.accentGreen.withValues(alpha: 0.3)
              : theme.colorScheme.outline.withValues(alpha: isDark ? 0.08 : 0.15),
          width: 1,
        ),
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: _handleQuestTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            child: Row(
              children: [
                // Quest Icon Container
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: quest.iconBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    quest.icon,
                    color: quest.iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),

                // Title & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quest.title,
                        style: TextStyle(
                          color: textPrimaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        quest.subtitle,
                        style: TextStyle(
                          color: textSecondaryColor,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Action Pill ("Start" or "Done")
                if (isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: isDark ? AppColors.accentGreen : const Color(0xFF2E6310),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Done',
                          style: TextStyle(
                            color: isDark ? AppColors.accentGreen : const Color(0xFF2E6310),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  InkWell(
                    key: Key('quest_start_${quest.id}'),
                    onTap: _handleQuestTap,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Start',
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: theme.colorScheme.onPrimary,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Banner when the daily quest is finished
  Widget _buildCelebrationBanner(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accentGreen.withValues(alpha: isDark ? 0.15 : 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accentGreen.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Daily quest completed! Streak active for today 🔥',
              style: TextStyle(
                color: isDark ? AppColors.accentGreen : const Color(0xFF1E520A),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
