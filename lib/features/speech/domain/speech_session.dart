import 'package:flutter/foundation.dart';

enum SpeechSessionStatus {
  idle,
  requestingPermission,
  ready,
  listening,
  processing,
  completed,
  noSpeechDetected,
  permissionDenied,
  networkError,
  providerError,
}

/// Result of checking or requesting runtime microphone permission.
enum SpeechPermissionOutcome {
  granted,
  denied,
  permanentlyDenied,
}

@immutable
class SpeechCaptureDiagnostics {
  const SpeechCaptureDiagnostics({
    this.framesReceived = 0,
    this.totalBytes = 0,
    this.sampleRateHz = 16000,
    this.peakDb = -120.0,
    this.rmsDb = -120.0,
    this.hasVoiceSignal = false,
    this.recognizedSegments = 0,
  });

  final int framesReceived;
  final int totalBytes;
  final int sampleRateHz;
  final double peakDb;
  final double rmsDb;
  final bool hasVoiceSignal;
  final int recognizedSegments;

  /// Approximate recorded duration assuming 16 kHz 16-bit mono PCM (32,000 B/s).
  Duration get recordedDuration => totalBytes > 0
      ? Duration(milliseconds: (totalBytes * 1000) ~/ 32000)
      : Duration.zero;
}

final RegExp _japaneseScriptRegex = RegExp(r'[\u3040-\u30FF\u3400-\u9FFF]');

/// Returns true if [text] contains hiragana, katakana, or kanji characters.
bool containsJapaneseScript(String text) {
  return _japaneseScriptRegex.hasMatch(text);
}

@immutable
class SpeechStreamingSession {
  const SpeechStreamingSession({
    required this.provider,
    required this.webSocketUrl,
    required this.language,
    required this.sampleRate,
    required this.mediaEncoding,
    required this.expiresInSeconds,
  });

  final String provider;
  final String webSocketUrl;
  final String language;
  final int sampleRate;
  final String mediaEncoding;
  final int expiresInSeconds;

  /// Safe host label for logging; never exposes pre-signed query parameters.
  String get safeHost => Uri.tryParse(webSocketUrl)?.host ?? 'invalid';

  @override
  String toString() =>
      'SpeechStreamingSession(provider: $provider, host: $safeHost, '
      'language: $language, sampleRate: $sampleRate, '
      'mediaEncoding: $mediaEncoding, expiresInSeconds: $expiresInSeconds)';
}

@immutable
class SpeechRecognitionUpdate {
  const SpeechRecognitionUpdate({
    this.finalizedTranscript = '',
    this.interimTranscript = '',
    this.isListening = false,
    this.hasProviderError = false,
    this.errorMessage,
    this.diagnostics = const SpeechCaptureDiagnostics(),
  });

  final String finalizedTranscript;
  final String interimTranscript;
  final bool isListening;
  final bool hasProviderError;
  final String? errorMessage;
  final SpeechCaptureDiagnostics diagnostics;
}

@immutable
class SpeechSessionState {
  const SpeechSessionState({
    this.status = SpeechSessionStatus.idle,
    this.finalizedTranscript = '',
    this.interimTranscript = '',
    this.errorMessage,
    this.isPermissionPermanentlyDenied = false,
    this.diagnostics = const SpeechCaptureDiagnostics(),
    this.recordedWavBytes,
  });

  final SpeechSessionStatus status;
  final String finalizedTranscript;
  final String interimTranscript;
  final String? errorMessage;
  final bool isPermissionPermanentlyDenied;
  final SpeechCaptureDiagnostics diagnostics;
  final Uint8List? recordedWavBytes;

  bool get isBusy => switch (status) {
    SpeechSessionStatus.requestingPermission ||
    SpeechSessionStatus.ready ||
    SpeechSessionStatus.listening ||
    SpeechSessionStatus.processing => true,
    _ => false,
  };

  String get transcript => <String>[
    finalizedTranscript.trim(),
    interimTranscript.trim(),
  ].where((part) => part.isNotEmpty).join(' ');

  SpeechSessionState copyWith({
    SpeechSessionStatus? status,
    String? finalizedTranscript,
    String? interimTranscript,
    String? errorMessage,
    bool clearError = false,
    bool? isPermissionPermanentlyDenied,
    SpeechCaptureDiagnostics? diagnostics,
    Uint8List? recordedWavBytes,
    bool clearRecordedAudio = false,
  }) {
    return SpeechSessionState(
      status: status ?? this.status,
      finalizedTranscript: finalizedTranscript ?? this.finalizedTranscript,
      interimTranscript: interimTranscript ?? this.interimTranscript,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isPermissionPermanentlyDenied:
          isPermissionPermanentlyDenied ?? this.isPermissionPermanentlyDenied,
      diagnostics: diagnostics ?? this.diagnostics,
      recordedWavBytes: clearRecordedAudio
          ? null
          : (recordedWavBytes ?? this.recordedWavBytes),
    );
  }
}

abstract interface class SpeechStreamingSessionRepository {
  Future<SpeechStreamingSession> createStreamingSession();
}

abstract interface class SpeechPermissionGateway {
  Future<bool> requestMicrophonePermission();
}

/// Optional capability for distinguishing temporary vs permanent mic denial.
abstract interface class DetailedSpeechPermissionGateway
    implements SpeechPermissionGateway {
  Future<SpeechPermissionOutcome> checkAndRequestMicrophonePermission();
}

abstract interface class SpeechRecognitionEngine {
  Stream<SpeechRecognitionUpdate> get updates;

  Future<void> start(SpeechStreamingSession session);

  Future<void> stop();

  Future<void> dispose();
}

/// Optional capability for speech engines that retain captured PCM/WAV audio
/// for fallback REST transcription when streaming yields no transcript.
abstract interface class RecordedAudioSpeechEngine
    implements SpeechRecognitionEngine {
  Future<Uint8List?> takeRecordedWavBytes();

  SpeechCaptureDiagnostics get latestDiagnostics;
}
