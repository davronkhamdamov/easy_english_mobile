import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Middleware for intercepting API requests and responses.
abstract class ApiMiddleware {
  const ApiMiddleware();

  /// Called before a request is sent. Can mutate or return updated headers.
  Future<Map<String, String>> onRequest(
    String path,
    Map<String, String> headers,
  ) async => headers;

  /// Called after receiving an HTTP response.
  Future<http.Response> onResponse(http.Response response) async => response;

  /// Triggered whenever an API returns HTTP 403 Forbidden.
  void onForbidden(http.Response response) {}

  /// Triggered whenever an API returns HTTP 401 Unauthorized.
  void onUnauthorized(http.Response response) {}
}

/// Exception thrown or emitted when an API call encounters HTTP 403 Forbidden.
class ForbiddenException implements Exception {
  final String message;
  final http.Response response;

  const ForbiddenException({
    this.message = 'Forbidden: Access is denied.',
    required this.response,
  });

  @override
  String toString() =>
      'ForbiddenException (403): $message (Status: ${response.statusCode}, Body: ${response.body})';
}

class ApiClient {
  /// Current Mac local IP: 172.20.10.4
  /// Supports dynamic injection via: flutter run --dart-define=API_URL=http://$(ipconfig getifaddr en0):8080
  static const String defaultLocalUrl = 'http://172.20.10.4:8080';
  static const String defaultProdUrl = 'https://api.easy-english.uz';

  static String baseUrl = const String.fromEnvironment(
    'API_URL',
    defaultValue: defaultProdUrl,
  );

  static void setBaseUrl(String newUrl) {
    baseUrl = newUrl;
  }

  String _buildUrl(String targetBaseUrl, String path) {
    final normalizedBase = targetBaseUrl.replaceFirst(RegExp(r'/+$'), '');
    final normalizedPath = path.replaceFirst(RegExp(r'^/+'), '');
    return '$normalizedBase/$normalizedPath';
  }

  /// Global navigator key for contextual navigation and showing alert snackbars
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Global callback invoked whenever an auth failure (401 or auth 403) occurs and session cannot be refreshed
  static void Function({String message})? onAuthExpiredCallback;

  /// Global broadcast stream for listening to 403 Forbidden events across the app.
  static final StreamController<http.Response> _forbiddenStreamController =
      StreamController<http.Response>.broadcast();

  /// Stream of all 403 Forbidden responses.
  static Stream<http.Response> get onForbidden =>
      _forbiddenStreamController.stream;

  /// Global optional callback when any API responds with 403 Forbidden.
  static void Function(http.Response response)? onForbiddenCallback;

  /// Global list of registered middlewares.
  static final List<ApiMiddleware> middlewares = [];

  /// Register an [ApiMiddleware] to intercept all API requests and responses.
  static void addMiddleware(ApiMiddleware middleware) {
    if (!middlewares.contains(middleware)) {
      middlewares.add(middleware);
    }
  }

  /// Remove a registered [ApiMiddleware].
  static void removeMiddleware(ApiMiddleware middleware) {
    middlewares.remove(middleware);
  }

  /// Clear all registered middlewares.
  static void clearMiddlewares() {
    middlewares.clear();
  }

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  // Requests and refreshes must only affect the session that started them.
  static int _sessionGeneration = 0;
  static int _sessionWrites = 0;

  Future<String?> getAccessToken() async =>
      await _storage.read(key: 'access_token');
  Future<String?> getRefreshToken() async =>
      await _storage.read(key: 'refresh_token');
  Future<String?> getUserId() async => await _storage.read(key: 'user_id');

