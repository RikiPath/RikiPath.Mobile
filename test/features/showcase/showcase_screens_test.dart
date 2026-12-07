import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/widgets/riki_toast_host.dart';
import 'package:rikipath_mobile/features/speech/application/speech_controller.dart';
import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';
import 'package:rikipath_mobile/features/speech/presentation/speech_to_text_screen.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:rikipath_mobile/features/text_scan/application/text_scan_controller.dart';
import 'package:rikipath_mobile/features/text_scan/domain/text_scan.dart';
import 'package:rikipath_mobile/features/text_scan/presentation/text_scan_screen.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

void main() {
  test('showcase routes stay inside the Practice branch', () {
    expect(AppRoutes.speechPractice, '/practice/speech');
    expect(AppRoutes.textScan, '/practice/scan-text');
  });

  testWidgets('Speech screen renders permission denial without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final engine = _ScreenSpeechEngine();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          speechPermissionGatewayProvider.overrideWithValue(
            const _ScreenSpeechPermission(false),
          ),
          speechStreamingSessionRepositoryProvider.overrideWithValue(
            const _ScreenSpeechStreamingSessionRepository(),
          ),
          speechRecognitionEngineProvider.overrideWithValue(engine),
        ],
        child: _localizedApp(const SpeechToTextScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('speech_start_button')));
    await tester.pumpAndSettle();

    expect(find.text('Cần quyền sử dụng micro'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await engine.dispose();
  });

  testWidgets('Speech screen stops recognition when it is disposed', (
    tester,
  ) async {
    final engine = _ScreenSpeechEngine();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          speechPermissionGatewayProvider.overrideWithValue(
            const _ScreenSpeechPermission(true),
          ),
          speechStreamingSessionRepositoryProvider.overrideWithValue(
            const _ScreenSpeechStreamingSessionRepository(),
          ),
          speechRecognitionEngineProvider.overrideWithValue(engine),
        ],
        child: _localizedApp(const SpeechToTextScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('speech_start_button')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(engine.stopCalls, greaterThanOrEqualTo(1));
    await engine.dispose();
  });

  testWidgets(
    'Speech screen hides suggestion card & idle mic notice while preserving AI quota badge',
    (tester) async {
      final engine = _ScreenSpeechEngine();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            speechPermissionGatewayProvider.overrideWithValue(
              const _ScreenSpeechPermission(true),
            ),
            speechStreamingSessionRepositoryProvider.overrideWithValue(
              const _ScreenSpeechStreamingSessionRepository(),
            ),
            speechRecognitionEngineProvider.overrideWithValue(engine),
            apiClientProvider.overrideWithValue(
              ApiClient(Dio(), const ApiErrorMapper()),
            ),
            studyAccessProvider.overrideWith(
              (_) async => const StudyAccessStatus(
                active: true,
                speaking: false,
                writing: false,
                aiGradingUsesRemaining: 0,
                speakingUsesRemaining: 3,
                writingUsesRemaining: 0,
                learningPathUsesRemaining: 0,
                purchases: <PurchasedSubscriptionRecord>[],
              ),
            ),
          ],
          child: _localizedApp(const SpeechToTextScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Câu gợi ý'), findsNothing);
      expect(find.text('日本語の話し方を練習しています。'), findsNothing);
      expect(
        find.text(
          'Micro chỉ hoạt động khi bạn nhấn bắt đầu và sẽ dừng khi rời màn hình.',
        ),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('speech_quota_badge')),
        findsOneWidget,
      );
      expect(find.text('Lượt AI còn lại: 0 · 1 lượt/lần chấm'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await engine.dispose();
    },
  );

  testWidgets(
    'Speech screen displays Settings button on permanent mic denial',
    (tester) async {
      final engine = _ScreenSpeechEngine();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            speechPermissionGatewayProvider.overrideWithValue(
              const _ScreenDetailedPermission(
                SpeechPermissionOutcome.permanentlyDenied,
              ),
            ),
            speechStreamingSessionRepositoryProvider.overrideWithValue(
              const _ScreenSpeechStreamingSessionRepository(),
            ),
            speechRecognitionEngineProvider.overrideWithValue(engine),
          ],
          child: _localizedApp(const SpeechToTextScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -520));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('speech_start_button')));
      await tester.pumpAndSettle();

      expect(find.text('Cần quyền sử dụng micro'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('speech_open_settings_button')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await engine.dispose();
    },
  );

  testWidgets(
    'Speech screen shows no-speech warning instead of staying stuck listening',
    (tester) async {
      final engine = _ScreenSpeechEngine();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            speechPermissionGatewayProvider.overrideWithValue(
              const _ScreenSpeechPermission(true),
            ),
            speechStreamingSessionRepositoryProvider.overrideWithValue(
              const _ScreenSpeechStreamingSessionRepository(),
            ),
            speechRecognitionEngineProvider.overrideWithValue(engine),
          ],
          child: _localizedApp(const SpeechToTextScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -520));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('speech_start_button')));
      await tester.pumpAndSettle();

      engine.emit(const SpeechRecognitionUpdate(isListening: true));
      await tester.pump();
      engine.emit(const SpeechRecognitionUpdate(isListening: false));
      await tester.pumpAndSettle();

      expect(find.text('Không nhận diện được giọng nói'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('speech_start_button')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await engine.dispose();
    },
  );

  testWidgets(
    'Speech screen hides transcript text and shows recorded audio replay player after stopping',
    (tester) async {
      final engine = _ScreenRecordedSpeechEngine();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            speechPermissionGatewayProvider.overrideWithValue(
              const _ScreenSpeechPermission(true),
            ),
            speechStreamingSessionRepositoryProvider.overrideWithValue(
              const _ScreenSpeechStreamingSessionRepository(),
            ),
            speechRecognitionEngineProvider.overrideWithValue(engine),
          ],
          child: _localizedApp(const SpeechToTextScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -520));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('speech_start_button')));
      await tester.pumpAndSettle();

      engine.emit(
        const SpeechRecognitionUpdate(
          interimTranscript: '日本語を勉強しています',
          isListening: true,
          diagnostics: SpeechCaptureDiagnostics(
            framesReceived: 10,
            totalBytes: 64000,
            peakDb: -20.0,
            rmsDb: -28.0,
            hasVoiceSignal: true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.byKey(const ValueKey<String>('speech_transcript')),
        findsNothing,
      );
      expect(find.text('Nội dung nhận dạng'), findsNothing);
      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('speech_stop_button')),
      );
      expect(
        find.byKey(const ValueKey<String>('speech_stop_button')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey<String>('speech_stop_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('speech_transcript')),
        findsNothing,
      );
      expect(find.text('Nội dung nhận dạng'), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('speech_audio_player')),
        findsOneWidget,
      );
      expect(find.text('Nghe lại bản thu của bạn'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('speech_audio_play_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('speech_audio_speed_button')),
        findsOneWidget,
      );
      expect(find.text('00:00 / 00:02'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('speech_grade_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('speech_clear_button')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await engine.dispose();
    },
  );

  testWidgets('Text Scan preserves layout and exposes editable OCR result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final image = TextScanImage(
      bytes: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      ),
      fileName: 'essay.png',
      contentType: 'image/png',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          textScanImagePickerProvider.overrideWithValue(
            _ScreenTextScanPicker(image),
          ),
          textScanRepositoryProvider.overrideWithValue(
            const _ScreenTextScanRepository(),
          ),
        ],
        child: _localizedApp(const TextScanScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('text_scan_choose_button')),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('text_scan_submit_button')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('text_scan_preview')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('text_scan_result_field')),
      findsOneWidget,
    );
    expect(find.text('今日は日本語を勉強します。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _localizedApp(Widget home) {
  return MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.light,
    home: RikiToastHost(child: home),
  );
}

class _ScreenSpeechPermission implements SpeechPermissionGateway {
  const _ScreenSpeechPermission(this.value);

  final bool value;

  @override
  Future<bool> requestMicrophonePermission() async => value;
}

class _ScreenSpeechStreamingSessionRepository
    implements SpeechStreamingSessionRepository {
  const _ScreenSpeechStreamingSessionRepository();

  @override
  Future<SpeechStreamingSession> createStreamingSession() async =>
      const SpeechStreamingSession(
        provider: 'AmazonTranscribe',
        webSocketUrl:
            'wss://transcribestreaming.ap-southeast-1.amazonaws.com:8443/stream',
        language: 'ja-JP',
        sampleRate: 16000,
        mediaEncoding: 'pcm',
        expiresInSeconds: 60,
      );
}

class _ScreenDetailedPermission implements DetailedSpeechPermissionGateway {
  const _ScreenDetailedPermission(this.outcome);

  final SpeechPermissionOutcome outcome;

  @override
  Future<SpeechPermissionOutcome> checkAndRequestMicrophonePermission() async =>
      outcome;

  @override
  Future<bool> requestMicrophonePermission() async =>
      outcome == SpeechPermissionOutcome.granted;
}

class _ScreenSpeechEngine implements SpeechRecognitionEngine {
  final StreamController<SpeechRecognitionUpdate> _controller =
      StreamController<SpeechRecognitionUpdate>.broadcast();
  int stopCalls = 0;

  @override
  Stream<SpeechRecognitionUpdate> get updates => _controller.stream;

  void emit(SpeechRecognitionUpdate update) => _controller.add(update);

  @override
  Future<void> start(SpeechStreamingSession session) async {}

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    if (!_controller.isClosed) await _controller.close();
  }
}

class _ScreenRecordedSpeechEngine extends _ScreenSpeechEngine
    implements RecordedAudioSpeechEngine {
  @override
  SpeechCaptureDiagnostics get latestDiagnostics =>
      const SpeechCaptureDiagnostics(
        framesReceived: 10,
        totalBytes: 64000,
        peakDb: -20.0,
        rmsDb: -28.0,
        hasVoiceSignal: true,
      );

  @override
  Future<Uint8List?> takeRecordedWavBytes() async {
    final wav = Uint8List(44 + 64000);
    wav.setRange(0, 4, 'RIFF'.codeUnits);
    wav.setRange(8, 12, 'WAVE'.codeUnits);
    return wav;
  }
}

class _ScreenTextScanPicker implements TextScanImagePicker {
  const _ScreenTextScanPicker(this.image);

  final TextScanImage image;

  @override
  Future<TextScanImage?> pickFromGallery() async => image;
}

class _ScreenTextScanRepository implements TextScanRepository {
  const _ScreenTextScanRepository();

  @override
  Future<TextScanResult> scan(TextScanImage image) async {
    return const TextScanResult(text: '今日は日本語を勉強します。');
  }
}
