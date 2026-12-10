import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/auth/data/auth_service.dart';
import 'package:easy_english/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:easy_english/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:easy_english/features/auth/data/models/auth_session_model.dart';
import 'package:easy_english/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:easy_english/features/auth/domain/entities/auth_session.dart';
import 'package:easy_english/features/auth/domain/entities/user_entity.dart';
import 'package:easy_english/features/auth/domain/repositories/auth_repository.dart';
import 'package:easy_english/features/auth/presentation/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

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
  Future<void> signOut() async => user = null;

  @override
  Future<void> deleteAccount() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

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
}
