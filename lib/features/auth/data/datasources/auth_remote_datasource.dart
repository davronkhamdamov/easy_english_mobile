import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../models/auth_session_model.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> exchangeFirebaseToken(String idToken);
  Future<AuthSessionModel> signInForAppReview(String email, String password);
  Future<UserModel?> fetchCurrentUser();
  Future<void> deleteAccount();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  AuthRemoteDataSourceImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  @override
  Future<void> deleteAccount() async {
    final response = await _apiClient.delete('/api/v1/user/account');
    if (response.statusCode != 200 && response.statusCode != 204) {
      debugPrint(
        '[Account deletion] Server returned HTTP ${response.statusCode}.',
      );
      throw Exception('Unable to delete account. Please try again.');
    }
  }

  @override
  Future<AuthSessionModel> exchangeFirebaseToken(String idToken) async {
    // This gateway route verifies Firebase ID tokens issued for either provider.
    final res = await _apiClient.post('/api/v1/auth/google', {
      'id_token': idToken,
    });

    if (res.statusCode != 200) {
      throw Exception(
        'Backend authentication failed (${res.statusCode}): ${res.body}',
      );
    }
    return _saveSession(res.body);
  }

  @override
  Future<AuthSessionModel> signInForAppReview(
    String email,
    String password,
  ) async {
    final response = await _apiClient.post('/api/v1/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    if (response.statusCode != 200) {
      throw Exception('App Review sign-in failed (${response.statusCode}).');
    }
    return _saveSession(response.body, appReviewSession: true);
  }

  @override
  Future<UserModel?> fetchCurrentUser() async {
    final response = await _apiClient.get('/api/v1/users/me');
    if (response.statusCode != 200) return null;
    return UserModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<AuthSessionModel> _saveSession(
    String body, {
    bool appReviewSession = false,
  }) async {
    final session = AuthSessionModel.fromJson(
      jsonDecode(body) as Map<String, dynamic>,
    );
    if (appReviewSession &&
        (session.accessToken.isEmpty ||
            session.refreshToken.isEmpty ||
            session.user.id.isEmpty)) {
      throw const FormatException('The server returned an incomplete session.');
    }
    await _apiClient.saveTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      userId: session.user.id,
      appReviewSession: appReviewSession,
    );
    return session;
  }
}
