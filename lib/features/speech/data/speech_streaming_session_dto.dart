import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';

class SpeechStreamingSessionDto {
  const SpeechStreamingSessionDto({
    required this.provider,
    required this.webSocketUrl,
    required this.language,
    required this.sampleRate,
    required this.mediaEncoding,
    required this.expiresInSeconds,
  });

  static final RegExp _awsTranscribeHostRegex = RegExp(
    r'^transcribestreaming\.[a-z0-9-]+\.amazonaws\.com$',
  );

  factory SpeechStreamingSessionDto.fromEnvelope(Object? body) {
    if (body is! Map<Object?, Object?>) {
      throw const FormatException('Expected a Speech streaming session map.');
    }
    if (body.containsKey('isSuccess') && body['isSuccess'] != true) {
      throw const FormatException(
        'Expected a successful Speech streaming session envelope.',
      );
    }

    final Object unwrapped = body['result'] ?? body['data'] ?? body;
    if (unwrapped is! Map<Object?, Object?>) {
      throw const FormatException('Expected a Speech streaming session object.');
    }

    final provider = _requiredString(unwrapped, 'provider');
    final webSocketUrl = _requiredString(unwrapped, 'webSocketUrl');
    final language = _requiredString(unwrapped, 'language');
    final sampleRate = _requiredPositiveInt(unwrapped, 'sampleRate');
    final mediaEncoding = _requiredString(unwrapped, 'mediaEncoding');
    final expiresInSeconds = _requiredPositiveInt(unwrapped, 'expiresInSeconds');

    if (provider != 'AmazonTranscribe') {
      throw FormatException('Unsupported speech provider: $provider.');
    }
    if (language != 'ja-JP') {
      throw FormatException('Unsupported speech language: $language.');
    }
    if (mediaEncoding.toLowerCase() != 'pcm') {
      throw FormatException('Unsupported media encoding: $mediaEncoding.');
    }
    if (sampleRate != 16000) {
      throw FormatException('Unsupported speech sample rate: $sampleRate.');
    }

    final uri = Uri.tryParse(webSocketUrl);
    if (uri == null ||
        uri.scheme.toLowerCase() != 'wss' ||
        !_awsTranscribeHostRegex.hasMatch(uri.host.toLowerCase())) {
      throw const FormatException('Invalid Amazon Transcribe WebSocket host.');
    }

    return SpeechStreamingSessionDto(
      provider: provider,
      webSocketUrl: webSocketUrl,
      language: language,
      sampleRate: sampleRate,
      mediaEncoding: mediaEncoding.toLowerCase(),
      expiresInSeconds: expiresInSeconds,
    );
  }

  final String provider;
  final String webSocketUrl;
  final String language;
  final int sampleRate;
  final String mediaEncoding;
  final int expiresInSeconds;

  SpeechStreamingSession toDomain() => SpeechStreamingSession(
    provider: provider,
    webSocketUrl: webSocketUrl,
    language: language,
    sampleRate: sampleRate,
    mediaEncoding: mediaEncoding,
    expiresInSeconds: expiresInSeconds,
  );
}

String _requiredString(Map<Object?, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Expected a non-empty string field: $key.');
  }
  return value.trim();
}

int _requiredPositiveInt(Map<Object?, Object?> json, String key) {
  final value = json[key];
  final parsed = switch (value) {
    int value => value,
    num value when value.isFinite && value == value.truncateToDouble() =>
      value.toInt(),
    _ => null,
  };
  if (parsed == null || parsed <= 0) {
    throw FormatException('Expected a positive integer field: $key.');
  }
  return parsed;
}
