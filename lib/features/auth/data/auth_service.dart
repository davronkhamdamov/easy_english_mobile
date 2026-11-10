import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/network/api_client.dart';
import '../../../../design_system/components/snackbar/ds_snackbar.dart';
import '../domain/entities/auth_session.dart';
import '../domain/entities/user_entity.dart';
import '../domain/repositories/auth_repository.dart';
import 'repositories/auth_repository_impl.dart';

enum AuthStatus {
  initial,
  authenticated,
  unauthenticated,
}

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
    ApiClient.onAuthExpiredCallback = ({String message = 'Session expired. Please sign in again.'}) {
      handleSessionExpired(message: message);
    };
  }

  static AuthService get instance => _instance;

  AuthRepository _repository;
  final ApiClient _apiClient = ApiClient();

  /// Reactive authentication state notifier observed by root AuthWrapper
  final ValueNotifier<AuthStatus> authStatus =
      ValueNotifier<AuthStatus>(AuthStatus.initial);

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
        return DateTime.now().isAfter(expiry.subtract(const Duration(seconds: 30)));
      }
      return false;
    } catch (_) {
      return true;
    }
  }

  /// Verifies active authentication session. Requires BOTH a valid user AND a valid backend token.
  Future<bool> checkAuth() async {
    try {
      final user = _repository.getCurrentUser();
      if (user == null) {
        authStatus.value = AuthStatus.unauthenticated;
        return false;
      }

      final token = await _apiClient.getAccessToken();
      if (token == null || token.isEmpty) {
        authStatus.value = AuthStatus.unauthenticated;
        return false;
      }

      // If token expired, try refreshing it
      if (isTokenExpired(token)) {
        final refreshed = await _apiClient.refreshToken();
        if (!refreshed) {
          _clearSessionData();
          authStatus.value = AuthStatus.unauthenticated;
          return false;
        }
      }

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
    try {
      await _repository.signOut();
    } catch (_) {}
    try {
      await _apiClient.clearTokens();
    } catch (_) {}
  }

  /// Signs in with Google, exchanges token, and updates reactive state.
  Future<AuthSession?> signInWithGoogle() async {
    try {
      final session = await _repository.signInWithGoogle();
      if (session != null) {
        authStatus.value = AuthStatus.authenticated;
      }
      return session;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AuthService] signInWithGoogle failed: $e');
      }
      rethrow;
    }
  }

  /// Signs out from Google, Firebase, clears storage tokens, and updates state.
  Future<void> signOut() async {
    await _clearSessionData();
    authStatus.value = AuthStatus.unauthenticated;
  }

  /// Called whenever an API call returns 401 or 403 due to session invalidation.
  void handleSessionExpired({String message = 'Session expired. Please sign in again.'}) async {
    if (authStatus.value == AuthStatus.unauthenticated) return;

    await _clearSessionData();
    authStatus.value = AuthStatus.unauthenticated;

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
  UserEntity? get currentUser => _repository.getCurrentUser();
}
