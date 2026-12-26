import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Plays short dictionary recordings, falling back to the requested accent.
class PronunciationPlayer {
  PronunciationPlayer({AudioPlayer? audioPlayer, http.Client? httpClient})
    : _player = audioPlayer ?? AudioPlayer(),
      _client = httpClient ?? http.Client();

  final AudioPlayer _player;
  final http.Client _client;
  Future<void> _pending = Future.value();
  int _requestId = 0;
  bool _disposed = false;

  Stream<PlayerState> get onPlayerStateChanged => _player.onPlayerStateChanged;

  Future<void> play(String text, {String? audioUrl, bool isUk = true}) {
    if (_disposed) return Future.value();
    final requestId = ++_requestId;
    final fallbackUrl =
        'https://dict.youdao.com/dictvoice?audio=${Uri.encodeComponent(text.trim())}&type=${isUk ? 1 : 2}';
    final urls = {
      if (audioUrl != null && audioUrl.trim().isNotEmpty) audioUrl.trim(),
      fallbackUrl,
    };

    // Avoid competing source preparation calls on the same native player.
    final operation = _pending.then((_) => _play(requestId, urls));
    _pending = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }

  bool _isCurrent(int requestId) => !_disposed && requestId == _requestId;

  Future<void> _play(int requestId, Set<String> urls) async {
    if (!_isCurrent(requestId)) return;
    await _player.stop();

    for (final url in urls) {
      if (!_isCurrent(requestId)) return;
      try {
        // Browser media elements can load cross-origin audio where HTTP
        // requests from Dart may be blocked by CORS.
        final source = kIsWeb ? UrlSource(url) : await _download(url);
        if (!_isCurrent(requestId)) return;
        await _player.play(source);
        return;
      } catch (error) {
        if (!_isCurrent(requestId)) return;
        if (url == urls.last) rethrow;
        debugPrint('Dictionary audio unavailable, trying fallback: $error');
      }
    }
  }

  Future<BytesSource> _download(String url) async {
    final response = await _client
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw StateError('Audio request failed (HTTP ${response.statusCode})');
    }

    final bytes = response.bodyBytes;
    final contentType = response.headers['content-type']
        ?.split(';')
        .first
        .trim()
        .toLowerCase();

    // Youdao sometimes serves RIFF/WAVE recordings as audio/mpeg.
    final isWave =
        bytes.length >= 12 &&
        String.fromCharCodes(bytes, 0, 4) == 'RIFF' &&
        String.fromCharCodes(bytes, 8, 12) == 'WAVE';
    final isMp3 =
        bytes.length >= 3 &&
        (String.fromCharCodes(bytes, 0, 3) == 'ID3' ||
            (bytes[0] == 0xff && (bytes[1] & 0xe0) == 0xe0));
    final mimeType = isWave
        ? 'audio/wav'
        : isMp3
        ? 'audio/mpeg'
        : contentType;

    if (mimeType == null || !mimeType.startsWith('audio/')) {
      throw StateError('The audio provider returned an invalid recording');
    }

    // Local playback avoids AVPlayer having to negotiate a remote audio URL.
    return BytesSource(bytes, mimeType: mimeType);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _client.close();
    await _pending;
    await _player.dispose();
  }
}
