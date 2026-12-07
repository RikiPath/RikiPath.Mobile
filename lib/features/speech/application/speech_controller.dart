import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/speech/data/api_speech_streaming_session_repository.dart';
import 'package:rikipath_mobile/features/speech/data/aws_transcribe_event_stream.dart';
import 'package:rikipath_mobile/features/speech/data/device_speech_services.dart';
import 'package:rikipath_mobile/features/speech/data/speech_audio_repository.dart';
import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';

typedef SpeechAudioFallbackTranscriber =
    Future<String> Function(Uint8List wavBytes, String fileName);

final speechStreamingSessionRepositoryProvider =
    Provider<SpeechStreamingSessionRepository>((ref) {
      return ApiSpeechStreamingSessionRepository(ref.watch(apiClientProvider));
    });

final speechPermissionGatewayProvider = Provider<SpeechPermissionGateway>((
  ref,
) {
  return RecordSpeechPermissionGateway();
});

final speechRecognitionEngineProvider =
    Provider.autoDispose<SpeechRecognitionEngine>((ref) {
      final engine = AwsTranscribeSpeechRecognitionEngine();
      ref.onDispose(() => unawaited(engine.dispose()));
      return engine;
    });

final speechAudioFallbackProvider = Provider<SpeechAudioFallbackTranscriber>((
  ref,
) {
  return (wavBytes, fileName) => ref
      .read(speechAudioRepositoryProvider)
      .transcribeAudio(bytes: wavBytes, fileName: fileName);
});

final speechNoSpeechTimeoutProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 12),
);

final speechMaxSessionDurationProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 29),
);

final speechControllerProvider =
    NotifierProvider.autoDispose<SpeechController, SpeechSessionState>(
      SpeechController.new,
    );

class SpeechController extends Notifier<SpeechSessionState> {
  Timer? _noSpeechTimer;
  Timer? _maxDurationTimer;
  StreamSubscription<SpeechRecognitionUpdate>? _updatesSubscription;
  String _sessionPrefix = '';
  bool _startInFlight = false;
  bool _hasSeenListening = false;
  bool _finalizing = false;
  int _sessionGeneration = 0;
  late SpeechRecognitionEngine _engine;

  @override
  SpeechSessionState build() {
    _engine = ref.watch(speechRecognitionEngineProvider);
    _updatesSubscription = _engine.updates.listen(_applyUpdate);
    ref.onDispose(() {
      _cancelTimers();
      unawaited(_updatesSubscription?.cancel());
      unawaited(_engine.stop());
    });
    return const SpeechSessionState();
  }

