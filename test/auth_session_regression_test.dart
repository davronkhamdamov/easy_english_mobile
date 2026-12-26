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
import 'package:easy_english/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:easy_english/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:easy_english/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:easy_english/features/profile/presentation/screens/profile_screen.dart';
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
  Future<UserModel?> fetchCurrentUser() async => null;
}

class _SessionRepository implements AuthRepository {
  UserEntity? user;
  UserEntity? savedUser;
  int signOutCalls = 0;
  Future<void> Function()? delete;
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
  Future<UserEntity?> fetchCurrentUser() async => savedUser ?? user;

  @override
  Future<void> signOut() async {
    signOutCalls++;
    user = null;
  }

  @override
  Future<void> deleteAccount() async => await delete?.call();
}

class _ProfileApi extends ApiClient {
  String fullName = 'Saved Name';
  int status = 503;
  String? avatarUrl;
  final edits = <Map<String, dynamic>>[];

  http.Response get _profile => http.Response(
    jsonEncode({
      'id': 'profile-user',
      'full_name': fullName,
      'bio': 'Current bio',
      'avatar_url': ?avatarUrl,
    }),
    200,
  );

  @override
  Future<http.Response> patch(String path, Map<String, dynamic> body) async {
    expect(path, '/api/v1/user/profile');
    edits.add(body);
    if (status != 200) return http.Response('{}', status);
    if (body['full_name'] case final String name) fullName = name;
    if (body.containsKey('avatar_image')) {
      avatarUrl = 'https://example.test/api/v1/user/avatars/avatar';
    }
    return _profile;
  }
}

Future<AuthService> _restoreProfileSession() async {
  const providerUser = UserEntity(
    id: 'firebase-user',
    email: 'learner@example.com',
    fullName: 'Google Name',
    role: 'student',
  );
  final sessions = _SessionRepository(providerUser)
    ..savedUser = const UserEntity(
      id: 'profile-user',
      email: 'learner@example.com',
      fullName: 'Saved Name',
      role: 'student',
    );
  final service = AuthService(repository: sessions);
  addTearDown(() async {
    await service.signOut();
    AuthService(repository: AuthRepositoryImpl());
  });
  final expiry = DateTime.now().add(const Duration(hours: 1));
  final payload = base64Url.encode(
    utf8.encode(jsonEncode({'exp': expiry.millisecondsSinceEpoch ~/ 1000})),
  );
  await ApiClient().saveTokens(
    accessToken: 'header.$payload.signature',
    refreshToken: 'refresh',
    userId: 'profile-user',
  );
  expect(await service.checkAuth(), isTrue);
  return service;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('profile restores and edits the saved name, with retry', (
    tester,
  ) async {
    final service = await _restoreProfileSession();
    final api = _ProfileApi();
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          repository: ProfileRepositoryImpl(
            remoteDatasource: ProfileRemoteDatasource(client: api),
          ),
        ),
      ),
    );
    expect(find.text('Saved Name'), findsOneWidget);
    expect(find.text('Google Name'), findsNothing);
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    final name = find.byType(TextField);
    await tester.enterText(name, '  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(api.edits, isEmpty);

    await tester.enterText(name, '  New Name  ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save your profile. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('  New Name  '), findsOneWidget);
    expect(service.currentUser?.fullName, 'Saved Name');

    api.status = 200;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(api.edits, [
      {'full_name': 'New Name'},
      {'full_name': 'New Name'},
    ]);
    expect(find.text('New Name'), findsOneWidget);
    expect(find.text('Profile saved.'), findsOneWidget);
    expect(service.currentUser?.fullName, 'New Name');
  });

  testWidgets('profile editor previews and saves only the changed avatar', (
    tester,
  ) async {
    final service = await _restoreProfileSession();
    final api = _ProfileApi()..status = 200;
    const image =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ'
        'AAAADUlEQVR4nGMwSpryHwAEGgIoB92dGAAAAABJRU5ErkJggg==';
    final repository = ProfileRepositoryImpl(
      remoteDatasource: ProfileRemoteDatasource(client: api),
    );
    int picks = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => EditProfileScreen(
                    user: service.currentUser!,
                    repository: repository,
                    pickAvatar: () async =>
                        ++picks == 1 ? null : base64Decode(image),
                  ),
                ),
              ),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(api.edits, isEmpty);

    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    expect(api.edits, isEmpty);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileScreen), findsNothing);
    expect(api.edits, [
      {'avatar_image': image},
    ]);
    expect(service.currentUser?.fullName, 'Saved Name');
    expect(service.currentUser?.avatarUrl, api.avatarUrl);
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

  test('push registration and cleanup follow the session', () async {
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

    final repository = _SessionRepository(null);
    final service = AuthService(repository: repository);
    addTearDown(() => AuthService(repository: AuthRepositoryImpl()));
    final api = ApiClient();
    await api.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      userId: 'account',
    );
    service.authStatus.value = AuthStatus.authenticated;
    requests.clear();
    await http.runWithClient(
      () => service.signOut(),
      () => MockClient((request) async {
        requests.add(request);
        return http.Response('', 401);
      }),
    );
    expect(requests.map((request) => request.url.path), [
      '/api/v1/notifications/devices/unregister',
      '/api/v1/auth/refresh',
    ]);
    expect(repository.signOutCalls, 1);
    expect(service.authStatus.value, AuthStatus.unauthenticated);
    expect(await api.getAccessToken(), isNull);

    await api.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      userId: 'account',
    );
    await http.runWithClient(
      () => pushService.setAccount('account'),
      () => MockClient((_) async => http.Response('{}', 200)),
    );
    expect(pushService.fcmToken, 'cached-push-token');
    repository.delete = AuthRemoteDataSourceImpl().deleteAccount;
    service.authStatus.value = AuthStatus.authenticated;
    requests.clear();
    await http.runWithClient(
      () => service.deleteAccount(),
      () => MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/v1/user/account') {
          // Background requests may fail as soon as the account is disabled.
          ApiClient.onAuthExpiredCallback?.call(message: 'Session expired');
          return http.Response('', 200);
        }
        return http.Response('', 401);
      }),
    );
    expect(requests.map((request) => request.url.path), [
      '/api/v1/user/account',
    ]);
    expect(repository.signOutCalls, 2);
    expect(service.authStatus.value, AuthStatus.unauthenticated);
    expect(await api.getAccessToken(), isNull);
    expect(pushService.fcmToken, isNull);
  });
}
