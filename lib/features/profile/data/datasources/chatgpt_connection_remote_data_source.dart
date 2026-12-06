import 'dart:convert';

import '../../../../core/network/api_client.dart';

class ChatGptConnectionRemoteDataSource {
  ChatGptConnectionRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<bool> isLinked() async {
    final response = await _client.get('/api/v1/chatgpt-practice/oauth/status/');
    if (response.statusCode != 200) {
      throw StateError('Could not load the ChatGPT connection status.');
    }
    return (jsonDecode(response.body) as Map<String, dynamic>)['linked'] as bool;
  }

  Future<bool> approve(String code) async {
    final response = await _client.post(
      '/api/v1/chatgpt-practice/oauth/approve/',
      {'code': code},
    );
    if (response.statusCode == 400) return false;
    if (response.statusCode != 200) {
      throw StateError('ChatGPT approval failed: ${response.statusCode}');
    }
    return true;
  }
}