  Future<void> start() async {
    if (_startInFlight ||
        _finalizing ||
        state.status == SpeechSessionStatus.listening) {
      return;
    }
    _startInFlight = true;
    _hasSeenListening = false;
    final generation = ++_sessionGeneration;
    _cancelTimers();
    debugPrint(
      '[Speech][Controller] start generation=$generation '
      'prefixLen=${state.finalizedTranscript.trim().length}',
    );
    state = state.copyWith(
      status: SpeechSessionStatus.requestingPermission,
      interimTranscript: '',
      clearError: true,
      isPermissionPermanentlyDenied: false,
      clearRecordedAudio: true,
      diagnostics: const SpeechCaptureDiagnostics(),
    );
    try {
      final permissionGateway = ref.read(speechPermissionGatewayProvider);
      final SpeechPermissionOutcome outcome;
      if (permissionGateway is DetailedSpeechPermissionGateway) {
        outcome = await permissionGateway.checkAndRequestMicrophonePermission();
      } else {
        final granted = await permissionGateway.requestMicrophonePermission();
        outcome = granted
            ? SpeechPermissionOutcome.granted
            : SpeechPermissionOutcome.denied;
      }
      if (!ref.mounted || generation != _sessionGeneration) return;
      debugPrint('[Speech][Controller] permission outcome=$outcome');
      if (outcome != SpeechPermissionOutcome.granted) {
        final permanentlyDenied =
            outcome == SpeechPermissionOutcome.permanentlyDenied;
        state = state.copyWith(
          status: SpeechSessionStatus.permissionDenied,
          isPermissionPermanentlyDenied: permanentlyDenied,
          errorMessage: permanentlyDenied
              ? 'Quyền micro đã bị từ chối vĩnh viễn. Vui lòng mở Cài đặt ứng dụng để cấp quyền Micro.'
              : 'Cần cấp quyền sử dụng micro để nhận diện giọng nói tiếng Nhật.',
        );
        return;
      }

      state = state.copyWith(status: SpeechSessionStatus.ready);
      debugPrint(
        '[Speech][Session] requesting AWS streaming session from backend',
      );
      final session = await ref
          .read(speechStreamingSessionRepositoryProvider)
          .createStreamingSession();
      if (!ref.mounted || generation != _sessionGeneration) return;
      debugPrint(
        '[Speech][Session] created provider=${session.provider} '
        'host=${session.safeHost} lang=${session.language} '
        'rate=${session.sampleRate} ttl=${session.expiresInSeconds}s',
      );
      _sessionPrefix = state.finalizedTranscript.trim();
      await _engine.start(session);
      if (!ref.mounted || generation != _sessionGeneration) {
        await _engine.stop();
        return;
      }
      if (state.status == SpeechSessionStatus.providerError ||
          state.status == SpeechSessionStatus.networkError) {
        debugPrint(
          '[Speech][Controller] aborting transition to listening; '
          'engine reported ${state.status} (${state.errorMessage})',
        );
        _cancelTimers();
        return;
      }
      state = state.copyWith(status: SpeechSessionStatus.listening);
      debugPrint('[Speech][Controller] listening active (AWS streaming)');
      _armWatchdogs(generation);
    } catch (error) {
      final safeErr = sanitizeAwsSensitiveText(error.toString());
      debugPrint('[Speech][Controller] start error=$safeErr');
      if (!ref.mounted || generation != _sessionGeneration) return;
      _cancelTimers();
      final status = _statusFor(error);
      state = state.copyWith(
        status: status,
        errorMessage: _friendlyErrorMessage(error, status),
      );
      await _engine.stop();
    } finally {
      _startInFlight = false;
    }
  }

  Future<void> stop() async {
    if (state.status != SpeechSessionStatus.listening && !_startInFlight) {
      return;
    }
    final generation = ++_sessionGeneration;
    _cancelTimers();

    // If user cancelled during permission/session setup before capture began,
    // reset cleanly without flashing a no-speech error banner.
    if (_startInFlight &&
        state.status != SpeechSessionStatus.listening &&
        !_hasSeenListening) {
      debugPrint('[Speech][Controller] cancelled during startup');
      _startInFlight = false;
      await _engine.stop();
      if (!ref.mounted || generation != _sessionGeneration) return;
      state = SpeechSessionState(
        status: _sessionPrefix.isEmpty
            ? SpeechSessionStatus.idle
            : SpeechSessionStatus.completed,
        finalizedTranscript: _sessionPrefix,
      );
      return;
    }

    await _finalizeSession(
      generation: generation,
      reason: 'manual_stop',
      stopEngineFirst: true,
    );
  }

  void clear() {
    if (state.isBusy) return;
    _cancelTimers();
    _sessionPrefix = '';
    _hasSeenListening = false;
    state = const SpeechSessionState();
  }

  Future<void> retry() async {
    if (state.isBusy) return;
    await start();
  }

