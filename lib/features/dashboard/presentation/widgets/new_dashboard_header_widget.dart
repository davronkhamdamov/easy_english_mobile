import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/auth_service.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../notification/presentation/notifications_screen.dart';
import '../../../../core/notifications/push_notification_service.dart';

/// Top header widget for the New Dashboard canvas.
/// Automatically pulls user name and avatar picture from the active Profile session.
class NewDashboardHeaderWidget extends StatefulWidget {
  final String? userName;
  final String? avatarUrl;
  final VoidCallback? onNotificationTap;
  final bool hasUnreadNotifications;

  const NewDashboardHeaderWidget({
    super.key,
    this.userName,
    this.avatarUrl,
    this.onNotificationTap,
    this.hasUnreadNotifications = false,
  });

  @override
  State<NewDashboardHeaderWidget> createState() =>
      _NewDashboardHeaderWidgetState();
}

class _NewDashboardHeaderWidgetState extends State<NewDashboardHeaderWidget> {
  final PushNotificationService _pushService = PushNotificationService();
  late bool _hasUnreadNotifications;
  StreamSubscription<PushNotificationPayload>? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    _hasUnreadNotifications =
        widget.hasUnreadNotifications ||
        _pushService.receivedNotifications.any((item) => !item.isRead);
    _notificationSubscription = _pushService.onNotificationReceived.listen((_) {
      if (mounted) setState(() => _hasUnreadNotifications = true);
    });
    final userId = AuthService().currentUser?.id;
    if (userId != null) {
      _pushService.fetchNotificationHistory(userId).then((items) {
        if (mounted) {
          setState(
            () => _hasUnreadNotifications = items.any((item) => !item.isRead),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }

  Future<void> _openNotifications(BuildContext context) async {
    if (widget.onNotificationTap != null) {
      widget.onNotificationTap!();
    } else {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()));
    }
    if (mounted) {
      setState(
        () => _hasUnreadNotifications = _pushService.receivedNotifications.any(
          (item) => !item.isRead,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<UserEntity?>(
    valueListenable: AuthService.instance.userChanges,
    builder: (context, user, _) => _buildHeader(context, user),
  );

  Widget _buildHeader(BuildContext context, UserEntity? user) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveName =
        (widget.userName != null && widget.userName!.isNotEmpty)
        ? widget.userName!
        : (user?.displayName != null && user!.displayName.isNotEmpty)
        ? user.displayName
        : (user?.fullName != null && user!.fullName.isNotEmpty)
        ? user.fullName
        : 'Student';

    final effectiveAvatarUrl =
        widget.avatarUrl ?? user?.photoURL ?? user?.avatarUrl;

    Widget avatarWidget;
    if (effectiveAvatarUrl != null && effectiveAvatarUrl.isNotEmpty) {
      avatarWidget = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: theme.colorScheme.outline.withValues(
              alpha: isDark ? 0.2 : 0.15,
            ),
            width: 1.5,
          ),
        ),
        child: ClipOval(
          child: Image.network(
            effectiveAvatarUrl,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => CircleAvatar(
              radius: 22,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              child: Text(
                effectiveName.isNotEmpty ? effectiveName[0].toUpperCase() : 'R',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      avatarWidget = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: theme.colorScheme.outline.withValues(
              alpha: isDark ? 0.2 : 0.15,
            ),
            width: 1.5,
          ),
        ),
        child: CircleAvatar(
          radius: 22,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          child: Text(
            effectiveName.isNotEmpty ? effectiveName[0].toUpperCase() : 'R',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: Row(
        children: [
          // Left: User Avatar (Photo from profile session or fallback initial)
          avatarWidget,
          const SizedBox(width: 14),

          // Center: Single-line "Hello, NAME" (nothing below it)
          Expanded(
            child: Text(
              'Hello, $effectiveName',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Right: Circular Notification Bell Icon Button
          Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: () => _openNotifications(context),
              customBorder: const CircleBorder(),
              child: Semantics(
                button: true,
                label: _hasUnreadNotifications
                    ? 'Notifications, unread items available'
                    : 'Notifications',
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.4,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(
                        alpha: isDark ? 0.2 : 0.15,
                      ),
                      width: 1,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 22,
                        color: theme.colorScheme.onSurface,
                      ),
                      if (_hasUnreadNotifications)
                        Positioned(
                          top: 9,
                          right: 9,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: theme.colorScheme.surface,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
