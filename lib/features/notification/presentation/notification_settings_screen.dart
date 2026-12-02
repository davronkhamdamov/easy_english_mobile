import 'package:flutter/material.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../design_system/components/snackbar/ds_snackbar.dart';
import '../../auth/data/auth_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  final String? userId;

  const NotificationSettingsScreen({super.key, this.userId});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final PushNotificationService _pushService = PushNotificationService();
  final Map<String, bool> _topicValues = {};
  final Set<String> _pendingTopics = {};

  @override
  void initState() {
    super.initState();
    _initPush();
  }

  Future<void> _initPush() async {
    final userId = widget.userId ?? AuthService().currentUser?.id;
    await _pushService.initialize(userId: userId);
    if (mounted) {
      setState(() {
        _topicValues.addAll(_pushService.topicSubscriptions);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          'Push Notifications',
          style: TextStyle(
            color: textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notification preferences',
              style: TextStyle(
                color: textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose which updates you’d like to receive.',
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Column(
                  children: [
                    _buildTopicTile(
                      title: 'Daily Study Reminders',
                      subtitle:
                          'Spaced repetition drills & daily vocabulary practice',
                      icon: Icons.alarm_on_rounded,
                      topicKey: 'study_reminders',
                    ),
                    _buildDivider(isDark),
                    _buildTopicTile(
                      title: 'IELTS AI Tips & Strategy',
                      subtitle: 'Speaking and writing tips for your practice',
                      icon: Icons.lightbulb_outline_rounded,
                      topicKey: 'ielts_tips',
                    ),
                    _buildDivider(isDark),
                    _buildTopicTile(
                      title: 'Mock Exam & Diagnostic Alerts',
                      subtitle:
                          'Countdown reminders for scheduled practice tests',
                      icon: Icons.timer_rounded,
                      topicKey: 'exam_alerts',
                    ),
                    _buildDivider(isDark),
                    _buildTopicTile(
                      title: 'Daily Streak Safeguard',
                      subtitle:
                          'Notifications when your streak is about to reset',
                      icon: Icons.local_fire_department_rounded,
                      topicKey: 'daily_streak',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(bool isDark) => Divider(
    height: 1,
    thickness: 1,
    indent: 64,
    endIndent: 16,
    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
  );

  Widget _buildTopicTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required String topicKey,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final isEnabled =
        _topicValues[topicKey] ??
        _pushService.topicSubscriptions[topicKey] ??
        true;
    final isPending = _pendingTopics.contains(topicKey);

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: isPending ? null : () => _setTopic(topicKey, title, !isEnabled),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 19,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 48,
                height: 42,
                child: Center(
                  child: isPending
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        )
                      : Transform.scale(
                          scale: 0.84,
                          child: Switch(
                            value: isEnabled,
                            onChanged: (value) =>
                                _setTopic(topicKey, title, value),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _setTopic(String topicKey, String title, bool value) async {
    final previousValue =
        _topicValues[topicKey] ??
        _pushService.topicSubscriptions[topicKey] ??
        true;
    setState(() {
      _topicValues[topicKey] = value;
      _pendingTopics.add(topicKey);
    });

    final updated = await _pushService.toggleTopic(topicKey, value);
    if (!mounted) return;
    setState(() {
      _pendingTopics.remove(topicKey);
      if (!updated) _topicValues[topicKey] = previousValue;
    });
    DSSnackbar.show(
      context,
      message: updated
          ? (value ? 'Subscribed to $title' : 'Unsubscribed from $title')
          : 'Could not update $title. Check your connection and try again.',
      variant: updated ? DSSnackbarVariant.success : DSSnackbarVariant.danger,
    );
  }
}
