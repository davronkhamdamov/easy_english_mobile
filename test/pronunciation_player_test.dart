import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:easy_english/core/audio/pronunciation_player.dart';
import 'package:easy_english/features/word_bank/domain/entities/word_definition_entry.dart';
import 'package:easy_english/features/word_bank/presentation/widgets/word_definition_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeAudioPlayer extends Fake implements AudioPlayer {
  final List<Source> played = [];
  bool disposed = false;
  bool failNextPlayback = false;

  @override
  Future<void> stop() async {}

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    played.add(source);
    if (failNextPlayback) {
      failNextPlayback = false;
      throw StateError('Could not decode audio');
    }
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

const _dictionaryUrl =
    'https://api.dictionaryapi.dev/media/pronunciations/en/you-uk-stressed.mp3';
const _wave = [82, 73, 70, 70, 0, 0, 0, 0, 87, 65, 86, 69];
const _mp3 = [73, 68, 51, 0, 0, 0];

http.Response _recording(List<int> bytes) =>
    http.Response.bytes(bytes, 200, headers: {'content-type': 'audio/mpeg'});

void main() {
  testWidgets('word definition accent buttons play their fallback recordings', (
    tester,
  ) async {
    final audio = _FakeAudioPlayer();
    final accents = <String?>[];
    final player = PronunciationPlayer(
      audioPlayer: audio,
      httpClient: MockClient((request) async {
        if (request.url.host == 'api.dictionaryapi.dev') {
          return http.Response('Forbidden', 403);
        }
        final accent = request.url.queryParameters['type'];
        accents.add(accent);
        return _recording(accent == '1' ? _wave : _mp3);
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WordDefinitionHeader(
            entry: const WordDefinitionEntry(
              word: 'you',
              partOfSpeech: 'pronoun',
              ukAudioUrl: _dictionaryUrl,
              usAudioUrl:
                  'https://api.dictionaryapi.dev/media/pronunciations/en/you-us-stressed.mp3',
              senses: [],
            ),
            sharedAudioPlayer: player,
          ),
        ),
      ),
    );

    await tester.tap(find.text('UK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US'));
    await tester.pumpAndSettle();

    expect(accents, ['1', '2']);
    expect(audio.played.map((source) => source.mimeType), [
      'audio/wav',
      'audio/mpeg',
    ]);
    expect(find.text('Pronunciation audio is unavailable.'), findsNothing);

    final disposal = player.dispose();
    await tester.pump();
    await disposal;
  });

  test(
    '403 dictionary recording falls back to UK WAV with correct MIME type',
    () async {
      final audio = _FakeAudioPlayer();
      final requests = <Uri>[];
      final player = PronunciationPlayer(
        audioPlayer: audio,
        httpClient: MockClient((request) async {
          requests.add(request.url);
          if (request.url.toString() == _dictionaryUrl) {
            return http.Response('<html>Forbidden</html>', 403);
          }
          return _recording(_wave);
        }),
      );
      addTearDown(player.dispose);

      await player.play('you', audioUrl: _dictionaryUrl);

      expect(requests.map((url) => url.toString()), [
        _dictionaryUrl,
        'https://dict.youdao.com/dictvoice?audio=you&type=1',
      ]);
      final source = audio.played.single as BytesSource;
      expect(source.mimeType, 'audio/wav');
      expect(source.bytes, _wave);
    },
  );

  test('invalid audio response falls back to the US pronunciation', () async {
    final audio = _FakeAudioPlayer();
    final player = PronunciationPlayer(
      audioPlayer: audio,
      httpClient: MockClient((request) async {
        if (request.url.host == 'api.dictionaryapi.dev') {
          return http.Response(
            '<html>Blocked</html>',
            200,
            headers: {'content-type': 'text/html'},
          );
        }
        expect(request.url.queryParameters, {'audio': 'you', 'type': '2'});
        return _recording(_mp3);
      }),
    );
    addTearDown(player.dispose);

    await player.play('you', audioUrl: _dictionaryUrl, isUk: false);

    expect((audio.played.single as BytesSource).mimeType, 'audio/mpeg');
  });

  test(
    'successful dictionary recording is played without a fallback request',
    () async {
      final audio = _FakeAudioPlayer();
      final player = PronunciationPlayer(
        audioPlayer: audio,
        httpClient: MockClient((request) async {
          expect(request.url.toString(), _dictionaryUrl);
          return _recording(_mp3);
        }),
      );
      addTearDown(player.dispose);

      await player.play('you', audioUrl: _dictionaryUrl);

      expect((audio.played.single as BytesSource).bytes, _mp3);
    },
  );

  test('a native decoding failure also retries with fallback audio', () async {
    final audio = _FakeAudioPlayer()..failNextPlayback = true;
    final player = PronunciationPlayer(
      audioPlayer: audio,
      httpClient: MockClient(
        (request) async => _recording(
          request.url.host == 'api.dictionaryapi.dev' ? _mp3 : _wave,
        ),
      ),
    );
    addTearDown(player.dispose);

    await player.play('you', audioUrl: _dictionaryUrl);

    expect(audio.played.map((source) => source.mimeType), [
      'audio/mpeg',
      'audio/wav',
    ]);
  });

  test(
    'an unavailable fallback fails once and never plays the response',
    () async {
      final audio = _FakeAudioPlayer();
      var requests = 0;
      final player = PronunciationPlayer(
        audioPlayer: audio,
        httpClient: MockClient((request) async {
          requests++;
          return http.Response('Unavailable', 503);
        }),
      );
      addTearDown(player.dispose);

      await expectLater(
        player.play(
          'you',
          audioUrl: 'https://dict.youdao.com/dictvoice?audio=you&type=1',
        ),
        throwsStateError,
      );

      expect(requests, 1);
      expect(audio.played, isEmpty);
    },
  );

  test('a newer pronunciation supersedes a pending download', () async {
    final audio = _FakeAudioPlayer();
    final downloading = Completer<void>();
    final response = Completer<http.Response>();
    final player = PronunciationPlayer(
      audioPlayer: audio,
      httpClient: MockClient((request) async {
        if (request.url.host == 'api.dictionaryapi.dev') {
          downloading.complete();
          return response.future;
        }
        return _recording(_wave);
      }),
    );
    addTearDown(player.dispose);

    final first = player.play('you', audioUrl: _dictionaryUrl);
    await downloading.future;
    final second = player.play('you', isUk: false);
    response.complete(_recording(_mp3));
    await Future.wait([first, second]);

    expect((audio.played.single as BytesSource).bytes, _wave);
  });

  test('disposing during a download prevents late playback', () async {
    final audio = _FakeAudioPlayer();
    final downloading = Completer<void>();
    final response = Completer<http.Response>();
    final player = PronunciationPlayer(
      audioPlayer: audio,
      httpClient: MockClient((request) async {
        downloading.complete();
        return response.future;
      }),
    );

    final playback = player.play('you', audioUrl: _dictionaryUrl);
    await downloading.future;
    final disposal = player.dispose();
    response.complete(_recording(_mp3));
    await Future.wait([playback, disposal]);

    expect(audio.played, isEmpty);
    expect(audio.disposed, isTrue);
  });
}