  Future<bool> isAppReviewSession() async =>
      await _storage.read(key: 'app_review_session') == 'true';

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
    String? userId,
    bool appReviewSession = false,
  }) async {
    _sessionGeneration++;
    _refreshInFlight = null;
    _sessionWrites++;
    try {
      await _storage.write(key: 'access_token', value: accessToken);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _storage.write(key: 'refresh_token', value: refreshToken);
      }
      if (userId != null && userId.isNotEmpty) {
        await _storage.write(key: 'user_id', value: userId);
      }
      if (appReviewSession) {
        await _storage.write(key: 'app_review_session', value: 'true');
      } else {
        await _storage.delete(key: 'app_review_session');
      }
    } finally {
      _sessionWrites--;
    }
  }

  Future<void> clearTokens() async {
    _sessionGeneration++;
    _refreshInFlight = null;
    _sessionWrites++;
    try {
      for (final key in [
        'access_token',
        'refresh_token',
        'user_id',
        'app_review_session',
      ]) {
        await _storage.delete(key: key);
      }
    } finally {
      _sessionWrites--;
    }
  }

  Future<Map<String, String>> _headers(String path) async {
    final token = await getAccessToken();
    final userId = await getUserId();
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (userId != null && userId.isNotEmpty) 'X-User-ID': userId,
    };

    for (final middleware in middlewares) {
      headers = await middleware.onRequest(path, headers);
    }

    return headers;
  }

  static const requestTimeout = Duration(seconds: 30);
  static const uploadTimeout = Duration(minutes: 2);
  static Future<bool>? _refreshInFlight;

  Future<http.Response> get(String path) => _request('GET', path);

  Future<http.Response> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) => _request(
    'POST',
    path,
    body: body,
    idempotencyKey: idempotencyKey ?? newIdempotencyKey(),
  );

  Future<http.Response> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? idempotencyKey,
  }) async {
    final sessionGeneration = _sessionGeneration;
    Future<http.Response> send() async {
      final request = http.Request(method, Uri.parse(_buildUrl(baseUrl, path)));
      request.headers.addAll(await _headers(path));
      if (idempotencyKey != null) {
        request.headers['Idempotency-Key'] = idempotencyKey;
      }
      if (body != null) request.body = jsonEncode(body);
      final client = http.Client();
      try {
        return await (() async {
          final response = await client.send(request);
          return http.Response.fromStream(response);
        })().timeout(
          requestTimeout,
          onTimeout: () => throw TimeoutException(
            '$method ${request.url.origin}${request.url.path} did not respond',
            requestTimeout,
          ),
        );
      } finally {
        client.close();
      }
    }

    return _handleResponse(await send(), send, sessionGeneration);
  }

  static String newIdempotencyKey() {
    final random = Random.secure();
    const digits = '0123456789abcdef';
    return List.generate(
      32,
      (_) => digits[random.nextInt(digits.length)],
    ).join();
  }

  Future<http.Response> put(String path, Map<String, dynamic> body) =>
      _request('PUT', path, body: body);

  Future<http.Response> patch(String path, Map<String, dynamic> body) =>
      _request('PATCH', path, body: body);

  Future<http.Response> delete(String path) => _request('DELETE', path);

  Future<http.Response> postMultipart(
    String path, {
    Map<String, String>? fields,
    String? filePath,
    String fileField = 'file',
  }) async {
    return postMultipartWithBaseUrl(
      baseUrl,
      path,
      fields: fields,
      filePath: filePath,
      fileField: fileField,
    );
  }

  Future<http.Response> postMultipartWithBaseUrl(
    String targetBaseUrl,
    String path, {
    Map<String, String>? fields,
    String? filePath,
    String fileField = 'file',
  }) async {
    final sessionGeneration = _sessionGeneration;
    final requestKey = newIdempotencyKey();
    Future<http.Response> send() async {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(_buildUrl(targetBaseUrl, path)),
      );
      request.headers.addAll(await _headers(path));
      request.headers.remove('Content-Type');
      request.headers['Idempotency-Key'] = requestKey;
      if (fields != null) request.fields.addAll(fields);
      if (filePath != null && filePath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath(fileField, filePath),
        );
      }
      final client = http.Client();
      try {
        return await (() async {
          final response = await client.send(request);
          return http.Response.fromStream(response);
        })().timeout(uploadTimeout);
      } finally {
        client.close();
      }
    }

    return _handleResponse(await send(), send, sessionGeneration);
  }

  Future<http.Response> _handleResponse(
    http.Response response,
    Future<http.Response> Function() retry,
    int sessionGeneration, {
    bool allowRefresh = true,
  }) async {
    if (response.statusCode == 401) {
      for (final middleware in middlewares) {
        middleware.onUnauthorized(response);
      }
      if (sessionGeneration == _sessionGeneration && _sessionWrites == 0) {
        final refreshed = allowRefresh && await refreshToken();
        if (sessionGeneration == _sessionGeneration) {
          if (refreshed) {
            return _handleResponse(
              await retry(),
              retry,
              sessionGeneration,
              allowRefresh: false,
            );
          }
          _notifyAuthExpired('Your session has expired. Please sign in again.');
        }
      }
    }

    if (response.statusCode == 403) {
      if (_isAuthFailureResponse(response)) {
        if (sessionGeneration == _sessionGeneration && _sessionWrites == 0) {
          _notifyAuthExpired('Authentication required. Please sign in again.');
        }
      } else {
        _handleForbidden(response);
      }
    }

    http.Response currentResponse = response;
    for (final middleware in middlewares) {
      currentResponse = await middleware.onResponse(currentResponse);
    }

    return currentResponse;
  }

  bool _isAuthFailureResponse(http.Response response) {
    final body = response.body.toLowerCase();
    return body.contains('authentication credentials were not provided') ||
        body.contains('invalid user id') ||
        body.contains('untrusted gateway') ||
        body.contains('token_not_valid') ||
        body.contains('not authenticated');
  }

  void _notifyAuthExpired(String message) {
    if (kDebugMode) {
      debugPrint('[ApiClient] Auth expired: $message');
    }
    onAuthExpiredCallback?.call(message: message);
  }

  void _handleForbidden(http.Response response) {
    if (kDebugMode) {
      debugPrint(
        '[ApiClient] 403 Forbidden: ${response.request?.url ?? response.statusCode}',
      );
    }

    if (_forbiddenStreamController.hasListener) {
      _forbiddenStreamController.add(response);
    }
    onForbiddenCallback?.call(response);

    for (final middleware in middlewares) {
      try {
        middleware.onForbidden(response);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[ApiClient] Error in middleware onForbidden: $e');
        }
      }
    }
  }

  Future<bool> refreshToken() async {
    if (_sessionWrites != 0) return false;
    final pending = _refreshInFlight;
    if (pending != null) return pending;
    final operation = _performRefresh(_sessionGeneration);
    _refreshInFlight = operation;
    try {
      return await operation;
    } finally {
      if (identical(_refreshInFlight, operation)) _refreshInFlight = null;
    }
  }

  Future<bool> _performRefresh(int sessionGeneration) async {
    final refresh = await getRefreshToken();
    if (refresh == null ||
        refresh.isEmpty ||
        sessionGeneration != _sessionGeneration) {
      return false;
    }

    final fullUrl = _buildUrl(baseUrl, '/api/v1/auth/refresh');
    final headers = {'Content-Type': 'application/json'};
    final body = {'refresh_token': refresh};

    try {
      final res = await http
          .post(Uri.parse(fullUrl), headers: headers, body: jsonEncode(body))
          .timeout(requestTimeout);

      if (res.statusCode == 200 && sessionGeneration == _sessionGeneration) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final newAccessToken = (data['access_token'] ?? data['token'] ?? '')
            .toString();
        final newRefreshToken = (data['refresh_token'] ?? '').toString();
        if (newAccessToken.isNotEmpty) {
          await _storage.write(key: 'access_token', value: newAccessToken);
          if (sessionGeneration != _sessionGeneration) return false;
          if (newRefreshToken.isNotEmpty) {
            await _storage.write(key: 'refresh_token', value: newRefreshToken);
          }
          return sessionGeneration == _sessionGeneration;
        }
      }
    } catch (_) {
      // Ignored
    }
    return false;
  }
}
