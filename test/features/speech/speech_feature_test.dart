import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/speech/application/speech_controller.dart';
import 'package:rikipath_mobile/features/speech/data/api_speech_streaming_session_repository.dart';
import 'package:rikipath_mobile/features/speech/data/aws_transcribe_event_stream.dart';
import 'package:rikipath_mobile/features/speech/data/device_speech_services.dart';
import 'package:rikipath_mobile/features/speech/data/speech_api_paths.dart';
import 'package:rikipath_mobile/features/speech/data/speech_audio_repository.dart';
import 'package:rikipath_mobile/features/speech/data/speech_streaming_session_dto.dart';
import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';

void main() {
  const session = SpeechStreamingSession(
    provider: 'AmazonTranscribe',
    webSocketUrl:
        'wss://transcribestreaming.ap-southeast-1.amazonaws.com:8443/stream-transcription-websocket?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Signature=secret',
    language: 'ja-JP',
    sampleRate: 16000,
    mediaEncoding: 'pcm',
    expiresInSeconds: 60,
  );

  group('AWS Event Stream codec & transcript accumulator', () {
    test('encodes AudioEvent frames and decodes AWS Event Stream replies', () {
      final pcm = Uint8List.fromList(<int>[1, 2, 3, 4, 5, 6]);
      final frame = encodeAwsAudioEvent(pcm);
      final decoded = decodeAwsEventStream(frame);

      expect(decoded, hasLength(1));
      expect(decoded.single.headers[':message-type'], 'event');
      expect(decoded.single.headers[':event-type'], 'AudioEvent');
      expect(decoded.single.headers[':content-type'], 'application/octet-stream');
      expect(decoded.single.rawPayload, pcm);

      final eosFrame = encodeAwsAudioEvent();
      final decodedEos = decodeAwsEventStream(eosFrame);
      expect(decodedEos.single.headers[':event-type'], 'AudioEvent');
      expect(decodedEos.single.rawPayload, isEmpty);
    });

    test('rejects corrupted CRC32 checksums', () {
      final frame = encodeAwsAudioEvent(Uint8List.fromList(<int>[10, 20, 30, 40]));
      frame[frame.length - 1] ^= 0xFF;

      expect(() => decodeAwsEventStream(frame), throwsFormatException);
    });

    test('accumulates partial and finalized Japanese results cleanly', () {
      final acc = AwsTranscribeTranscriptAccumulator();

      var snap = acc.apply(<String, Object?>{
        'Transcript': <String, Object?>{
          'Results': <Object?>[
            <String, Object?>{
              'ResultId': 'r1',
              'StartTime': 0.1,
              'IsPartial': true,
              'Alternatives': <Object?>[
                <String, Object?>{'Transcript': 'こんにちは'},
              ],
            },
          ],
        },
      });
      expect(snap.finalizedTranscript, isEmpty);
      expect(snap.interimTranscript, 'こんにちは');

      snap = acc.apply(<String, Object?>{
        'Transcript': <String, Object?>{
          'Results': <Object?>[
            <String, Object?>{
              'ResultId': 'r1',
              'StartTime': 0.1,
              'IsPartial': false,
              'Alternatives': <Object?>[
                <String, Object?>{'Transcript': 'こんにちは。'},
              ],
            },
          ],
        },
      });
      expect(snap.finalizedTranscript, 'こんにちは。');
      expect(snap.interimTranscript, isEmpty);

      snap = acc.apply(<String, Object?>{
        'Transcript': <String, Object?>{
          'Results': <Object?>[
            <String, Object?>{
              'ResultId': 'r2',
              'StartTime': 1.5,
              'IsPartial': true,
              'Alternatives': <Object?>[
                <String, Object?>{'Transcript': 'お元気'},
              ],
            },
          ],
        },
      });
      expect(snap.finalizedTranscript, 'こんにちは。');
      expect(snap.interimTranscript, 'お元気');
    });

    test('redacts pre-signed WebSocket URLs and X-Amz query params', () {
      final redacted = sanitizeAwsSensitiveText(
        'WebSocketException failed connecting to '
        'wss://transcribestreaming.ap-southeast-1.amazonaws.com:8443/stream?X-Amz-Signature=deadbeef&X-Amz-Credential=abc',
      );

      expect(redacted, isNot(contains('deadbeef')));
      expect(redacted, isNot(contains('transcribestreaming.ap-southeast-1')));
      expect(redacted, contains('wss://<redacted>'));
      expect(session.toString(), isNot(contains('deadbeef')));
      expect(session.toString(), contains('transcribestreaming.ap-southeast-1.amazonaws.com'));
    });
  });

  group('AWS streaming session & audio repository contract', () {
    test('maps exact POST /api/Speech/streaming-session fields', () {
      final dto = SpeechStreamingSessionDto.fromEnvelope(_sessionEnvelope());

      expect(dto.provider, 'AmazonTranscribe');
      expect(dto.language, 'ja-JP');
      expect(dto.sampleRate, 16000);
      expect(dto.mediaEncoding, 'pcm');
      expect(dto.expiresInSeconds, 60);
      expect(
        dto.toDomain().safeHost,
        'transcribestreaming.ap-southeast-1.amazonaws.com',
      );
    });

    test('rejects non-AWS hosts, non-WSS URLs, or wrong audio config', () {
      final badHost = _sessionEnvelope();
      (badHost['result']! as Map<String, Object?>)['webSocketUrl'] =
          'wss://evil.example.com/stream';
      expect(
        () => SpeechStreamingSessionDto.fromEnvelope(badHost),
        throwsFormatException,
      );

      final badLang = _sessionEnvelope();
      (badLang['result']! as Map<String, Object?>)['language'] = 'en-US';
      expect(
        () => SpeechStreamingSessionDto.fromEnvelope(badLang),
        throwsFormatException,
      );

      final badRate = _sessionEnvelope();
      (badRate['result']! as Map<String, Object?>)['sampleRate'] = 44100;
      expect(
        () => SpeechStreamingSessionDto.fromEnvelope(badRate),
        throwsFormatException,
      );
    });

    test('repository calls verified POST /api/Speech/streaming-session route', () async {
      final client = _SpeechApiClient(_sessionEnvelope());
      final repository = ApiSpeechStreamingSessionRepository(client);

      final result = await repository.createStreamingSession();

      expect(client.lastMethod, 'POST');
      expect(client.lastPath, SpeechApiPaths.streamingSession);
      expect(result.provider, 'AmazonTranscribe');
      expect(result.language, 'ja-JP');
    });

    test('SpeechAudioRepository handles recognized=false and sets 180s timeout', () async {
      final client = _SpeechApiClient(<String, Object?>{
        'text': '',
        'recognized': false,
        'audioUrl': '',
      });
      final repo = SpeechAudioRepository(client);

      final text = await repo.transcribeAudio(
        bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
        fileName: 'speaking.wav',
      );

      expect(text, isEmpty);
      expect(client.lastPath, SpeechApiPaths.transcribe);
      expect(client.lastOptions?.receiveTimeout, const Duration(seconds: 180));
    });
  });

  group('AwsTranscribeSpeechRecognitionEngine over real WebSocket', () {
    test('streams PCM16 AudioEvents, parses TranscriptEvents, drains EOS & exports 16k WAV', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);

      final receivedFrames = <AwsEventStreamMessage>[];
      var receivedAudioBytes = 0;

      server.transform(WebSocketTransformer()).listen((socket) {
        socket.listen((raw) {
          final messages = decodeAwsEventStream(
            raw is Uint8List ? raw : Uint8List.fromList(raw as List<int>),
          );
          for (final msg in messages) {
            receivedFrames.add(msg);
            if (msg.rawPayload.isNotEmpty) {
              receivedAudioBytes += msg.rawPayload.length;
              if (receivedFrames.length == 1) {
                socket.add(
                  _buildServerEventFrame(
                    headers: const <String, String>{
                      ':content-type': 'application/json',
                      ':event-type': 'TranscriptEvent',
                      ':message-type': 'event',
                    },
                    payloadJson: <String, Object?>{
                      'Transcript': <String, Object?>{
                        'Results': <Object?>[
                          <String, Object?>{
                            'ResultId': 'r1',
                            'StartTime': 0.2,
                            'IsPartial': false,
                            'Alternatives': <Object?>[
                              <String, Object?>{'Transcript': '桜が綺麗です。'},
                            ],
                          },
                        ],
                      },
                    },
                  ),
                );
              }
            } else {
              // End-of-stream empty AudioEvent received: send trailing final result & close
              socket.add(
                _buildServerEventFrame(
                  headers: const <String, String>{
                    ':content-type': 'application/json',
                    ':event-type': 'TranscriptEvent',
                    ':message-type': 'event',
                  },
                  payloadJson: <String, Object?>{
                    'Transcript': <String, Object?>{
                      'Results': <Object?>[
                        <String, Object?>{
                          'ResultId': 'r2',
                          'StartTime': 1.2,
                          'IsPartial': false,
                          'Alternatives': <Object?>[
                            <String, Object?>{'Transcript': '春が来ました。'},
                          ],
                        },
                      ],
                    },
                  },
                ),
              );
              socket.close();
            }
          }
        });
      });

      final pcmInput = _FakePcmInput();
      final engine = AwsTranscribeSpeechRecognitionEngine(
        pcmInputFactory: () => pcmInput,
        validateAwsEndpoint: false,
      );
      addTearDown(engine.dispose);

      final emitted = <SpeechRecognitionUpdate>[];
      final sub = engine.updates.listen(emitted.add);
      addTearDown(sub.cancel);

      final localSession = SpeechStreamingSession(
        provider: 'AmazonTranscribe',
        webSocketUrl: 'ws://127.0.0.1:${server.port}/stream',
        language: 'ja-JP',
        sampleRate: 16000,
        mediaEncoding: 'pcm',
        expiresInSeconds: 60,
      );

      await engine.start(localSession);
      // Emit ~150ms of 16 kHz mono PCM16 tone (4,800 bytes) with audible amplitude
      pcmInput.emitTone(samples: 2400, amplitude: 8000);
      await Future<void>.delayed(const Duration(milliseconds: 80));

      await engine.stop();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(receivedAudioBytes, 4800);
      expect(receivedFrames.length, greaterThanOrEqualTo(2));
      expect(emitted.last.finalizedTranscript, '桜が綺麗です。 春が来ました。');
      expect(engine.latestDiagnostics.hasVoiceSignal, isTrue);

      final wav = await engine.takeRecordedWavBytes();
      expect(wav, isNotNull);
      expect(String.fromCharCodes(wav!.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(wav.length, 44 + 4800);
    });
  });

  group('Speech controller (all 8 failure & happy paths)', () {
    test('reports permission denied without requesting an AWS session', () async {
      final repository = _SpeechSessionRepository(session);
      final engine = _SpeechEngine();
      final container = _container(
        repository: repository,
        permission: const _SpeechPermission(false),
        engine: engine,
      );

      await container.read(speechControllerProvider.notifier).start();

      expect(
        container.read(speechControllerProvider).status,
        SpeechSessionStatus.permissionDenied,
      );
      expect(repository.calls, 0);
      expect(engine.startCalls, 0);
    });

    test('reports permanent microphone denial distinctly', () async {
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _DetailedSpeechPermission(
          SpeechPermissionOutcome.permanentlyDenied,
        ),
        engine: _SpeechEngine(),
      );

      await container.read(speechControllerProvider.notifier).start();

      final state = container.read(speechControllerProvider);
      expect(state.status, SpeechSessionStatus.permissionDenied);
      expect(state.isPermissionPermanentlyDenied, isTrue);
      expect(state.errorMessage, contains('Cài đặt'));
    });

    test('streams Japanese interim + finalized transcript and stops cleanly', () async {
      final engine = _SpeechEngine();
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
      );
      final controller = container.read(speechControllerProvider.notifier);

      await controller.start();
      engine.emit(
        const SpeechRecognitionUpdate(
          finalizedTranscript: '日本語を',
          interimTranscript: '勉強します',
          isListening: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(container.read(speechControllerProvider).transcript, '日本語を 勉強します');
      await controller.stop();
      expect(
        container.read(speechControllerProvider).status,
        SpeechSessionStatus.completed,
      );
      expect(engine.stopCalls, 1);
    });

    test('prevents duplicate start taps', () async {
      final engine = _SpeechEngine();
      final permission = _DeferredPermission();
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: permission,
        engine: engine,
      );
      final controller = container.read(speechControllerProvider.notifier);

      final first = controller.start();
      final second = controller.start();
      permission.complete(true);
      await Future.wait(<Future<void>>[first, second]);

      expect(engine.startCalls, 1);
    });

    test('classifies session transport failure as network error', () async {
      final container = _container(
        repository: _SpeechSessionRepository(session, error: const NetworkError()),
        permission: const _SpeechPermission(true),
        engine: _SpeechEngine(),
      );

      await container.read(speechControllerProvider.notifier).start();

      expect(
        container.read(speechControllerProvider).status,
        SpeechSessionStatus.networkError,
      );
    });

    test('provider stream failure preserves recognized Japanese transcript', () async {
      final engine = _SpeechEngine();
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
      );
      await container.read(speechControllerProvider.notifier).start();
      engine.emit(
        const SpeechRecognitionUpdate(
          finalizedTranscript: '桜が好きです。',
          hasProviderError: true,
          errorMessage: 'BadRequestException',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      final state = container.read(speechControllerProvider);
      expect(state.status, SpeechSessionStatus.providerError);
      expect(state.transcript, '桜が好きです。');
    });

    test('preserves provider error emitted synchronously during engine start', () async {
      final engine = _SpeechEngine(
        onStartEmit: const SpeechRecognitionUpdate(
          hasProviderError: true,
          errorMessage: 'WebSocket 403 wss://transcribestreaming.ap-southeast-1.amazonaws.com?X-Amz-Signature=secret',
          isListening: false,
        ),
      );
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
      );

      await container.read(speechControllerProvider.notifier).start();

      final state = container.read(speechControllerProvider);
      expect(state.status, SpeechSessionStatus.providerError);
      expect(state.errorMessage, isNotEmpty);
      expect(state.errorMessage, isNot(contains('secret')));
    });

    test('transitions out of listening when AWS stream closes unexpectedly', () async {
      final engine = _SpeechEngine();
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
      );

      await container.read(speechControllerProvider.notifier).start();
      engine.emit(const SpeechRecognitionUpdate(isListening: true));
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(speechControllerProvider).status,
        SpeechSessionStatus.listening,
      );

      engine.emit(const SpeechRecognitionUpdate(isListening: false));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final state = container.read(speechControllerProvider);
      expect(state.status, SpeechSessionStatus.noSpeechDetected);
      expect(state.transcript, isEmpty);
      expect(state.errorMessage, isNotEmpty);
    });

    test('no-speech timeout and max-session timer stop listening cleanly', () async {
      final engine = _SpeechEngine();
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
        noSpeechTimeout: const Duration(milliseconds: 30),
      );

      await container.read(speechControllerProvider.notifier).start();
      await Future<void>.delayed(const Duration(milliseconds: 70));

      final state = container.read(speechControllerProvider);
      expect(engine.stopCalls, greaterThanOrEqualTo(1));
      expect(state.status, SpeechSessionStatus.noSpeechDetected);
      expect(state.errorMessage, isNotEmpty);

      final timedEngine = _SpeechEngine();
      final maxContainer = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: timedEngine,
        maxSessionDuration: const Duration(milliseconds: 35),
      );
      await maxContainer.read(speechControllerProvider.notifier).start();
      timedEngine.emit(
        const SpeechRecognitionUpdate(
          finalizedTranscript: 'おはようございます',
          isListening: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(
        maxContainer.read(speechControllerProvider).status,
        SpeechSessionStatus.completed,
      );
      expect(
        maxContainer.read(speechControllerProvider).transcript,
        'おはようございます',
      );
    });

    test('zero-frame mic reports hardware error & silent mic skips fallback upload', () async {
      final zeroFrameEngine = _RecordedSpeechEngine(
        diagnostics: const SpeechCaptureDiagnostics(framesReceived: 0),
        wavBytes: null,
      );
      final zeroContainer = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: zeroFrameEngine,
      );
      await zeroContainer.read(speechControllerProvider.notifier).start();
      await zeroContainer.read(speechControllerProvider.notifier).stop();
      expect(
        zeroContainer.read(speechControllerProvider).status,
        SpeechSessionStatus.providerError,
      );

      var fallbackCalled = false;
      final silentEngine = _RecordedSpeechEngine(
        diagnostics: const SpeechCaptureDiagnostics(
          framesReceived: 20,
          totalBytes: 64000,
          peakDb: -98.0,
          rmsDb: -98.0,
          hasVoiceSignal: false,
        ),
        wavBytes: Uint8List.fromList(<int>[82, 73, 70, 70]),
      );
      final silentContainer = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: silentEngine,
        fallbackTranscriber: (bytes, fileName) async {
          fallbackCalled = true;
          return 'should not upload';
        },
      );

      await silentContainer.read(speechControllerProvider.notifier).start();
      await silentContainer.read(speechControllerProvider.notifier).stop();

      final silentState = silentContainer.read(speechControllerProvider);
      expect(fallbackCalled, isFalse);
      expect(silentState.status, SpeechSessionStatus.noSpeechDetected);
      expect(silentState.errorMessage, contains('-98.0 dBFS'));
    });

    test('recorded voice signal falls back to AWS batch transcribe when stream is empty', () async {
      Uint8List? uploadedBytes;
      String? uploadedName;
      final engine = _RecordedSpeechEngine(
        diagnostics: const SpeechCaptureDiagnostics(
          framesReceived: 24,
          totalBytes: 76800,
          peakDb: -24.5,
          rmsDb: -33.2,
          hasVoiceSignal: true,
        ),
        wavBytes: Uint8List.fromList(<int>[82, 73, 70, 70, 1, 2, 3, 4]),
      );
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
        fallbackTranscriber: (bytes, fileName) async {
          uploadedBytes = bytes;
          uploadedName = fileName;
          return '日本語の勉強が楽しいです。';
        },
      );

      await container.read(speechControllerProvider.notifier).start();
      await container.read(speechControllerProvider.notifier).stop();

      final state = container.read(speechControllerProvider);
      expect(uploadedBytes, isNotNull);
      expect(uploadedName, 'speaking-practice.wav');
      expect(state.status, SpeechSessionStatus.completed);
      expect(state.transcript, '日本語の勉強が楽しいです。');
      expect(state.recordedWavBytes, isNotNull);
    });

    test('handles stop during startup and multiple consecutive sessions cleanly', () async {
      final deferredPerm = _DeferredPermission();
      final startupEngine = _SpeechEngine();
      final startupContainer = _container(
        repository: _SpeechSessionRepository(session),
        permission: deferredPerm,
        engine: startupEngine,
      );
      final startupCtrl = startupContainer.read(speechControllerProvider.notifier);
      final pendingStart = startupCtrl.start();
      await startupCtrl.stop();
      deferredPerm.complete(true);
      await pendingStart;
      expect(
        startupContainer.read(speechControllerProvider).status,
        SpeechSessionStatus.idle,
      );

      final engine = _SpeechEngine();
      final container = _container(
        repository: _SpeechSessionRepository(session),
        permission: const _SpeechPermission(true),
        engine: engine,
      );
      final controller = container.read(speechControllerProvider.notifier);

      // Session 1
      await controller.start();
      engine.emit(
        const SpeechRecognitionUpdate(
          finalizedTranscript: '最初の文です。',
          isListening: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await controller.stop();
      expect(container.read(speechControllerProvider).transcript, '最初の文です。');

      // Reset & Session 2 (must not leak session 1 prefix)
      controller.clear();
      await controller.start();
      engine.emit(
        const SpeechRecognitionUpdate(
          finalizedTranscript: '次の文です。',
          isListening: true,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      await controller.stop();
      expect(container.read(speechControllerProvider).transcript, '次の文です。');
      expect(engine.startCalls, 2);
      expect(engine.stopCalls, 2);
    });
  });
}

Uint8List _buildServerEventFrame({
  required Map<String, String> headers,
  required Map<String, Object?> payloadJson,
}) {
  final headerParts = <int>[];
  headers.forEach((key, value) {
    final kb = utf8.encode(key);
    final vb = utf8.encode(value);
    headerParts
      ..add(kb.length)
      ..addAll(kb)
      ..add(7)
      ..add((vb.length >> 8) & 0xFF)
      ..add(vb.length & 0xFF)
      ..addAll(vb);
  });
  final payloadBytes = utf8.encode(jsonEncode(payloadJson));
  final total = 16 + headerParts.length + payloadBytes.length;
  final out = Uint8List(total);
  final view = ByteData.sublistView(out);
  view.setUint32(0, total, Endian.big);
  view.setUint32(4, headerParts.length, Endian.big);
  view.setUint32(8, awsCrc32(out, 0, 8), Endian.big);
  out.setRange(12, 12 + headerParts.length, headerParts);
  out.setRange(
    12 + headerParts.length,
    12 + headerParts.length + payloadBytes.length,
    payloadBytes,
  );
  view.setUint32(total - 4, awsCrc32(out, 0, total - 4), Endian.big);
  return out;
}

ProviderContainer _container({
  required SpeechStreamingSessionRepository repository,
  required SpeechPermissionGateway permission,
  required SpeechRecognitionEngine engine,
  SpeechAudioFallbackTranscriber? fallbackTranscriber,
  Duration? noSpeechTimeout,
  Duration? maxSessionDuration,
}) {
  final container = ProviderContainer(
    overrides: [
      speechStreamingSessionRepositoryProvider.overrideWithValue(repository),
      speechPermissionGatewayProvider.overrideWithValue(permission),
      speechRecognitionEngineProvider.overrideWithValue(engine),
      if (fallbackTranscriber != null)
        speechAudioFallbackProvider.overrideWithValue(fallbackTranscriber),
      if (noSpeechTimeout != null)
        speechNoSpeechTimeoutProvider.overrideWithValue(noSpeechTimeout),
      if (maxSessionDuration != null)
        speechMaxSessionDurationProvider.overrideWithValue(maxSessionDuration),
    ],
  );
  final subscription = container.listen(
    speechControllerProvider,
    (_, _) {},
    fireImmediately: true,
  );
  addTearDown(subscription.close);
  addTearDown(container.dispose);
  return container;
}

Map<String, Object?> _sessionEnvelope() => <String, Object?>{
  'statusCode': 200,
  'isSuccess': true,
  'result': <String, Object?>{
    'provider': 'AmazonTranscribe',
    'webSocketUrl':
        'wss://transcribestreaming.ap-southeast-1.amazonaws.com:8443/stream-transcription-websocket?X-Amz-Algorithm=AWS4-HMAC-SHA256',
    'language': 'ja-JP',
    'sampleRate': 16000,
    'mediaEncoding': 'pcm',
    'expiresInSeconds': 60,
  },
};

class _SpeechApiClient extends ApiClient {
  _SpeechApiClient(this.body) : super(Dio(), const ApiErrorMapper());

  final Object? body;
  String? lastPath;
  String? lastMethod;
  Options? lastOptions;

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    lastMethod = 'POST';
    lastPath = path;
    lastOptions = options;
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: body as T,
    );
  }
}

