import '../../../../core/notifications/push_notification_service.dart';
import '../../domain/models/notification_item.dart';
import '../../../auth/data/auth_service.dart';

/// Repository for managing app notifications.
class NotificationRepository {
  final PushNotificationService _pushService = PushNotificationService();

  /// Fetches notifications from received push notifications and backend history.
  Future<List<NotificationItem>> getNotifications({String? userId}) async {
    final List<NotificationItem> items = [];
    userId ??= AuthService().currentUser?.id;

    // Attempt to pull real background/received notifications from PushNotificationService
    try {
      if (userId != null && userId.isNotEmpty) {
        final remotePayloads = await _pushService.fetchNotificationHistory(
          userId,
        );
        if (remotePayloads.isNotEmpty) {
          items.addAll(remotePayloads.map(NotificationItem.fromPushPayload));
        }
      }
      final realPayloads = _pushService.receivedNotifications;
      if (realPayloads.isNotEmpty) {
        for (final payload in realPayloads) {
          if (!items.any((item) => item.id == payload.id)) {
            items.add(NotificationItem.fromPushPayload(payload));
          }
        }
      }
    } catch (_) {}

    // Sort newest first
    items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  Future<void> setRead(String id, bool isRead) =>
      _pushService.updateReadStatus(id, isRead);

  Future<void> delete(String id) => _pushService.removeNotification(id);

  Future<void> clear() => _pushService.clearHistory();

  Future<void> restore(NotificationItem item) =>
      _pushService.addLocalNotification(
        PushNotificationPayload(
          id: item.id,
          title: item.title,
          body: item.message,
          data: item.extraData ?? const {},
          receivedAt: item.timestamp,
          isRead: item.isRead,
        ),
      );
}
