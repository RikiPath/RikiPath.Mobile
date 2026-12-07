import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:rikipath_mobile/features/speech/data/aws_transcribe_event_stream.dart';
import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';

/// Thrown when the AWS speech streaming engine fails to initialize or connect.
class SpeechEngineStartException implements Exception {
  const SpeechEngineStartException(
    this.message, {
    this.isNetworkError = false,
  });

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

class RecordSpeechPermissionGateway
    implements DetailedSpeechPermissionGateway {
  @override
  Future<SpeechPermissionOutcome> checkAndRequestMicrophonePermission() async {
    var status = await Permission.microphone.status;
    debugPrint('[Speech][Permission] initial status=$status');
    if (status.isGranted || status.isLimited) {
      return SpeechPermissionOutcome.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      debugPrint('[Speech][Permission] blocked before request: $status');
      return SpeechPermissionOutcome.permanentlyDenied;
    }

    status = await Permission.microphone.request();
    debugPrint('[Speech][Permission] post-request status=$status');
    if (status.isGranted || status.isLimited) {
      return SpeechPermissionOutcome.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return SpeechPermissionOutcome.permanentlyDenied;
    }
    return SpeechPermissionOutcome.denied;
  }

  @override
  Future<bool> requestMicrophonePermission() async {
    final outcome = await checkAndRequestMicrophonePermission();
    return outcome == SpeechPermissionOutcome.granted;
  }
}

/// Abstraction over PCM audio input so `AwsTranscribeSpeechRecognitionEngine`
/// can use `record` in production and deterministic PCM streams in tests.
abstract interface class SpeechPcmInput {
  Future<List<String>> listDeviceLabels();

  Future<void> onConfigChanged(
    void Function(int sampleRateHz, int numChannels) listener,
  );

  Future<Stream<Uint8List>> startStream({
    required int sampleRateHz,
    required int numChannels,
  });

  Future<void> stopAndDispose();
}

class _RecordSpeechPcmInput implements SpeechPcmInput {
  final AudioRecorder _recorder = AudioRecorder();

  @override
  Future<List<String>> listDeviceLabels() async {
    final devices = await _recorder.listInputDevices();
    return devices.map((d) => '${d.id}:${d.label}').toList();
  }

  @override
  Future<void> onConfigChanged(
    void Function(int sampleRateHz, int numChannels) listener,
  ) async {
    await _recorder.setOnConfigChanged((adjusted) {
      listener(adjusted.sampleRate, adjusted.numChannels);
    });
  }

  @override
  Future<Stream<Uint8List>> startStream({
    required int sampleRateHz,
    required int numChannels,
  }) {
    final config = RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRateHz,
      numChannels: numChannels,
      androidConfig: const AndroidRecordConfig(
        audioSource: AndroidAudioSource.voiceRecognition,
        manageBluetooth: false,
      ),
    );
    return _recorder.startStream(config);
  }

  @override
  Future<void> stopAndDispose() async {
    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }
    } catch (error) {
      debugPrint('[Speech][Mic] recorder.stop error: $error');
    }
    try {
      await _recorder.dispose();
    } catch (error) {
      debugPrint('[Speech][Mic] recorder.dispose error: $error');
    }
  }
}