class _SpeechSessionRepository implements SpeechStreamingSessionRepository {
  _SpeechSessionRepository(this.session, {this.error});

  final SpeechStreamingSession session;
  final Object? error;
  int calls = 0;

  @override
  Future<SpeechStreamingSession> createStreamingSession() async {
    calls++;
    if (error != null) throw error!;
    return session;
  }
}

class _SpeechPermission implements SpeechPermissionGateway {
  const _SpeechPermission(this.granted);

  final bool granted;

  @override
  Future<bool> requestMicrophonePermission() async => granted;
}

class _DetailedSpeechPermission implements DetailedSpeechPermissionGateway {
  const _DetailedSpeechPermission(this.outcome);

  final SpeechPermissionOutcome outcome;

  @override
  Future<SpeechPermissionOutcome> checkAndRequestMicrophonePermission() async =>
      outcome;

  @override
  Future<bool> requestMicrophonePermission() async =>
      outcome == SpeechPermissionOutcome.granted;
}

class _DeferredPermission implements SpeechPermissionGateway {
  final Completer<bool> _completer = Completer<bool>();

  void complete(bool value) => _completer.complete(value);

  @override
  Future<bool> requestMicrophonePermission() => _completer.future;
}

class _FakePcmInput implements SpeechPcmInput {
  final StreamController<Uint8List> _controller =
      StreamController<Uint8List>.broadcast();

