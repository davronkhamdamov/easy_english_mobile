import 'dart:async';
import 'dart:io';

import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/core/notifications/push_notification_service.dart';
import 'package:easy_english/features/auth/data/auth_service.dart';
import 'package:easy_english/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:easy_english/features/auth/domain/entities/auth_session.dart';
import 'package:easy_english/features/auth/domain/entities/user_entity.dart';
import 'package:easy_english/features/auth/domain/repositories/auth_repository.dart';
import 'package:easy_english/features/profile/presentation/screens/profile_screen.dart';
import 'package:easy_english/features/word_bank/data/datasources/word_bank_local_datasource.dart';
import 'package:easy_english/features/word_bank/data/datasources/word_search_history_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite/sqflite.dart';

class _EmptyPathProvider extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => null;
}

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
  Future<UserEntity?> fetchCurrentUser() async => null;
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
    final history = WordSearchHistoryService();
    await history.addSuccessfulSearch(word: 'private search');
    const storage = FlutterSecureStorage();
    await storage.write(key: 'notification_history_v1_dXNlcg', value: '[]');
    await storage.write(key: 'notification_topics_v1_dXNlcg', value: '{}');
    await storage.write(key: 'notification_hidden_ids_v1_dXNlcg', value: '[]');
    await storage.write(key: 'easy_english_theme_mode', value: 'dark');
    await service.deleteAccount();
    expect(repository.signedOut, isTrue);
    expect(service.authStatus.value, AuthStatus.unauthenticated);
    expect(await api.getAccessToken(), isNull);
    expect(await api.getRefreshToken(), isNull);
    expect(await api.getUserId(), isNull);
    expect(history.currentHistory, isEmpty);
    expect(await history.loadHistory(), isEmpty);
    expect(
      await storage.read(key: 'easy_english_vocab_search_history'),
      isNull,
    );
    expect(await storage.read(key: 'notification_history_v1_dXNlcg'), isNull);
    expect(await storage.read(key: 'notification_topics_v1_dXNlcg'), isNull);
    expect(
      await storage.read(key: 'notification_hidden_ids_v1_dXNlcg'),
      isNull,
    );
    expect(await storage.read(key: 'easy_english_theme_mode'), 'dark');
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
    final history = WordSearchHistoryService();
    await history.addSuccessfulSearch(word: 'keep until deletion succeeds');
    await expectLater(service.deleteAccount(), throwsStateError);
    expect(repository.signedOut, isFalse);
    expect(service.authStatus.value, AuthStatus.authenticated);
    expect(await ApiClient().getAccessToken(), 'access');
    expect(history.currentHistory.single.word, 'keep until deletion succeeds');
  });

  test(
    'sign-out removes downloaded words and temporary speaking files',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'account-cache-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      final wordBank = await File(
        '${directory.path}/word_bank_dXNlcg==.db',
      ).create();
      final recording = await File(
        '${directory.path}/speak_12345.m4a',
      ).create();
      final unrelated = await File('${directory.path}/other.db').create();
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
      const sqlite = MethodChannel('com.tekartik.sqflite');
      databaseFactory = databaseFactorySqflitePlugin;
      messenger.setMockMethodCallHandler(pathProvider, (call) async {
        if (call.method == 'getTemporaryDirectory') return directory.path;
        return null;
      });
      messenger.setMockMethodCallHandler(sqlite, (call) async {
        if (call.method == 'getDatabasesPath') return directory.path;
        if (call.method == 'deleteDatabase') {
          final path = call.arguments['path'] as String;
          expect(path, wordBank.path);
          await File(path).delete();
        }
        return null;
      });
      addTearDown(() {
        databaseFactory = null;
        messenger.setMockMethodCallHandler(pathProvider, null);
        messenger.setMockMethodCallHandler(sqlite, null);
      });

      final history = WordSearchHistoryService();
      await history.addSuccessfulSearch(word: 'previous user');
      final staleCache = WordBankLocalDataSource(accountId: 'user');
      final service = AuthService(repository: _Repository());
      service.authStatus.value = AuthStatus.authenticated;
      await service.signOut();
      expect(await wordBank.exists(), isFalse);
      expect(await recording.exists(), isFalse);
      expect(await unrelated.exists(), isTrue);
      expect(await history.loadHistory(), isEmpty);
      await expectLater(staleCache.getItems(), throwsStateError);
    },
  );

  test(
    'late notification history cannot repopulate a cleared session',
    () async {
      final push = PushNotificationService();
      await push.setAccount('user');
      final service = AuthService(repository: _Repository());
      service.authStatus.value = AuthStatus.authenticated;
      final started = Completer<void>();
      final response = Completer<http.Response>();
      await http.runWithClient(
        () async {
          final pending = push.fetchNotificationHistory('user');
          await started.future;
          await service.signOut();
          response.complete(
            http.Response(
              '{"notifications":[{"id":"old","title":"Private notification"}]}',
              200,
            ),
          );
          expect(await pending, isEmpty);
        },
        () => MockClient((_) {
          started.complete();
          return response.future;
        }),
      );
      expect(push.receivedNotifications, isEmpty);
      expect(
        (await const FlutterSecureStorage().readAll()).keys.where(
          (key) => key.startsWith('notification_history_v1_'),
        ),
        isEmpty,
      );
    },
  );

  testWidgets('cancel keeps account and confirmation deletes it', (
    tester,
  ) async {
    final originalPathProvider = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _EmptyPathProvider();
    addTearDown(() => PathProviderPlatform.instance = originalPathProvider);
    final repository = _Repository();
    final service = AuthService(repository: repository);
    service.authStatus.value = AuthStatus.authenticated;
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
    expect(service.authStatus.value, AuthStatus.unauthenticated);
  });
}
