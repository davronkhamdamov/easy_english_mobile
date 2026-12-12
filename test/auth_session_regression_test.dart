import 'dart:async';
import 'dart:convert';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/core/notifications/push_notification_service.dart';
import 'package:easy_english/features/auth/data/auth_service.dart';
import 'package:easy_english/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:easy_english/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:easy_english/features/auth/data/models/auth_session_model.dart';
import 'package:easy_english/features/auth/data/models/user_model.dart';
import 'package:easy_english/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:easy_english/features/auth/domain/entities/auth_session.dart';
import 'package:easy_english/features/auth/domain/entities/user_entity.dart';
import 'package:easy_english/features/auth/domain/repositories/auth_repository.dart';
import 'package:easy_english/features/auth/presentation/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FailingFirebaseSource implements FirebaseAuthDataSource {
  bool failAppleRevocation = false;
  bool appleAuthorizationRevoked = false;

  @override
  User? get currentUser => null;

  @override
  Future<UserCredential?> signInWithGoogle() async => null;

  @override
  Future<UserCredential?> signInWithApple() async => null;

  @override
  Future<void> revokeAppleAuthorization() async {
    if (failAppleRevocation) throw StateError('Apple unavailable');
    appleAuthorizationRevoked = true;
  }

  @override
  Future<void> signOut() async => throw StateError('Provider unavailable');
}

class _DeletionRemote implements AuthRemoteDataSource {
  _DeletionRemote(this.firebase);

  final _FailingFirebaseSource firebase;
  bool deleted = false;

  @override
  Future<void> deleteAccount() async {
    expect(firebase.appleAuthorizationRevoked, isTrue);
    deleted = true;
  }

  @override
  Future<AuthSessionModel> exchangeFirebaseToken(String idToken) =>
      throw StateError('Canceled sign-in must not exchange a token');

  @override
  Future<AuthSessionModel> signInForAppReview(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<UserModel?> getAppReviewUser() async => null;
}

class _SessionRepository implements AuthRepository {
  UserEntity? user;
  _SessionRepository(this.user);

  @override
  UserEntity? getCurrentUser() => user;

  @override
  Future<AuthSession?> signInWithGoogle() async => null;

  @override
  Future<AuthSession?> signInWithApple() async => null;

  @override
  Future<AuthSession> signInForAppReview(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<UserEntity?> getAppReviewUser() async => user;

  @override
  Future<void> signOut() async => user = null;

  @override
  Future<void> deleteAccount() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test(
    'App Review sign-in uses the password endpoint and marks the session',
    () async {
      final api = ApiClient();
      final source = AuthRemoteDataSourceImpl(apiClient: api);
      final session = await http.runWithClient(
        () => source.signInForAppReview(
          ' reviewer@example.com ',
          'test-password',
        ),
        () => MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/login');
          expect(jsonDecode(request.body), {
            'email': 'reviewer@example.com',
            'password': 'test-password',
          });
          return http.Response(
            jsonEncode({
              'access_token': 'access',
              'refresh_token': 'refresh',
              'user': {'id': 'review-user', 'email': 'reviewer@example.com'},
            }),
            200,
          );
        }),
      );
      expect(session.user.id, 'review-user');
      expect(await api.getUserId(), 'review-user');
      expect(await api.isAppReviewSession(), isTrue);
      await api.clearTokens();
      expect(await api.isAppReviewSession(), isFalse);
    },
  );

  test(
    'an App Review session cannot restore a different backend user',
    () async {
      final api = ApiClient();
      final service = AuthService(
        repository: _SessionRepository(
          const UserEntity(
            id: 'other-user',
            email: 'reviewer@example.com',
            fullName: 'Reviewer',
            role: 'user',
          ),
        ),
      );
      addTearDown(() => AuthService(repository: AuthRepositoryImpl()));
      final payload = base64Url.encode(
        utf8.encode(
          jsonEncode({
            'exp':
                DateTime.now()
                    .add(const Duration(hours: 1))
                    .millisecondsSinceEpoch ~/
                1000,
          }),
        ),
      );
      await api.saveTokens(
        accessToken: 'header.$payload.signature',
        userId: 'review-user',
        appReviewSession: true,
      );
      expect(await service.checkAuth(), isFalse);
      expect(await api.isAppReviewSession(), isFalse);
    },
  );

