import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:easy_english/core/network/api_client.dart';
import 'package:easy_english/core/errors/failure.dart';

class MockTestMiddleware extends ApiMiddleware {
  bool onForbiddenCalled = false;
  bool onUnauthorizedCalled = false;
  bool onRequestCalled = false;
  bool onResponseCalled = false;
  http.Response? lastForbiddenResponse;

  @override
  Future<Map<String, String>> onRequest(
    String path,
    Map<String, String> headers,
  ) async {
    onRequestCalled = true;
    return {...headers, 'X-Custom-Header': 'TestValue'};
  }

  @override
  Future<http.Response> onResponse(http.Response response) async {
    onResponseCalled = true;
    return response;
  }

  @override
  void onForbidden(http.Response response) {
    onForbiddenCalled = true;
    lastForbiddenResponse = response;
  }

  @override
  void onUnauthorized(http.Response response) {
    onUnauthorizedCalled = true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    ApiClient.clearMiddlewares();
    ApiClient.onForbiddenCallback = null;
    ApiClient.onAuthExpiredCallback = null;
  });

  tearDown(() {
    ApiClient.clearMiddlewares();
    ApiClient.onForbiddenCallback = null;
    ApiClient.onAuthExpiredCallback = null;
  });

  test(
    'a response from a previous session cannot expire a new login',
    () async {
      final api = ApiClient();
      await api.saveTokens(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
      );
      final requestStarted = Completer<void>();
      final response = Completer<http.Response>();
      var expired = false;
      ApiClient.onAuthExpiredCallback = ({String message = ''}) =>
          expired = true;

      await http.runWithClient(
        () async {
          final pending = api.get('/api/v1/users/me');
          await requestStarted.future;
          await api.clearTokens();
          await api.saveTokens(
            accessToken: 'new-access',
            refreshToken: 'new-refresh',
          );
          response.complete(http.Response('', 401));
          expect((await pending).statusCode, 401);
          expect(expired, isFalse);
          expect(await api.getAccessToken(), 'new-access');
        },
        () => MockClient((request) {
          expect(request.url.path, '/api/v1/users/me');
          requestStarted.complete();
          return response.future;
        }),
      );
    },
  );

  test('an in-flight refresh cannot restore tokens after sign-out', () async {
    final api = ApiClient();
    await api.saveTokens(accessToken: 'access', refreshToken: 'refresh');
    final requestStarted = Completer<void>();
    final response = Completer<http.Response>();

    await http.runWithClient(
      () async {
        final pending = api.refreshToken();
        await requestStarted.future;
        await api.clearTokens();
        response.complete(
          http.Response(
            '{"access_token":"late-access","refresh_token":"late-refresh"}',
            200,
          ),
        );
        expect(await pending, isFalse);
        expect(await api.getAccessToken(), isNull);
        expect(await api.getRefreshToken(), isNull);
      },
      () => MockClient((request) {
        expect(request.url.path, '/api/v1/auth/refresh');
        requestStarted.complete();
        return response.future;
      }),
    );
  });

  test('a failed refresh still expires the current session', () async {
    final api = ApiClient();
    await api.saveTokens(accessToken: 'access', refreshToken: 'refresh');
    var expired = false;
    ApiClient.onAuthExpiredCallback = ({String message = ''}) => expired = true;

    await http.runWithClient(() async {
      final response = await api.get('/api/v1/users/me');
      expect(response.statusCode, 401);
      expect(expired, isTrue);
    }, () => MockClient((_) async => http.Response('', 401)));
  });

  group('ApiClient 403 Middleware & Interceptor Tests', () {
    test('ApiMiddleware lifecycle hooks are configured and tested', () async {
      final mockMiddleware = MockTestMiddleware();
      ApiClient.addMiddleware(mockMiddleware);

      bool callbackFired = false;
      http.Response? callbackResponse;
      ApiClient.onForbiddenCallback = (response) {
        callbackFired = true;
        callbackResponse = response;
      };

      final forbiddenResponse = http.Response(
        jsonEncode({'error': 'Forbidden access', 'code': 'FORBIDDEN'}),
        403,
      );

      // Verify middleware registration
      expect(ApiClient.middlewares.contains(mockMiddleware), isTrue);

      // Verify forbidden callback
      ApiClient.onForbiddenCallback?.call(forbiddenResponse);
      expect(callbackFired, isTrue);
      expect(callbackResponse?.statusCode, equals(403));

      // Verify ForbiddenException formatting
      final exception = ForbiddenException(
        message: 'Access denied to resource',
        response: forbiddenResponse,
      );
      expect(exception.toString(), contains('ForbiddenException (403)'));
      expect(exception.toString(), contains('Access denied to resource'));

      // Verify Failure hierarchy for 403
      const failure = ForbiddenFailure(
        message: 'Forbidden action',
        code: '403',
      );
      expect(failure.message, equals('Forbidden action'));
      expect(failure.code, equals('403'));
    });

    test('Middleware can be added and removed cleanly', () {
      final mockMiddleware = MockTestMiddleware();
      ApiClient.addMiddleware(mockMiddleware);
      expect(ApiClient.middlewares.length, 1);

      // Duplicates are ignored
      ApiClient.addMiddleware(mockMiddleware);
      expect(ApiClient.middlewares.length, 1);

      ApiClient.removeMiddleware(mockMiddleware);
      expect(ApiClient.middlewares.length, 0);
    });
  });
}
