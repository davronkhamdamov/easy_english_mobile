import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../../design_system/components/snackbar/ds_snackbar.dart';
import '../../word_bank/data/datasources/word_bank_local_datasource.dart';
import '../../word_bank/data/datasources/word_definition_service.dart';
import '../../word_bank/data/datasources/word_search_history_service.dart';
import '../../word_bank/data/datasources/word_suggestion_service.dart';
import '../domain/entities/auth_session.dart';
import '../domain/entities/telegram_membership_status.dart';
import '../domain/entities/user_entity.dart';
import '../domain/repositories/auth_repository.dart';
import 'repositories/auth_repository_impl.dart';

enum AuthStatus { initial, authenticated, unauthenticated }

class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService({AuthRepository? repository}) {
    if (repository != null) {
      _instance._repository = repository;
    }
    return _instance;
  }

  AuthService._internal() : _repository = AuthRepositoryImpl() {
    // Connect ApiClient auth expiration hook to our reactive session lifecycle
    ApiClient.onAuthExpiredCallback =
        ({String message = 'Session expired. Please sign in again.'}) {
          handleSessionExpired(message: message);
        };
  }

  static AuthService get instance => _instance;

  AuthRepository _repository;
  final _currentUser = ValueNotifier<UserEntity?>(null);
  TelegramMembershipStatus? _loginMembership;

  TelegramMembershipStatus? takeLoginMembership() {
    final status = _loginMembership;
    _loginMembership = null;
    return status;
  }

  bool _deletingAccount = false;
  Future<void>? _sessionEnd;
  final ApiClient _apiClient = ApiClient();

  /// Reactive authentication state notifier observed by root AuthWrapper
  final ValueNotifier<AuthStatus> authStatus = ValueNotifier<AuthStatus>(
    AuthStatus.initial,
  );

  /// Inspects standard JWT exp claim to determine token expiration without extra packages.
  static bool isTokenExpired(String? token) {
    if (token == null || token.isEmpty) return true;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(payload) as Map<String, dynamic>;
      if (map.containsKey('exp')) {
        final exp = map['exp'] as num;
        final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
        // Include 30s buffer for potential clock skew
        return DateTime.now().isAfter(
          expiry.subtract(const Duration(seconds: 30)),
        );
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  /// Verifies active authentication session. Requires BOTH a valid user AND a valid backend token.
  Future<bool> checkAuth() async {
    try {
      final appReviewSession = await _apiClient.isAppReviewSession();
      final firebaseUser = appReviewSession
          ? null
          : _repository.getCurrentUser();
      if (firebaseUser == null && !appReviewSession) {
        await _endSession(unregisterDevice: false);
        return false;
      }

      final token = await _apiClient.getAccessToken();
      if (token == null || token.isEmpty) {
        await _endSession(unregisterDevice: false);
        return false;
      }

      // If token expired, try refreshing it
      if (isTokenExpired(token)) {
        final refreshed = await _apiClient.refreshToken();
        if (!refreshed) {
          await _endSession(unregisterDevice: false);
          return false;
        }
      }

      final accountId = await _apiClient.getUserId();
      final user = appReviewSession
          ? await _repository.fetchCurrentUser()
          : firebaseUser;
      if (accountId == null ||
          accountId.isEmpty ||
          user == null ||
          (appReviewSession && user.id != accountId)) {
        await _endSession(unregisterDevice: false);
        return false;
      }
      final restoredUser = UserEntity(
        id: accountId,
        email: user.email,
        fullName: user.fullName,
        bio: user.bio,
        avatarUrl: user.avatarUrl,
        role: user.role,
      );
      _currentUser.value = restoredUser;
      await PushNotificationService().setAccount(accountId);
      authStatus.value = AuthStatus.authenticated;
      if (!appReviewSession) {
        unawaited(_refreshRestoredUser(restoredUser));
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AuthService] checkAuth error: $e');
      }
      await _endSession(unregisterDevice: false);
      return false;
    }
  }

  Future<void> _refreshRestoredUser(UserEntity restoredUser) async {
    try {
      final savedUser = await _repository.fetchCurrentUser();
      if (savedUser?.id == restoredUser.id &&
          identical(currentUser, restoredUser)) {
        _currentUser.value = savedUser;
      }
    } catch (_) {
      // Keep the restored local session when the profile cannot be loaded.
    }
  }

  Future<void> _clearSessionData({required bool unregisterDevice}) async {
    _currentUser.value = null;
    _loginMembership = null;
    try {
      await PushNotificationService().setAccount(
        null,
        unregisterDevice: unregisterDevice,
        clearCachedData: true,
      );
    } catch (_) {}
    try {
      await _repository.signOut();
    } catch (_) {}
    try {
      await _apiClient.clearTokens();
    } catch (_) {}
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.clear();
    imageCache.clearLiveImages();
    await _clearVocabularyHistory();
    try {
      await WordBankLocalDataSource.clearCaches();
    } catch (_) {
      debugPrint('[AuthService] Could not clear the offline word bank cache.');
    }
    await _clearSpeakingRecordings();
  }

  Future<void> _clearVocabularyHistory() async {
    WordLookupDictionaryService().clearAccountState();
    WordDefinitionService().clearCache();
    WordSuggestionService().clearCache();
    await WordSearchHistoryService().clearHistory();
  }

  Future<void> _clearSpeakingRecordings() async {
    try {
      final directory = await getTemporaryDirectory();
      final recordingName = RegExp(r'^speak_\d+\.m4a$');
      await for (final file in directory.list(followLinks: false)) {
        if (file is File &&
            recordingName.hasMatch(file.uri.pathSegments.last)) {
          try {
            await file.delete();
          } catch (_) {
            debugPrint('[AuthService] Could not remove a speaking recording.');
          }
        }
      }
    } catch (_) {
      debugPrint(
        '[AuthService] Could not clear temporary speaking recordings.',
      );
    }
  }

  Future<AuthSession?> signInWithGoogle() =>
      _completeSignIn(_repository.signInWithGoogle);

  Future<AuthSession?> signInWithApple() =>
      _completeSignIn(_repository.signInWithApple);

  Future<AuthSession?> signInForAppReview(String email, String password) =>
      _completeSignIn(() => _repository.signInForAppReview(email, password));

  Future<AuthSession?> _completeSignIn(
    Future<AuthSession?> Function() signIn,
  ) async {
    try {
      final session = await signIn();
      if (session != null) {
        _currentUser.value = session.user;
        _loginMembership = session.telegramMembership;
        await _clearVocabularyHistory();
        await PushNotificationService().setAccount(session.user.id);
        authStatus.value = AuthStatus.authenticated;
      }
      return session;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AuthService] Sign-in failed: $e');
      }
      rethrow;
    }
  }

  /// Clear the session only after the backend confirms deletion.
  Future<void> deleteAccount() async {
    _deletingAccount = true;
    try {
      await _repository.deleteAccount();
      // Account deletion already removes registered devices on the server.
      await _endSession(unregisterDevice: false);
    } finally {
      _deletingAccount = false;
    }
  }

  /// Signs out from Google, Firebase, clears storage tokens, and updates state.
  Future<void> signOut() => _endSession(unregisterDevice: true);

  Future<void> _endSession({required bool unregisterDevice}) async {
    final pending = _sessionEnd;
    if (pending != null) return pending;

    final operation = _clearSessionData(unregisterDevice: unregisterDevice);
    _sessionEnd = operation;
    try {
      await operation;
      authStatus.value = AuthStatus.unauthenticated;
    } finally {
      _sessionEnd = null;
    }
  }

  /// Called whenever an API call returns 401 or 403 due to session invalidation.
  void handleSessionExpired({
    String message = 'Session expired. Please sign in again.',
  }) async {
    if (_deletingAccount ||
        _sessionEnd != null ||
        authStatus.value == AuthStatus.unauthenticated) {
      return;
    }
    await _endSession(unregisterDevice: false);

    // Pop any open sub-screens back to root
    ApiClient.navigatorKey.currentState?.popUntil((route) => route.isFirst);

    final navContext = ApiClient.navigatorKey.currentContext;
    if (navContext != null && navContext.mounted) {
      DSSnackbar.show(
        navContext,
        message: message,
        variant: DSSnackbarVariant.danger,
      );
    }
  }

  /// Returns the current signed in user entity, if any.
  UserEntity? get currentUser => _currentUser.value;

  ValueListenable<UserEntity?> get userChanges => _currentUser;

  void applySavedProfile({
    required String userId,
    required String fullName,
    required String? bio,
    required String? avatarUrl,
  }) {
    final user = currentUser;
    if (user == null || user.id != userId) return;

    _currentUser.value = UserEntity(
      id: user.id,
      email: user.email,
      fullName: fullName,
      bio: bio,
      avatarUrl: avatarUrl,
      role: user.role,
    );
  }
}