  testWidgets(
    'Android shows retry feedback when Google returns without a session',
    (tester) async {
      AuthService(repository: _SessionRepository(null));
      addTearDown(() {
        AuthService(repository: AuthRepositoryImpl());
      });

      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      final googleButton = find.text('Continue with Google');
      await tester.ensureVisible(googleButton);
      await tester.tap(googleButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Google sign-in didn’t finish. Please try again.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );

  testWidgets(
    'iOS login opens the review account form and validates both fields',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      final review = find.text('App Review sign-in');
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
      final password = find.widgetWithText(TextFormField, 'Password');
      expect(password, findsOneWidget);
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: password,
                matching: find.byType(EditableText),
              ),
            )
            .obscureText,
        isTrue,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your review account email.'), findsOneWidget);
      expect(find.text('Enter your review account password.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  test('canceling Apple sign-in does not exchange a token', () async {
    final firebase = _FailingFirebaseSource();
    final repository = AuthRepositoryImpl(
      firebaseAuthDataSource: firebase,
      authRemoteDataSource: _DeletionRemote(firebase),
    );

    expect(await repository.signInWithApple(), isNull);
  });

  test('deletion waits for Apple authorization revocation', () async {
    final firebase = _FailingFirebaseSource()..failAppleRevocation = true;
    final remote = _DeletionRemote(firebase);
    final repository = AuthRepositoryImpl(
      firebaseAuthDataSource: firebase,
      authRemoteDataSource: remote,
    );

    await expectLater(repository.deleteAccount(), throwsStateError);
    expect(remote.deleted, isFalse);
    firebase.failAppleRevocation = false;
    await repository.deleteAccount();
    expect(remote.deleted, isTrue);
  });

  test('provider sign-out failure still clears backend credentials', () async {
    final api = ApiClient();
    await api.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      userId: 'account',
    );
    final repository = AuthRepositoryImpl(
      firebaseAuthDataSource: _FailingFirebaseSource(),
      apiClient: api,
    );

    await expectLater(repository.signOut(), throwsStateError);
    expect(await api.getAccessToken(), isNull);
    expect(await api.getRefreshToken(), isNull);
    expect(await api.getUserId(), isNull);
  });

  test('missing Firebase session clears stale backend credentials', () async {
    final api = ApiClient();
    await api.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      userId: 'previous-account',
    );
    final service = AuthService(repository: _SessionRepository(null));

    expect(await service.checkAuth(), isFalse);
    expect(service.authStatus.value, AuthStatus.unauthenticated);
    expect(service.currentUser, isNull);
    expect(await api.getAccessToken(), isNull);
    expect(await api.getRefreshToken(), isNull);
    expect(await api.getUserId(), isNull);
  });

  test(
    'missing backend session clears the remaining provider session',
    () async {
      final repository = _SessionRepository(
        const UserEntity(
          id: 'account',
          email: 'test@example.com',
          fullName: 'Test',
          role: 'student',
        ),
      );
      final service = AuthService(repository: repository);

      expect(await service.checkAuth(), isFalse);
      expect(repository.user, isNull);
      expect(service.currentUser, isNull);
      expect(service.authStatus.value, AuthStatus.unauthenticated);
    },
  );

  test('sign-in keeps a cached push token in device registration', () async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    const messaging = MethodChannel('plugins.flutter.io/firebase_messaging');
    const localNotifications = MethodChannel(
      'dexterous.com/flutter/local_notifications',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final tokenCached = Completer<void>();
    final finishInitialization = Completer<void>();
    messenger.setMockMethodCallHandler(messaging, (call) async {
      if (call.method == 'Messaging#getInitialMessage') {
        tokenCached.complete();
        await finishInitialization.future;
        return null;
      }
      return switch (call.method) {
        'Messaging#requestPermission' => <String, int>{
          'authorizationStatus': 1,
        },
        'Messaging#getToken' => {'token': 'cached-push-token'},
        _ => null,
      };
    });
    messenger.setMockMethodCallHandler(localNotifications, (call) async {
      return switch (call.method) {
        'initialize' || 'requestNotificationsPermission' => true,
        _ => null,
      };
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(messaging, null);
      messenger.setMockMethodCallHandler(localNotifications, null);
    });

    final pushService = PushNotificationService();
    addTearDown(
      () => http.runWithClient(
        () => pushService.setAccount(null),
        () => MockClient((_) async => http.Response('{}', 200)),
      ),
    );
    final requests = <http.Request>[];
    await http.runWithClient(
      () async {
        final initialization = pushService.initialize();
        try {
          await Future.any([tokenCached.future, initialization]);
          expect(pushService.fcmToken, 'cached-push-token');

          final session = await AuthRemoteDataSourceImpl()
              .exchangeFirebaseToken('firebase-token');
          await pushService.setAccount(session.user.id);
        } finally {
          finishInitialization.complete();
          await initialization;
        }
      },
      () => MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/v1/auth/google') {
          return http.Response(
            '{"access_token":"access","user":{"id":"account"}}',
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );
    expect(requests.map((request) => request.url.path), [
      '/api/v1/auth/google',
      '/api/v1/notifications/devices',
    ]);
    expect(jsonDecode(requests[0].body), {'id_token': 'firebase-token'});
    expect(requests[1].headers['Authorization'], 'Bearer access');
    expect(jsonDecode(requests[1].body), {
      'user_id': 'account',
      'device_token': 'cached-push-token',
      'platform': 'android',
    });
  });
}
