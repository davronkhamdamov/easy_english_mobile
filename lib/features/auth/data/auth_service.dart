import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_client.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../design_system/components/interactive_text/word_lookup_info.dart';
import '../../../design_system/components/snackbar/ds_snackbar.dart';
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
  UserEntity? _currentUser;
  TelegramMembershipStatus? _loginMembership;

  TelegramMembershipStatus? takeLoginMembership() {
    final status = _loginMembership;
    _loginMembership = null;
    return status;
  }

  bool _expiring = false;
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
        await _clearSessionData();
        authStatus.value = AuthStatus.unauthenticated;
        return false;
      }

      final token = await _apiClient.getAccessToken();
      if (token == null || token.isEmpty) {
        await _clearSessionData();
        authStatus.value = AuthStatus.unauthenticated;
        return false;
      }

      // If token expired, try refreshing it
      if (isTokenExpired(token)) {
        final refreshed = await _apiClient.refreshToken();
        if (!refreshed) {
          await _clearSessionData();
          authStatus.value = AuthStatus.unauthenticated;
          return false;
        }
      }

      final accountId = await _apiClient.getUserId();
      final user = appReviewSession
          ? await _repository.getAppReviewUser()
          : firebaseUser;
      if (accountId == null ||
          accountId.isEmpty ||
          user == null ||
          (appReviewSession && user.id != accountId)) {
        await _clearSessionData();
        authStatus.value = AuthStatus.unauthenticated;
        return false;
      }
      _currentUser = UserEntity(
        id: accountId,
        email: user.email,
        fullName: user.fullName,
        bio: user.bio,
        avatarUrl: user.avatarUrl,
        role: user.role,
      );
      await PushNotificationService().setAccount(accountId);
      authStatus.value = AuthStatus.authenticated;
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AuthService] checkAuth error: $e');
      }
      authStatus.value = AuthStatus.unauthenticated;
      return false;
    }
  }

  Future<void> _clearSessionData() async {
    _currentUser = null;
    _loginMembership = null;
    WordLookupDictionaryService().clearAccountState();
    try {
      await PushNotificationService().setAccount(null);
    } catch (_) {}
    try {
      await _repository.signOut();
    } catch (_) {}
    try {
      await _apiClient.clearTokens();
    } catch (_) {}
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
        _currentUser = session.user;
        _loginMembership = session.telegramMembership;
        WordLookupDictionaryService().clearAccountState();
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
    await _repository.deleteAccount();
    await signOut();
  }

  /// Signs out from Google, Firebase, clears storage tokens, and updates state.
  Future<void> signOut() async {
    await _clearSessionData();
    authStatus.value = AuthStatus.unauthenticated;
  }

  /// Called whenever an API call returns 401 or 403 due to session invalidation.
  void handleSessionExpired({
    String message = 'Session expired. Please sign in again.',
  }) async {
    if (_expiring || authStatus.value == AuthStatus.unauthenticated) return;
    _expiring = true;
    try {
      await _clearSessionData();
      authStatus.value = AuthStatus.unauthenticated;
    } finally {
      _expiring = false;
    }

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
  UserEntity? get currentUser => _currentUser;
}
