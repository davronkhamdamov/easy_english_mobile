import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/auth/data/auth_service.dart';
import 'package:easy_english/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:easy_english/features/auth/domain/entities/auth_session.dart';
import 'package:easy_english/features/auth/domain/entities/user_entity.dart';
import 'package:easy_english/features/auth/domain/repositories/auth_repository.dart';
import 'package:easy_english/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _Api extends ApiClient {
  int status = 200;
  String? deletedPath;
  @override
  Future<http.Response> delete(String path) async {
    deletedPath = path;
    return http.Response('', status);
  }
}

class _Repository implements AuthRepository {
  int deletions = 0;
  bool fail = false;
  bool signedOut = false;
  @override
  Future<void> deleteAccount() async {
    deletions++;
    if (fail) throw StateError('offline');
  }

  @override
  Future<void> signOut() async => signedOut = true;
  @override
  UserEntity? getCurrentUser() => null;
  @override
  Future<AuthSession?> signInWithGoogle() async => null;

  @override
  Future<AuthSession?> signInWithApple() async => null;

  @override
  Future<AuthSession> signInForAppReview(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<UserEntity?> getAppReviewUser() async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('deletion uses self-account endpoint and rejects failures', () async {
    final api = _Api();
    final source = AuthRemoteDataSourceImpl(apiClient: api);
    await source.deleteAccount();
    expect(api.deletedPath, '/api/v1/user/account');
    api.status = 204;
    await source.deleteAccount();
    api.status = 500;
    await expectLater(source.deleteAccount(), throwsException);
  });

  test('successful deletion clears credentials and signs out', () async {
    final repository = _Repository();
    final service = AuthService(repository: repository);
    final api = ApiClient();
    await api.saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      userId: 'user',
    );
    service.authStatus.value = AuthStatus.authenticated;
    await service.deleteAccount();
    expect(repository.signedOut, isTrue);
    expect(service.authStatus.value, AuthStatus.unauthenticated);
    expect(await api.getAccessToken(), isNull);
    expect(await api.getRefreshToken(), isNull);
    expect(await api.getUserId(), isNull);
  });

  test('failed deletion preserves session', () async {
    final repository = _Repository()..fail = true;
    final service = AuthService(repository: repository);
    await ApiClient().saveTokens(
      accessToken: 'access',
      refreshToken: 'refresh',
      userId: 'user',
    );
    service.authStatus.value = AuthStatus.authenticated;
    await expectLater(service.deleteAccount(), throwsStateError);
    expect(repository.signedOut, isFalse);
    expect(service.authStatus.value, AuthStatus.authenticated);
    expect(await ApiClient().getAccessToken(), 'access');
  });

  testWidgets('cancel keeps account and confirmation deletes it', (
    tester,
  ) async {
    final repository = _Repository();
    AuthService(repository: repository);
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.ensureVisible(find.text('Delete account'));
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete account?'), findsOneWidget);
    expect(repository.deletions, 0);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.deletions, 0);
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
    await tester.pumpAndSettle();
    expect(repository.deletions, 1);
    expect(repository.signedOut, isTrue);
  });
}
