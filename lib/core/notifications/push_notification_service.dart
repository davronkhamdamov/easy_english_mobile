import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../network/api_client.dart';

/// Top-level background message handler required by Firebase Messaging
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint(
    "Handling background message: ${message.messageId} - ${message.notification?.title}",
  );
}

class PushNotificationPayload {
  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime receivedAt;
  final bool isRead;

  PushNotificationPayload({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.receivedAt,
    this.isRead = false,
  });

  factory PushNotificationPayload.fromRemoteMessage(RemoteMessage message) {
    return PushNotificationPayload(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title:
          message.notification?.title ??
          message.data['title'] ??
          'Notification',
      body: message.notification?.body ?? message.data['body'] ?? '',
      data: message.data,
      receivedAt: DateTime.now(),
    );
  }

  factory PushNotificationPayload.fromJson(Map<String, dynamic> json) {
    return PushNotificationPayload(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      data: json['payload'] is Map
          ? Map<String, dynamic>.from(json['payload'])
          : {},
      receivedAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),
      isRead: json['status'] == 'read',
    );
  }
}

class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;
  final ApiClient _apiClient = ApiClient();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _historyStoragePrefix = 'notification_history_v1';
  static const String _topicsStoragePrefix = 'notification_topics_v1';
  static const String _hiddenStoragePrefix = 'notification_hidden_ids_v1';

  /// Local notifications plugin for displaying foreground notifications
  /// and creating the Android notification channel.
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Android notification channel — must match the ID in AndroidManifest.xml.
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  String? _fcmToken;
  bool _isInitialized = false;

  final StreamController<PushNotificationPayload>
  _foregroundNotificationController =
      StreamController<PushNotificationPayload>.broadcast();

  final List<PushNotificationPayload> _receivedNotifications = [];
  final Set<String> _hiddenNotificationIds = {};
  String? _activeAccountId;
  int _accountGeneration = 0;
  bool _accountLoaded = false;
  Future<void>? _accountLoadFuture;
  final Map<String, bool> _topicSubscriptions = {
    'study_reminders': true,
    'ielts_tips': true,
    'exam_alerts': true,
    'daily_streak': true,
  };

  Stream<PushNotificationPayload> get onNotificationReceived =>
      _foregroundNotificationController.stream;

  List<PushNotificationPayload> get receivedNotifications =>
      List.unmodifiable(_receivedNotifications);

  Map<String, bool> get topicSubscriptions =>
      Map.unmodifiable(_topicSubscriptions);
  String? get fcmToken => _fcmToken;
  bool get isInitialized => _isInitialized;

  /// Initialize Firebase Push Notifications and register listeners
  Future<void> initialize({String? userId}) async {
    if (_isInitialized) {
      await setAccount(userId);
      return;
    }

    try {
      await setAccount(userId);
      // Request permissions
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint(
        'Push Notification Authorization Status: ${settings.authorizationStatus}',
      );

      // ── Create the Android notification channel ──
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(_channel);

      // Initialize flutter_local_notifications
      const androidInit = AndroidInitializationSettings('ic_easy_english_mark');
      const darwinInit = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );
      await _localNotifications.initialize(settings: initSettings);

      // Request POST_NOTIFICATIONS permission on Android 13+ (API 33+)
      if (defaultTargetPlatform == TargetPlatform.android) {
        final granted = await androidPlugin?.requestNotificationsPermission();
        debugPrint('Android POST_NOTIFICATIONS permission granted: $granted');
      }

      // Enable foreground notification presentation for iOS
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      // Register background handler
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // Get FCM Token (waiting for APNs token first on iOS)
      try {
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          String? apnsToken = await _messaging.getAPNSToken();
          if (apnsToken == null) {
            // Wait briefly for APNs token to be populated by the OS
            for (int i = 0; i < 3; i++) {
              await Future.delayed(const Duration(seconds: 1));
              apnsToken = await _messaging.getAPNSToken();
              if (apnsToken != null) break;
            }
          }

          if (apnsToken != null) {
            _fcmToken = await _messaging.getToken();
          } else {
            debugPrint(
              'APNs Token is null (iOS Simulator detected or APNs key pending in Firebase)',
            );
            _fcmToken = null;
          }
        } else {
          _fcmToken = await _messaging.getToken();
        }
      } catch (_) {
        debugPrint('Failed to get a Firebase messaging token');
        _fcmToken = null;
      }

      // Listen for token refreshes
      _messaging.onTokenRefresh.listen((newToken) async {
        _fcmToken = newToken;
        final accountId = _activeAccountId;
        if (accountId != null) {
          await registerDeviceToken(userId: accountId, deviceToken: newToken);
        }
      });

      // Handle Foreground Notifications
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (_activeAccountId == null) return;
        final payload = PushNotificationPayload.fromRemoteMessage(message);
        _addReceived(payload);

        // Show as a system notification when the app is in the foreground
        final notification = message.notification;
        if (notification != null) {
          _localNotifications.show(
            id: notification.hashCode,
            title: notification.title,
            body: notification.body,
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                _channel.id,
                _channel.name,
                channelDescription: _channel.description,
                importance: Importance.high,
                priority: Priority.high,
              ),
              iOS: const DarwinNotificationDetails(),
            ),
          );
        }
      });

      // Handle App Launch / Background Click
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (_activeAccountId == null) return;
        final payload = PushNotificationPayload.fromRemoteMessage(message);
        _addReceived(payload);
      });

      // Check initial message if launched from terminated state
      RemoteMessage? initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null && _activeAccountId != null) {
        final payload = PushNotificationPayload.fromRemoteMessage(
          initialMessage,
        );
        _addReceived(payload);
      }

      // Default topic subscriptions
      for (final topic in _topicSubscriptions.keys) {
        if (_topicSubscriptions[topic] == true) {
          await subscribeToTopic(topic);
        }
      }
    } catch (e) {
      debugPrint('Error initializing PushNotificationService: $e');
    }
    _isInitialized = true;

    // Authentication may have completed while push was initializing.
    final accountId = _activeAccountId;
    final token = _fcmToken;
    if (accountId != null && token != null) {
      await registerDeviceToken(userId: accountId, deviceToken: token);
    }
  }

  /// Register FCM Device Token with Go Gateway (`POST /api/v1/notifications/devices`)
  Future<bool> registerDeviceToken({
    required String userId,
    required String deviceToken,
    String platform = 'android',
  }) async {
    try {
      final response = await _apiClient.post('/api/v1/notifications/devices', {
        'user_id': userId,
        'device_token': deviceToken,
        'platform': platform,
      });
      return response.statusCode == 200;
    } catch (_) {
      debugPrint('Failed to register device token with backend');
      return false;
    }
  }

  /// Toggle topic subscription
  Future<bool> toggleTopic(String topic, bool enable) async {
    if (!_topicSubscriptions.containsKey(topic)) return false;
    final generation = _accountGeneration;
    final success = enable
        ? await subscribeToTopic(topic)
        : await unsubscribeFromTopic(topic);
    if (!success || generation != _accountGeneration) return false;
    await _persistTopics();
    return true;
  }

  /// Subscribe to FCM Topic
  Future<bool> subscribeToTopic(String topic) async {
    final generation = _accountGeneration;
    try {
      await _messaging.subscribeToTopic(topic);
      if (generation == _accountGeneration) _topicSubscriptions[topic] = true;
      return true;
    } catch (e) {
      debugPrint('Failed to subscribe to topic $topic: $e');
      if (generation == _accountGeneration) _topicSubscriptions[topic] = false;
      return false;
    }
  }

  /// Unsubscribe from FCM Topic
  Future<bool> unsubscribeFromTopic(String topic) async {
    final generation = _accountGeneration;
    try {
      await _messaging.unsubscribeFromTopic(topic);
      if (generation == _accountGeneration) _topicSubscriptions[topic] = false;
      return true;
    } catch (e) {
      debugPrint('Failed to unsubscribe from topic $topic: $e');
      return false;
    }
  }

  /// Fetch user notifications history from Go Gateway (`GET /api/v1/notifications/user/{userID}`)
  Future<List<PushNotificationPayload>> fetchNotificationHistory(
    String userId,
  ) async {
    if (_activeAccountId != userId) return const [];
    final generation = _accountGeneration;
    await _accountLoadFuture;
    if (generation != _accountGeneration) return const [];
    try {
      final response = await _apiClient.get(
        '/api/v1/notifications/user/$userId',
      );
      if (generation != _accountGeneration) return const [];
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List notifs = data['notifications'] ?? [];
        final remote = notifs
            .whereType<Map>()
            .map(
              (n) => PushNotificationPayload.fromJson(
                Map<String, dynamic>.from(n),
              ),
            )
            .toList();
        await _mergeHistory(remote);
        return generation == _accountGeneration
            ? receivedNotifications
            : const [];
      }
    } catch (e) {
      debugPrint('Failed to fetch notification history: $e');
    }
    return generation == _accountGeneration ? receivedNotifications : const [];
  }

  Future<void> addLocalNotification(
    PushNotificationPayload notification,
  ) async {
    final generation = _accountGeneration;
    _hiddenNotificationIds.remove(notification.id);
    await _persistHiddenIds();
    if (generation != _accountGeneration) return;
    _addReceived(notification);
    await _persistHistory();
  }

  /// Switches the in-memory inbox and persisted preferences to one account.
  /// Each account receives its own storage namespace so sessions cannot leak.
  Future<void> setAccount(
    String? userId, {
    bool unregisterDevice = true,
    bool clearCachedData = false,
  }) async {
    if (_accountLoaded && _activeAccountId == userId && !clearCachedData) {
      await _accountLoadFuture;
      return;
    }
    final generation = ++_accountGeneration;

    if (_activeAccountId != null && _isInitialized) {
      final oldToken = _fcmToken;
      _activeAccountId = null;
      _fcmToken = null;
      if (oldToken != null && userId == null && unregisterDevice) {
        try {
          await _apiClient.post('/api/v1/notifications/devices/unregister', {
            'device_token': oldToken,
          });
        } catch (_) {
          debugPrint('Failed to unregister the previous messaging token');
        }
      }
      try {
        await _messaging.deleteToken();
      } catch (_) {
        debugPrint('Failed to invalidate the Firebase messaging token');
      }
    }

    if (generation != _accountGeneration) return;
    _activeAccountId = userId;
    _accountLoaded = true;
    _receivedNotifications.clear();
    _hiddenNotificationIds.clear();
    _topicSubscriptions
      ..clear()
      ..addAll({
        'study_reminders': true,
        'ielts_tips': true,
        'exam_alerts': true,
        'daily_streak': true,
      });
    final loadFuture = () async {
      if (clearCachedData) {
        await _clearCachedData();
      } else {
        await _restoreLocalState(generation);
      }

      if (_isInitialized &&
          userId != null &&
          generation == _accountGeneration) {
        if (_fcmToken == null) {
          try {
            final token = await _messaging.getToken();
            if (generation != _accountGeneration) return;
            _fcmToken = token;
          } catch (_) {
            debugPrint('Failed to refresh the Firebase messaging token');
          }
        }
        final token = _fcmToken;
        if (token != null && _activeAccountId == userId) {
          await registerDeviceToken(userId: userId, deviceToken: token);
        }
        if (generation != _accountGeneration) return;
        for (final entry in _topicSubscriptions.entries.toList()) {
          if (generation != _accountGeneration) return;
          if (entry.value) {
            await subscribeToTopic(entry.key);
          } else {
            await unsubscribeFromTopic(entry.key);
          }
        }
      }
    }();
    _accountLoadFuture = loadFuture;
    try {
      await loadFuture;
    } finally {
      if (identical(_accountLoadFuture, loadFuture)) _accountLoadFuture = null;
    }
  }

  String _accountStorageKey(String prefix) {
    final accountKey = _activeAccountId == null
        ? 'anonymous'
        : base64Url.encode(utf8.encode(_activeAccountId!)).replaceAll('=', '');
    return '${prefix}_$accountKey';
  }

  void _addReceived(PushNotificationPayload notification) {
    _receivedNotifications.removeWhere((item) => item.id == notification.id);
    _receivedNotifications.insert(0, notification);
    unawaited(_persistHistory());
    _foregroundNotificationController.add(notification);
  }

  Future<void> updateReadStatus(String id, bool isRead) async {
    final index = _receivedNotifications.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final item = _receivedNotifications[index];
    _receivedNotifications[index] = PushNotificationPayload(
      id: item.id,
      title: item.title,
      body: item.body,
      data: item.data,
      receivedAt: item.receivedAt,
      isRead: isRead,
    );
    await _persistHistory();
  }

  Future<void> removeNotification(String id) async {
    final generation = _accountGeneration;
    _receivedNotifications.removeWhere((item) => item.id == id);
    _hiddenNotificationIds.add(id);
    await _persistHiddenIds();
    if (generation == _accountGeneration) await _persistHistory();
  }

  Future<void> clearHistory() async {
    final generation = _accountGeneration;
    _hiddenNotificationIds.addAll(
      _receivedNotifications.map((item) => item.id),
    );
    _receivedNotifications.clear();
    await _persistHiddenIds();
    if (generation == _accountGeneration) await _persistHistory();
  }

  Future<void> _clearCachedData() async {
    try {
      final keys = (await _storage.readAll()).keys.toList();
      for (final key in keys) {
        if (key.startsWith('${_historyStoragePrefix}_') ||
            key.startsWith('${_topicsStoragePrefix}_') ||
            key.startsWith('${_hiddenStoragePrefix}_')) {
          try {
            await _storage.delete(key: key);
          } catch (_) {
            debugPrint('Failed to clear a cached notification entry');
          }
        }
      }
    } catch (_) {
      debugPrint('Failed to clear cached notification data');
    }
    try {
      await _localNotifications.cancelAll();
    } catch (_) {
      debugPrint('Failed to clear displayed notifications');
    }
  }

  Future<void> _restoreLocalState(int generation) async {
    try {
      final history = await _storage.read(
        key: _accountStorageKey(_historyStoragePrefix),
      );
      if (generation != _accountGeneration) return;
      if (history != null) {
        final decoded = jsonDecode(history);
        if (decoded is List) {
          _receivedNotifications
            ..clear()
            ..addAll(
              decoded.whereType<Map>().map(
                (item) => PushNotificationPayload.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              ),
            );
        }
      }
      final topics = await _storage.read(
        key: _accountStorageKey(_topicsStoragePrefix),
      );
      if (generation != _accountGeneration) return;
      if (topics != null) {
        final decoded = jsonDecode(topics);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            if (_topicSubscriptions.containsKey(entry.key) &&
                entry.value is bool) {
              _topicSubscriptions[entry.key] = entry.value as bool;
            }
          }
        }
      }
      final hiddenIds = await _storage.read(
        key: _accountStorageKey(_hiddenStoragePrefix),
      );
      if (generation != _accountGeneration) return;
      if (hiddenIds != null) {
        final decoded = jsonDecode(hiddenIds);
        if (decoded is List) {
          _hiddenNotificationIds.addAll(decoded.whereType<String>());
        }
        _receivedNotifications.removeWhere(
          (item) => _hiddenNotificationIds.contains(item.id),
        );
      }
    } catch (e) {
      debugPrint('Could not restore notification settings: $e');
    }
  }

  Future<void> _persistHistory() async {
    try {
      await _storage.write(
        key: _accountStorageKey(_historyStoragePrefix),
        value: jsonEncode(
          _receivedNotifications
              .map(
                (item) => {
                  'id': item.id,
                  'title': item.title,
                  'body': item.body,
                  'payload': item.data,
                  'created_at': item.receivedAt.toIso8601String(),
                  'status': item.isRead ? 'read' : 'unread',
                },
              )
              .toList(),
        ),
      );
    } catch (e) {
      debugPrint('Could not persist notification history: $e');
    }
  }

  Future<void> _mergeHistory(List<PushNotificationPayload> items) async {
    final merged = <String, PushNotificationPayload>{
      for (final item in _receivedNotifications) item.id: item,
    };
    for (final item in items) {
      if (_hiddenNotificationIds.contains(item.id)) continue;
      final existing = merged[item.id];
      merged[item.id] = existing == null
          ? item
          : PushNotificationPayload(
              id: item.id,
              title: item.title,
              body: item.body,
              data: item.data,
              receivedAt: item.receivedAt,
              isRead: existing.isRead || item.isRead,
            );
    }
    _receivedNotifications
      ..clear()
      ..addAll(
        merged.values.toList()
          ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt)),
      );
    await _persistHistory();
  }

  Future<void> _persistTopics() async {
    try {
      await _storage.write(
        key: _accountStorageKey(_topicsStoragePrefix),
        value: jsonEncode(_topicSubscriptions),
      );
    } catch (e) {
      debugPrint('Could not persist notification topics: $e');
    }
  }

  Future<void> _persistHiddenIds() async {
    try {
      await _storage.write(
        key: _accountStorageKey(_hiddenStoragePrefix),
        value: jsonEncode(_hiddenNotificationIds.toList()),
      );
    } catch (e) {
      debugPrint('Could not persist hidden notifications: $e');
    }
  }
}
