import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/features/grammar/data/datasources/grammar_practice_remote_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _PracticeApi extends ApiClient {
  final http.Response response;

  _PracticeApi(this.response);

  @override
  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    expect(path, '/api/v1/chatgpt-practice/sessions/');
    expect(body, {
      'grammar_ids': ['articles'],
      'delivery': 'plugin',
    });
    return response;
  }
}

void main() {
  test('starts plugin practice for only the selected lesson', () async {
    final dataSource = GrammarPracticeRemoteDataSource(
      client: _PracticeApi(
        http.Response('{"launch_prompt":"Practice articles"}', 201),
      ),
    );

    expect(
      await dataSource.createLaunchPrompt('articles'),
      'Practice articles',
    );
  });

  test('rejects a session response without the plugin launch prompt', () async {
    final dataSource = GrammarPracticeRemoteDataSource(
      client: _PracticeApi(http.Response('{}', 201)),
    );

    await expectLater(
      dataSource.createLaunchPrompt('articles'),
      throwsFormatException,
    );
  });
}