  void _applyUpdate(SpeechRecognitionUpdate update) {
    if (!ref.mounted) return;
    final joinedFinalized = _joinTranscript(
      _sessionPrefix,
      update.finalizedTranscript,
    );

    if (update.hasProviderError) {
      final safeMsg = update.errorMessage != null
          ? sanitizeAwsSensitiveText(update.errorMessage!)
          : '';
      debugPrint(
        '[Speech][Controller] provider error update="$safeMsg" '
        'preserved="$joinedFinalized"',
      );
      _cancelTimers();
      final friendly = safeMsg.trim().isNotEmpty
          ? _humanizeProviderError(safeMsg)
          : 'Dịch vụ nhận diện giọng nói AWS gặp sự cố. Vui lòng thử lại.';
      state = state.copyWith(
        status: SpeechSessionStatus.providerError,
        finalizedTranscript: joinedFinalized,
        interimTranscript: update.interimTranscript,
        errorMessage: friendly,
        diagnostics: update.diagnostics,
      );
      if (!_finalizing) {
        unawaited(_engine.stop());
      }
      return;
    }

    if (update.isListening) {
      _hasSeenListening = true;
      if (update.finalizedTranscript.trim().isNotEmpty ||
          update.interimTranscript.trim().isNotEmpty) {
        _noSpeechTimer?.cancel();
      }
      state = state.copyWith(
        status: state.status == SpeechSessionStatus.processing
            ? SpeechSessionStatus.processing
            : SpeechSessionStatus.listening,
        finalizedTranscript: joinedFinalized,
        interimTranscript: update.interimTranscript,
        diagnostics: update.diagnostics,
        clearError: true,
      );
      return;
    }

    state = state.copyWith(
      finalizedTranscript: joinedFinalized,
      interimTranscript: update.interimTranscript,
      diagnostics: update.diagnostics,
    );

    if (state.status == SpeechSessionStatus.listening &&
        _hasSeenListening &&
        !_finalizing) {
      debugPrint(
        '[Speech][Controller] engine stopped unexpectedly while listening '
        '(frames=${update.diagnostics.framesReceived}, '
        'hasVoice=${update.diagnostics.hasVoiceSignal})',
      );
      final generation = ++_sessionGeneration;
      unawaited(
        _finalizeSession(
          generation: generation,
          reason: 'engine_stopped_unexpectedly',
          stopEngineFirst: true,
        ),
      );
    }
  }