class AwsTranscribeSpeechRecognitionEngine
    implements RecordedAudioSpeechEngine {
  AwsTranscribeSpeechRecognitionEngine({
    Future<WebSocket> Function(Uri uri)? webSocketConnector,
    SpeechPcmInput Function()? pcmInputFactory,
    @visibleForTesting this.validateAwsEndpoint = true,
  }) : _webSocketConnector =
           webSocketConnector ?? ((uri) => WebSocket.connect(uri.toString())),
       _pcmInputFactory = pcmInputFactory ?? _RecordSpeechPcmInput.new;

  static const int _targetSampleRateHz = 16000;
  static const int _targetChannels = 1;
  // Match RikiPath.Backend SpeakingAudioNoiseReducer 30s 16kHz mono PCM16 limit.
  static const int _maxBufferedPcmBytes = _targetSampleRateHz * 2 * 30;
  static const int _targetStreamChunkBytes = 3200; // ~100ms at 16 kHz PCM16
  static const int _maxStreamChunkBytes = 8192; // Safe under AWS 32 KB limit
  static const double _voiceSignalPeakThresholdDb = -58.0;
  static const Duration _connectTimeout = Duration(seconds: 10);
  static const Duration _drainTimeout = Duration(seconds: 4);
  static final RegExp _awsHostRegex = RegExp(
    r'^transcribestreaming\.[a-z0-9-]+\.amazonaws\.com$',
  );

  final Future<WebSocket> Function(Uri uri) _webSocketConnector;
  final SpeechPcmInput Function() _pcmInputFactory;
  final bool validateAwsEndpoint;

  final StreamController<SpeechRecognitionUpdate> _updates =
      StreamController<SpeechRecognitionUpdate>.broadcast();
  final AwsTranscribeTranscriptAccumulator _accumulator =
      AwsTranscribeTranscriptAccumulator();
  final BytesBuilder _recordedPcm = BytesBuilder(copy: false);
  final BytesBuilder _pendingStreamPcm = BytesBuilder(copy: false);

  WebSocket? _socket;
  StreamSubscription<dynamic>? _socketSubscription;
  Completer<void>? _drainCompleter;
  SpeechPcmInput? _pcmInput;
  StreamSubscription<Uint8List>? _micSubscription;

  String? _lastProviderError;
  bool _socketIsOpen = false;
  bool _isCapturing = false;
  bool _stopping = false;
  bool _disposed = false;

  int _sourceSampleRateHz = _targetSampleRateHz;
  int _sourceChannels = _targetChannels;
  int _framesReceived = 0;
  int _totalBytes = 0;
  int _audioEventsSent = 0;
  double _sessionPeakDb = -120.0;
  double _latestRmsDb = -120.0;
  bool _hasVoiceSignal = false;

  @override
  Stream<SpeechRecognitionUpdate> get updates => _updates.stream;

  @override
  SpeechCaptureDiagnostics get latestDiagnostics => SpeechCaptureDiagnostics(
    framesReceived: _framesReceived,
    totalBytes: _totalBytes,
    sampleRateHz: _sourceSampleRateHz,
    peakDb: _sessionPeakDb,
    rmsDb: _latestRmsDb,
    hasVoiceSignal: _hasVoiceSignal,
    recognizedSegments: _accumulator.snapshot.finalizedSegmentsCount,
  );

  @override
  Future<void> start(SpeechStreamingSession session) async {
    if (_disposed) return;
    await _disposeSession();
    _resetCaptureTelemetry();

    final uri = _validateSession(session);
    debugPrint(
      '[Speech][AWS] connecting host=${session.safeHost} '
      'lang=${session.language} rate=${session.sampleRate} '
      'encoding=${session.mediaEncoding} ttl=${session.expiresInSeconds}s',
    );

    final WebSocket socket;
    try {
      socket = await _webSocketConnector(uri).timeout(_connectTimeout);
    } on TimeoutException catch (error) {
      final safeMsg = sanitizeAwsSensitiveText(
        error.message ?? 'Kết nối Amazon Transcribe quá thời gian chờ.',
      );
      debugPrint('[Speech][AWS] connect timeout: $safeMsg');
      throw SpeechEngineStartException(
        'Kết nối AWS Transcribe quá thời gian chờ: $safeMsg',
        isNetworkError: true,
      );
    } on SocketException catch (error) {
      final safeMsg = sanitizeAwsSensitiveText(error.message);
      debugPrint('[Speech][AWS] connect socket error: $safeMsg');
      throw SpeechEngineStartException(
        'Không thể kết nối mạng tới AWS Transcribe ($safeMsg).',
        isNetworkError: true,
      );
    } catch (error) {
      final safeMsg = sanitizeAwsSensitiveText(error.toString());
      debugPrint('[Speech][AWS] connect failed: $safeMsg');
      throw SpeechEngineStartException(
        'Không thể mở phiên nhận diện AWS: $safeMsg',
        isNetworkError: error is HandshakeException,
      );
    }

    if (_disposed) {
      await _closeSocketSafely(socket);
      return;
    }

    _socket = socket;
    _socketIsOpen = true;
    _drainCompleter = Completer<void>();

    _socketSubscription = socket.listen(
      _handleSocketMessage,
      onError: (Object error, StackTrace stackTrace) {
        final safeErr = sanitizeAwsSensitiveText(error.toString());
        debugPrint('[Speech][AWS] socket error: $safeErr');
        _socketIsOpen = false;
        _completeDrain();
        if (_disposed || _stopping) return;
        _lastProviderError = safeErr;
        unawaited(_stopMicrophoneCapture());
        _emitUpdate(
          isListening: false,
          hasProviderError: true,
          errorMessage: safeErr,
        );
      },
      onDone: () {
        final closeReason = sanitizeAwsSensitiveText(socket.closeReason ?? '');
        debugPrint(
          '[Speech][AWS] socket closed code=${socket.closeCode} '
          'reason="$closeReason" stopping=$_stopping '
          'audioEventsSent=$_audioEventsSent',
        );
        _socketIsOpen = false;
        _completeDrain();
        if (_disposed || _stopping || _lastProviderError != null) return;
        unawaited(_stopMicrophoneCapture());
        _emitUpdate(isListening: false);
      },
    );

    try {
      await _startMicrophoneCapture();
    } catch (error) {
      final safeMsg = sanitizeAwsSensitiveText(error.toString());
      debugPrint('[Speech][Mic] capture start failed: $safeMsg');
      await _closeSocketSafely(socket);
      _socket = null;
      _socketIsOpen = false;
      await _socketSubscription?.cancel();
      _socketSubscription = null;
      throw SpeechEngineStartException(
        'Không thể khởi động micro: $safeMsg',
      );
    }

    if (_disposed) {
      await _disposeSession();
      return;
    }

    debugPrint('[Speech][AWS] streaming active');
    _emitUpdate(isListening: true);
  }

  Uri _validateSession(SpeechStreamingSession session) {
    if (session.provider != 'AmazonTranscribe') {
      throw SpeechEngineStartException(
        'Dịch vụ nhận diện không được hỗ trợ: ${session.provider}.',
      );
    }
    if (session.language != 'ja-JP') {
      throw SpeechEngineStartException(
        'Ngôn ngữ nhận diện không hợp lệ: ${session.language}.',
      );
    }
    if (session.mediaEncoding.toLowerCase() != 'pcm' ||
        session.sampleRate != _targetSampleRateHz) {
      throw SpeechEngineStartException(
        'Cấu hình audio AWS không tương thích (${session.mediaEncoding}/${session.sampleRate}Hz).',
      );
    }
    final uri = Uri.tryParse(session.webSocketUrl);
    if (uri == null) {
      throw const SpeechEngineStartException(
        'URL kết nối AWS Transcribe không hợp lệ.',
      );
    }
    if (validateAwsEndpoint &&
        (uri.scheme.toLowerCase() != 'wss' ||
            !_awsHostRegex.hasMatch(uri.host.toLowerCase()))) {
      throw const SpeechEngineStartException(
        'Host WebSocket không thuộc Amazon Transcribe.',
      );
    }
    return uri;
  }

  void _handleSocketMessage(dynamic rawFrame) {
    if (_disposed) return;
    final Uint8List bytes;
    if (rawFrame is Uint8List) {
      bytes = rawFrame;
    } else if (rawFrame is List<int>) {
      bytes = Uint8List.fromList(rawFrame);
    } else {
      return;
    }

    final List<AwsEventStreamMessage> messages;
    try {
      messages = decodeAwsEventStream(bytes);
    } on FormatException catch (error) {
      final safeErr = sanitizeAwsSensitiveText(error.message);
      debugPrint('[Speech][AWS] event decode error: $safeErr');
      _lastProviderError = safeErr;
      _socketIsOpen = false;
      _completeDrain();
      unawaited(_stopMicrophoneCapture());
      unawaited(_closeSocketSafely(_socket));
      _emitUpdate(
        isListening: false,
        hasProviderError: true,
        errorMessage: safeErr,
      );
      return;
    }

    for (final message in messages) {
      final msgType = message.headers[':message-type'];
      if (msgType == 'exception') {
        final exType = message.headers[':exception-type'] ?? 'AwsException';
        final rawMsg =
            (message.payload['Message'] ?? message.payload['message'] ?? exType)
                .toString();
        final safeMsg = sanitizeAwsSensitiveText(rawMsg);
        debugPrint('[Speech][AWS] exception type=$exType msg="$safeMsg"');
        _lastProviderError = safeMsg;
        _socketIsOpen = false;
        _completeDrain();
        unawaited(_stopMicrophoneCapture());
        unawaited(_closeSocketSafely(_socket));
        _emitUpdate(
          isListening: false,
          hasProviderError: true,
          errorMessage: safeMsg,
        );
        return;
      }

      final eventType = message.headers[':event-type'];
      if (eventType != 'TranscriptEvent') continue;

      final snap = _accumulator.apply(message.payload);
      debugPrint(
        '[Speech][AWS] transcript finalized="${snap.finalizedTranscript}" '
        'interim="${snap.interimTranscript}" segments=${snap.finalizedSegmentsCount}',
      );
      _emitUpdate(isListening: !_stopping);
    }
  }

  Future<void> _startMicrophoneCapture() async {
    final pcmInput = _pcmInputFactory();
    _pcmInput = pcmInput;

    try {
      final labels = await pcmInput.listDeviceLabels();
      debugPrint('[Speech][Mic] inputDevices=$labels');
    } catch (error) {
      debugPrint('[Speech][Mic] listInputDevices skipped: $error');
    }

    await pcmInput.onConfigChanged((sampleRateHz, numChannels) {
      _sourceSampleRateHz =
          sampleRateHz > 0 ? sampleRateHz : _targetSampleRateHz;
      _sourceChannels = numChannels > 0 ? numChannels : _targetChannels;
      debugPrint(
        '[Speech][Mic] negotiated config sampleRate=$_sourceSampleRateHz '
        'channels=$_sourceChannels',
      );
    });

    final micStream = await pcmInput.startStream(
      sampleRateHz: _targetSampleRateHz,
      numChannels: _targetChannels,
    );
    _isCapturing = true;

    debugPrint(
      '[Speech][Mic] stream started requestedRate=$_targetSampleRateHz '
      'requestedChannels=$_targetChannels audioSource=voiceRecognition',
    );

    _micSubscription = micStream.listen(
      (rawChunk) {
        if (!_isCapturing || _disposed || rawChunk.isEmpty) return;
        final normalized = _normalizeTo16kMonoPcm16(
          rawChunk,
          srcSampleRateHz: _sourceSampleRateHz,
          srcChannels: _sourceChannels,
        );
        if (normalized.isEmpty) return;

        _recordFrameDiagnostics(normalized);
        if (_recordedPcm.length + normalized.length <= _maxBufferedPcmBytes) {
          _recordedPcm.add(normalized);
        }

        _pendingStreamPcm.add(normalized);
        if (_pendingStreamPcm.length >= _targetStreamChunkBytes) {
          _flushPendingAudioToSocket();
        }

        if ((_framesReceived == 1 || _framesReceived % 10 == 0) &&
            !_stopping &&
            _socketIsOpen &&
            _lastProviderError == null) {
          _emitUpdate(isListening: true);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        final safeErr = sanitizeAwsSensitiveText(error.toString());
        debugPrint('[Speech][Mic] stream error: $safeErr');
        if (_disposed || _stopping) return;
        _lastProviderError = safeErr;
        _emitUpdate(
          isListening: false,
          hasProviderError: true,
          errorMessage: 'Lỗi luồng thu âm micro: $safeErr',
        );
      },
      onDone: () {
        debugPrint(
          '[Speech][Mic] stream done frames=$_framesReceived '
          'totalBytes=$_totalBytes peakDb=${_sessionPeakDb.toStringAsFixed(1)}',
        );
      },
    );
  }

  void _flushPendingAudioToSocket() {
    final socket = _socket;
    if (!_socketIsOpen ||
        socket == null ||
        socket.readyState != WebSocket.open ||
        _pendingStreamPcm.isEmpty) {
      return;
    }

    final buffered = _pendingStreamPcm.takeBytes();
    var offset = 0;
    while (offset < buffered.length) {
      final chunkEnd = math.min(offset + _maxStreamChunkBytes, buffered.length);
      final slice = Uint8List.sublistView(buffered, offset, chunkEnd);
      try {
        socket.add(encodeAwsAudioEvent(slice));
        _audioEventsSent += 1;
      } catch (error) {
        debugPrint(
          '[Speech][AWS] send AudioEvent failed: ${sanitizeAwsSensitiveText(error.toString())}',
        );
        _socketIsOpen = false;
        break;
      }
      offset = chunkEnd;
    }
  }

  void _emitUpdate({
    required bool isListening,
    bool hasProviderError = false,
    String? errorMessage,
  }) {
    if (_disposed || _updates.isClosed) return;
    final snap = _accumulator.snapshot;
    _updates.add(
      SpeechRecognitionUpdate(
        finalizedTranscript: snap.finalizedTranscript,
        interimTranscript: snap.interimTranscript,
        isListening: isListening,
        hasProviderError: hasProviderError,
        errorMessage: errorMessage,
        diagnostics: latestDiagnostics,
      ),
    );
  }

  void _recordFrameDiagnostics(Uint8List pcm16) {
    final sampleCount = pcm16.length ~/ 2;
    if (sampleCount <= 0) return;

    final view = ByteData.sublistView(pcm16, 0, sampleCount * 2);
    var maxAbs = 0;
    var sumSquares = 0.0;
    for (var i = 0; i < sampleCount * 2; i += 2) {
      final sample = view.getInt16(i, Endian.little);
      final abs = sample < 0 ? -sample : sample;
      if (abs > maxAbs) maxAbs = abs;
      final normalized = sample / 32768.0;
      sumSquares += normalized * normalized;
    }

    final peakNorm = maxAbs / 32768.0;
    final rmsNorm = math.sqrt(sumSquares / sampleCount);
    final framePeakDb = peakNorm > 1e-6
        ? 20.0 * math.log(peakNorm) / math.ln10
        : -120.0;
    final frameRmsDb = rmsNorm > 1e-6
        ? 20.0 * math.log(rmsNorm) / math.ln10
        : -120.0;

    _framesReceived += 1;
    _totalBytes += pcm16.length;
    _latestRmsDb = frameRmsDb;
    if (framePeakDb > _sessionPeakDb) {
      _sessionPeakDb = framePeakDb;
    }
    if (framePeakDb >= _voiceSignalPeakThresholdDb) {
      _hasVoiceSignal = true;
    }

    if (_framesReceived == 1 || _framesReceived % 15 == 0) {
      debugPrint(
        '[Speech][Mic] frames=$_framesReceived bytes=$_totalBytes '
        'srcRate=$_sourceSampleRateHz peakDb=${_sessionPeakDb.toStringAsFixed(1)} '
        'rmsDb=${_latestRmsDb.toStringAsFixed(1)} hasVoice=$_hasVoiceSignal '
        'awsEvents=$_audioEventsSent',
      );
    }
  }

  Uint8List _normalizeTo16kMonoPcm16(
    Uint8List raw, {
    required int srcSampleRateHz,
    required int srcChannels,
  }) {
    final usableLength = raw.length & ~1;
    if (usableLength <= 0) return Uint8List(0);

    if (srcSampleRateHz == _targetSampleRateHz &&
        srcChannels == _targetChannels) {
      return usableLength == raw.length
          ? raw
          : Uint8List.sublistView(raw, 0, usableLength);
    }

    final channels = srcChannels <= 0 ? 1 : srcChannels;
    final totalSamples = usableLength ~/ 2;
    final totalFrames = totalSamples ~/ channels;
    if (totalFrames <= 0) return Uint8List(0);

    final input = ByteData.sublistView(raw, 0, totalFrames * channels * 2);
    final mono = Float64List(totalFrames);
    for (var frame = 0; frame < totalFrames; frame++) {
      var sum = 0;
      for (var ch = 0; ch < channels; ch++) {
        sum += input.getInt16((frame * channels + ch) * 2, Endian.little);
      }
      mono[frame] = sum / channels;
    }

    if (srcSampleRateHz == _targetSampleRateHz || srcSampleRateHz <= 0) {
      final out = Uint8List(totalFrames * 2);
      final outView = ByteData.sublistView(out);
      for (var i = 0; i < totalFrames; i++) {
        outView.setInt16(
          i * 2,
          mono[i].round().clamp(-32768, 32767),
          Endian.little,
        );
      }
      return out;
    }

    final outputFrames =
        (totalFrames * _targetSampleRateHz / srcSampleRateHz).floor();
    if (outputFrames <= 0) return Uint8List(0);

    final step = srcSampleRateHz / _targetSampleRateHz;
    final out = Uint8List(outputFrames * 2);
    final outView = ByteData.sublistView(out);
    for (var i = 0; i < outputFrames; i++) {
      final pos = i * step;
      final index = pos.floor();
      final frac = pos - index;
      final s0 = mono[index];
      final s1 = index + 1 < totalFrames ? mono[index + 1] : s0;
      final sample = (s0 + (s1 - s0) * frac).round().clamp(-32768, 32767);
      outView.setInt16(i * 2, sample, Endian.little);
    }
    return out;
  }

  @override
  Future<void> stop() async {
    if (_disposed) return;
    _stopping = true;
    debugPrint(
      '[Speech][Mic] stop requested frames=$_framesReceived '
      'bytes=${_recordedPcm.length} peakDb=${_sessionPeakDb.toStringAsFixed(1)} '
      'hasVoice=$_hasVoiceSignal segments=${_accumulator.snapshot.finalizedSegmentsCount}',
    );
    await _stopMicrophoneCapture();

    final socket = _socket;
    if (socket != null &&
        _socketIsOpen &&
        socket.readyState == WebSocket.open) {
      _flushPendingAudioToSocket();
      try {
        socket.add(encodeAwsAudioEvent());
        debugPrint('[Speech][AWS] sent end-of-stream AudioEvent, draining');
      } catch (error) {
        debugPrint(
          '[Speech][AWS] end-of-stream send failed: ${sanitizeAwsSensitiveText(error.toString())}',
        );
      }

      final drain = _drainCompleter;
      if (drain != null && !drain.isCompleted) {
        try {
          await drain.future.timeout(_drainTimeout);
        } on TimeoutException {
          debugPrint('[Speech][AWS] drain timed out after ${_drainTimeout.inSeconds}s');
        }
      }
    }

    await _teardownSocket();
  }

  @override
  Future<Uint8List?> takeRecordedWavBytes() async {
    final pcmBytes = _recordedPcm.toBytes();
    if (pcmBytes.isEmpty) {
      debugPrint('[Speech][Mic] takeRecordedWavBytes: empty PCM buffer');
      return null;
    }
    final wav = _wrapPcm16AsWav(
      pcmBytes,
      sampleRateHz: _targetSampleRateHz,
      channels: _targetChannels,
    );
    debugPrint(
      '[Speech][Mic] built WAV bytes=${wav.length} '
      'durationMs=${(pcmBytes.length / (_targetSampleRateHz * 2) * 1000).round()}',
    );
    return wav;
  }

  Uint8List _wrapPcm16AsWav(
    Uint8List pcmBytes, {
    required int sampleRateHz,
    required int channels,
  }) {
    const bitsPerSample = 16;
    final byteRate = sampleRateHz * channels * (bitsPerSample ~/ 8);
    final blockAlign = channels * (bitsPerSample ~/ 8);
    final dataLength = pcmBytes.length;
    final fileSizeMinus8 = 36 + dataLength;

    final wav = Uint8List(44 + dataLength);
    final header = ByteData.sublistView(wav, 0, 44);
    wav.setRange(0, 4, 'RIFF'.codeUnits);
    header.setUint32(4, fileSizeMinus8, Endian.little);
    wav.setRange(8, 12, 'WAVE'.codeUnits);
    wav.setRange(12, 16, 'fmt '.codeUnits);
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, channels, Endian.little);
    header.setUint32(24, sampleRateHz, Endian.little);
    header.setUint32(28, byteRate, Endian.little);
    header.setUint16(32, blockAlign, Endian.little);
    header.setUint16(34, bitsPerSample, Endian.little);
    wav.setRange(36, 40, 'data'.codeUnits);
    header.setUint32(40, dataLength, Endian.little);
    wav.setRange(44, 44 + dataLength, pcmBytes);
    return wav;
  }

  Future<void> _stopMicrophoneCapture() async {
    _isCapturing = false;
    await _micSubscription?.cancel();
    _micSubscription = null;

    final pcmInput = _pcmInput;
    _pcmInput = null;
    if (pcmInput != null) {
      await pcmInput.stopAndDispose();
    }
  }

  Future<void> _teardownSocket() async {
    _socketIsOpen = false;
    _completeDrain();
    final sub = _socketSubscription;
    _socketSubscription = null;
    await sub?.cancel();
    final socket = _socket;
    _socket = null;
    await _closeSocketSafely(socket);
  }

  Future<void> _closeSocketSafely(WebSocket? socket) async {
    if (socket == null) return;
    try {
      if (socket.readyState < WebSocket.closing) {
        await socket.close();
      }
    } catch (_) {
      // Ignore already-closed WebSocket teardown errors.
    }
  }

  void _completeDrain() {
    final drain = _drainCompleter;
    if (drain != null && !drain.isCompleted) {
      drain.complete();
    }
  }

  void _resetCaptureTelemetry() {
    _recordedPcm.clear();
    _pendingStreamPcm.clear();
    _accumulator.reset();
    _lastProviderError = null;
    _socketIsOpen = false;
    _stopping = false;
    _sourceSampleRateHz = _targetSampleRateHz;
    _sourceChannels = _targetChannels;
    _framesReceived = 0;
    _totalBytes = 0;
    _audioEventsSent = 0;
    _sessionPeakDb = -120.0;
    _latestRmsDb = -120.0;
    _hasVoiceSignal = false;
  }

  Future<void> _disposeSession() async {
    await _stopMicrophoneCapture();
    await _teardownSocket();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _disposeSession();
    _recordedPcm.clear();
    _pendingStreamPcm.clear();
    await _updates.close();
  }
}