  @override
  Future<List<String>> listDeviceLabels() async => const <String>[
    '1:Built-In Mic',
  ];

  @override
  Future<void> onConfigChanged(
    void Function(int sampleRateHz, int numChannels) listener,
  ) async {}

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRateHz,
    required int numChannels,
  }) async => _controller.stream;

  void emitTone({required int samples, required int amplitude}) {
    final bytes = Uint8List(samples * 2);
    final view = ByteData.sublistView(bytes);
    for (var i = 0; i < samples; i++) {
      final value = (i % 2 == 0) ? amplitude : -amplitude;
      view.setInt16(i * 2, value, Endian.little);
    }
    _controller.add(bytes);
  }

  @override
  Future<void> stopAndDispose() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

class _SpeechEngine implements SpeechRecognitionEngine {
  _SpeechEngine({this.onStartEmit});

  final SpeechRecognitionUpdate? onStartEmit;
  final StreamController<SpeechRecognitionUpdate> _updates =
      StreamController<SpeechRecognitionUpdate>.broadcast();
  int startCalls = 0;
  int stopCalls = 0;

  @override
  Stream<SpeechRecognitionUpdate> get updates => _updates.stream;

  void emit(SpeechRecognitionUpdate update) => _updates.add(update);

  @override
  Future<void> start(SpeechStreamingSession session) async {
    startCalls++;
    if (onStartEmit != null) {
      _updates.add(onStartEmit!);
    }
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    if (!_updates.isClosed) await _updates.close();
  }
}

class _RecordedSpeechEngine extends _SpeechEngine
    implements RecordedAudioSpeechEngine {
  _RecordedSpeechEngine({
    required this.diagnostics,
    required this.wavBytes,
  });

  final SpeechCaptureDiagnostics diagnostics;
  final Uint8List? wavBytes;

  @override
  SpeechCaptureDiagnostics get latestDiagnostics => diagnostics;

  @override
  Future<Uint8List?> takeRecordedWavBytes() async => wavBytes;
}