  Future<void> _finalizeSession({
    required int generation,
    required String reason,
    required bool stopEngineFirst,
  }) async {
    if (_finalizing || !ref.mounted) return;
    _finalizing = true;
    _startInFlight = false;
    _cancelTimers();
    debugPrint(
      '[Speech][Controller] finalizing reason=$reason gen=$generation',
    );
    state = state.copyWith(status: SpeechSessionStatus.processing);

    try {
      if (stopEngineFirst) {
        await _engine.stop();
      }
      if (!ref.mounted || generation != _sessionGeneration) return;

      final streamedTranscript = state.transcript.trim();
      final engine = _engine;
      Uint8List? wavBytes;
      var diagnostics = state.diagnostics;
      if (engine is RecordedAudioSpeechEngine) {
        diagnostics = engine.latestDiagnostics;
        wavBytes = await engine.takeRecordedWavBytes();
      }
      if (!ref.mounted || generation != _sessionGeneration) return;

      if (streamedTranscript.isNotEmpty &&
          containsJapaneseScript(streamedTranscript)) {
        debugPrint(
          '[Speech][Controller] completed from AWS stream reason=$reason '
          'len=${streamedTranscript.length} wavBytes=${wavBytes?.length ?? 0}',
        );
        state = SpeechSessionState(
          status: SpeechSessionStatus.completed,
          finalizedTranscript: streamedTranscript,
          diagnostics: diagnostics,
          recordedWavBytes: wavBytes,
        );
        _sessionPrefix = streamedTranscript;
        return;
      }

      if (engine is RecordedAudioSpeechEngine) {
        if (diagnostics.framesReceived == 0) {
          debugPrint(
            '[Speech][Controller] empty transcript & 0 mic frames ($reason)',
          );
          state = SpeechSessionState(
            status: SpeechSessionStatus.providerError,
            finalizedTranscript: _sessionPrefix,
            errorMessage:
                'Không nhận được dữ liệu âm thanh từ micro. Hãy kiểm tra quyền micro hoặc cấu hình đầu vào âm thanh.',
            diagnostics: diagnostics,
          );
          return;
        }

        if (!diagnostics.hasVoiceSignal ||
            wavBytes == null ||
            wavBytes.isEmpty) {
          debugPrint(
            '[Speech][Controller] empty transcript & no voice signal '
            'frames=${diagnostics.framesReceived} '
            'peakDb=${diagnostics.peakDb.toStringAsFixed(1)}',
          );
          state = SpeechSessionState(
            status: SpeechSessionStatus.noSpeechDetected,
            finalizedTranscript: _sessionPrefix,
            errorMessage:
                'Không phát hiện giọng nói (tín hiệu micro ${diagnostics.peakDb.toStringAsFixed(1)} dBFS). '
                'Hãy nói gần micro hơn hoặc kiểm tra Host Microphone Access trên Emulator.',
            diagnostics: diagnostics,
            recordedWavBytes: wavBytes,
          );
          return;
        }

        debugPrint(
          '[Speech][Fallback] AWS stream yielded no Japanese text despite '
          'voice signal (peakDb=${diagnostics.peakDb.toStringAsFixed(1)}); '
          'uploading ${wavBytes.length} WAV bytes to /api/Speech/transcribe',
        );
        final fallback = ref.read(speechAudioFallbackProvider);
        final fallbackText = (await fallback(
          wavBytes,
          'speaking-practice.wav',
        )).trim();
        if (!ref.mounted || generation != _sessionGeneration) return;

        if (fallbackText.isNotEmpty && containsJapaneseScript(fallbackText)) {
          final merged = _joinTranscript(_sessionPrefix, fallbackText);
          debugPrint(
            '[Speech][Fallback] recovered AWS batch transcript len=${merged.length}',
          );
          state = SpeechSessionState(
            status: SpeechSessionStatus.completed,
            finalizedTranscript: merged,
            diagnostics: diagnostics,
            recordedWavBytes: wavBytes,
          );
          _sessionPrefix = merged;
          return;
        }

        debugPrint('[Speech][Fallback] /api/Speech/transcribe returned empty');
        state = SpeechSessionState(
          status: SpeechSessionStatus.noSpeechDetected,
          finalizedTranscript: _sessionPrefix,
          errorMessage:
              'Không nhận diện được nội dung tiếng Nhật từ bản ghi âm. Vui lòng nói rõ ràng hơn và thử lại.',
          diagnostics: diagnostics,
          recordedWavBytes: wavBytes,
        );
        return;
      }

      debugPrint(
        '[Speech][Controller] no Japanese transcript recognized ($reason) on simple engine',
      );
      state = SpeechSessionState(
        status: SpeechSessionStatus.noSpeechDetected,
        finalizedTranscript: _sessionPrefix,
        errorMessage: reason == 'no_speech_timeout'
            ? 'Không nghe thấy giọng nói tiếng Nhật trong thời gian chờ. Vui lòng nhấn thử lại.'
            : 'Không nhận diện được nội dung tiếng Nhật nào. Vui lòng nói rõ hơn và thử lại.',
        diagnostics: diagnostics,
      );
    } catch (error) {
      final safeErr = sanitizeAwsSensitiveText(error.toString());
      debugPrint('[Speech][Fallback] finalize error=$safeErr');
      if (!ref.mounted || generation != _sessionGeneration) return;
      final errStatus = _statusFor(error);
      state = SpeechSessionState(
        status: errStatus,
        finalizedTranscript: _sessionPrefix,
        errorMessage: _friendlyErrorMessage(error, errStatus),
        diagnostics: state.diagnostics,
      );
    } finally {
      _finalizing = false;
    }
  }

