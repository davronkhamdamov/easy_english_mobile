import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../models/auth_session_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionModel> exchangeFirebaseToken(String idToken);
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
      throw Exception('Unable to delete account. Please try again.');
    }
  }

  @override
  Future<AuthSessionModel> exchangeFirebaseToken(String idToken) async {
    // This gateway route verifies Firebase ID tokens issued for either provider.
    final res = await _apiClient.post('/api/v1/auth/google', {
      'id_token': idToken,
    });

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final session = AuthSessionModel.fromJson(data);

      await _apiClient.saveTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        userId: session.user.id,
      );

      return session;
    } else {
      throw Exception(
        'Backend authentication failed (${res.statusCode}): ${res.body}',
      );
    }
  }
}
