import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/notifications/push_notification_service.dart';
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
    String? fcmToken = PushNotificationService().fcmToken;
    if (fcmToken == null || fcmToken.isEmpty) {
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (e) {
        // Fallback or ignore if failed
      }
    }

    final bodyMap = <String, dynamic>{
      'id_token': idToken,
      if (fcmToken != null && fcmToken.isNotEmpty) ...{
        'fcm_token': fcmToken,
        'device_token': fcmToken,
      },
    };

    // This gateway route verifies Firebase ID tokens issued for either provider.
    final res = await _apiClient.post('/api/v1/auth/google', bodyMap);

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