  void _armWatchdogs(int generation) {
    _noSpeechTimer?.cancel();
    _maxDurationTimer?.cancel();

    final noSpeechDelay = ref.read(speechNoSpeechTimeoutProvider);
    final maxDurationDelay = ref.read(speechMaxSessionDurationProvider);

    _noSpeechTimer = Timer(noSpeechDelay, () {
      if (!ref.mounted ||
          generation != _sessionGeneration ||
          state.status != SpeechSessionStatus.listening ||
          state.transcript.trim().isNotEmpty) {
        return;
      }
      debugPrint(
        '[Speech][Controller] no-speech timeout (${noSpeechDelay.inSeconds}s)',
      );
      final nextGen = ++_sessionGeneration;
      unawaited(
        _finalizeSession(
          generation: nextGen,
          reason: 'no_speech_timeout',
          stopEngineFirst: true,
        ),
      );
    });

    _maxDurationTimer = Timer(maxDurationDelay, () {
      if (!ref.mounted ||
          generation != _sessionGeneration ||
          state.status != SpeechSessionStatus.listening) {
        return;
      }
      debugPrint(
        '[Speech][Controller] max duration timeout (${maxDurationDelay.inSeconds}s)',
      );
      final nextGen = ++_sessionGeneration;
      unawaited(
        _finalizeSession(
          generation: nextGen,
          reason: 'max_duration_timeout',
          stopEngineFirst: true,
        ),
      );
    });
  }

  void _cancelTimers() {
    _noSpeechTimer?.cancel();
    _noSpeechTimer = null;
    _maxDurationTimer?.cancel();
    _maxDurationTimer = null;
  }

  SpeechSessionStatus _statusFor(Object error) {
    if (error is NetworkError) return SpeechSessionStatus.networkError;
    if (error is SpeechEngineStartException && error.isNetworkError) {
      return SpeechSessionStatus.networkError;
    }
    final text = error.toString().toLowerCase();
    if (text.contains('socketexception') ||
        text.contains('handshakeexception') ||
        text.contains('failed host lookup') ||
        text.contains('connection refused') ||
        text.contains('network is unreachable') ||
        text.contains('timed out')) {
      return SpeechSessionStatus.networkError;
    }
    return SpeechSessionStatus.providerError;
  }

  String _friendlyErrorMessage(Object error, SpeechSessionStatus status) {
    if (status == SpeechSessionStatus.networkError) {
      return 'Không thể kết nối dịch vụ nhận diện giọng nói AWS. Vui lòng kiểm tra kết nối mạng và thử lại.';
    }
    if (error is ApiError && error.message.trim().isNotEmpty) {
      return sanitizeAwsSensitiveText(error.message.trim());
    }
    final raw = sanitizeAwsSensitiveText(error.toString()).trim();
    final lower = raw.toLowerCase();
    if (lower.contains('401') ||
        lower.contains('403') ||
        lower.contains('unauthorized') ||
        lower.contains('expired')) {
      return 'Phiên xác thực AWS Transcribe không hợp lệ hoặc đã hết hạn. Vui lòng thử lại.';
    }
    if (lower.contains('microphone') ||
        lower.contains('micro') ||
        lower.contains('permission') ||
        lower.contains('audiorecord')) {
      return 'Không thể mở micro trên thiết bị/Emulator. Kiểm tra quyền Micro và Host Microphone Access.';
    }
    return raw.isNotEmpty
        ? 'Dịch vụ nhận diện giọng nói AWS gặp sự cố: $raw'
        : 'Dịch vụ nhận diện giọng nói AWS gặp sự cố. Vui lòng thử lại.';
  }

  String _humanizeProviderError(String safeRaw) {
    final lower = safeRaw.toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('websocket') ||
        lower.contains('failed host lookup') ||
        lower.contains('network')) {
      return 'Kết nối tới dịch vụ nhận diện giọng nói AWS bị gián đoạn ($safeRaw).';
    }
    if (lower.contains('401') ||
        lower.contains('403') ||
        lower.contains('signature') ||
        lower.contains('expired')) {
      return 'Phiên AWS Transcribe không hợp lệ hoặc đã hết hạn ($safeRaw).';
    }
    return 'Lỗi nhận diện giọng nói AWS: $safeRaw';
  }
}

String _joinTranscript(String first, String second) {
  return <String>[
    first.trim(),
    second.trim(),
  ].where((part) => part.isNotEmpty).join(' ');
}
