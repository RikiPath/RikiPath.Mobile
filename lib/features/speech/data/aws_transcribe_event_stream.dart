import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

final Uint32List _crcTable = Uint32List.fromList(
  List<int>.generate(256, (index) {
    var value = index;
    for (var bit = 0; bit < 8; bit++) {
      value = (value & 1) != 0 ? (0xEDB88320 ^ (value >>> 1)) : (value >>> 1);
    }
    return value & 0xFFFFFFFF;
  }),
);

/// Standard IEEE 802.3 CRC-32 used by the AWS binary Event Stream protocol.
int awsCrc32(Uint8List bytes, [int start = 0, int? end]) {
  final limit = end ?? bytes.length;
  var crc = 0xFFFFFFFF;
  for (var i = start; i < limit; i++) {
    crc = _crcTable[(crc ^ bytes[i]) & 0xFF] ^ (crc >>> 8);
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

Uint8List _encodeStringHeader(String name, String value) {
  final nameBytes = utf8.encode(name);
  final valueBytes = utf8.encode(value);
  final out = Uint8List(nameBytes.length + valueBytes.length + 4);
  out[0] = nameBytes.length;
  out.setRange(1, 1 + nameBytes.length, nameBytes);
  out[1 + nameBytes.length] = 7; // UTF-8 string header value type
  ByteData.sublistView(out).setUint16(
    nameBytes.length + 2,
    valueBytes.length,
    Endian.big,
  );
  out.setRange(nameBytes.length + 4, out.length, valueBytes);
  return out;
}

final Uint8List _audioEventHeaders = () {
  final parts = <Uint8List>[
    _encodeStringHeader(':content-type', 'application/octet-stream'),
    _encodeStringHeader(':event-type', 'AudioEvent'),
    _encodeStringHeader(':message-type', 'event'),
  ];
  final total = parts.fold<int>(0, (sum, part) => sum + part.length);
  final combined = Uint8List(total);
  var offset = 0;
  for (final part in parts) {
    combined.setRange(offset, offset + part.length, part);
    offset += part.length;
  }
  return combined;
}();

/// Encodes a mono 16 kHz PCM16 chunk (or empty chunk for end-of-stream) as
/// an AWS Transcribe Streaming `AudioEvent` binary frame.
Uint8List encodeAwsAudioEvent([Uint8List? pcmBytes]) {
  final payload = pcmBytes ?? Uint8List(0);
  final headerLength = _audioEventHeaders.length;
  final totalLength = 16 + headerLength + payload.length;
  final frame = Uint8List(totalLength);
  final view = ByteData.sublistView(frame);

  view.setUint32(0, totalLength, Endian.big);
  view.setUint32(4, headerLength, Endian.big);
  view.setUint32(8, awsCrc32(frame, 0, 8), Endian.big);

  var offset = 12;
  frame.setRange(offset, offset + headerLength, _audioEventHeaders);
  offset += headerLength;
  if (payload.isNotEmpty) {
    frame.setRange(offset, offset + payload.length, payload);
  }
  view.setUint32(
    totalLength - 4,
    awsCrc32(frame, 0, totalLength - 4),
    Endian.big,
  );
  return frame;
}

@immutable
class AwsEventStreamMessage {
  AwsEventStreamMessage({
    required this.headers,
    required this.payload,
    Uint8List? rawPayload,
  }) : rawPayload = rawPayload ?? Uint8List(0);

  final Map<String, String> headers;
  final Map<String, Object?> payload;
  final Uint8List rawPayload;
}

/// Decodes one or more back-to-back AWS Event Stream binary frames.
List<AwsEventStreamMessage> decodeAwsEventStream(Uint8List bytes) {
  const maxFrameBytes = 1024 * 1024;
  final messages = <AwsEventStreamMessage>[];
  var offset = 0;

  while (offset < bytes.length) {
    final remaining = bytes.length - offset;
    if (remaining < 16) {
      throw const FormatException('Khung dữ liệu AWS Event Stream bị thiếu.');
    }

    final view = ByteData.sublistView(bytes, offset, bytes.length);
    final totalLength = view.getUint32(0, Endian.big);
    final headerLength = view.getUint32(4, Endian.big);
    if (totalLength < 16 ||
        totalLength > maxFrameBytes ||
        offset + totalLength > bytes.length ||
        headerLength > totalLength - 16) {
      throw const FormatException('Khung dữ liệu AWS Event Stream không hợp lệ.');
    }

    final expectedPreludeCrc = view.getUint32(8, Endian.big);
    if (expectedPreludeCrc != awsCrc32(bytes, offset, offset + 8)) {
      throw const FormatException('Lỗi checksum prelude AWS Event Stream.');
    }
    final expectedMessageCrc = view.getUint32(totalLength - 4, Endian.big);
    if (expectedMessageCrc !=
        awsCrc32(bytes, offset, offset + totalLength - 4)) {
      throw const FormatException('Lỗi checksum thông điệp AWS Event Stream.');
    }

    final headers = <String, String>{};
    var cursor = 12;
    final headerEnd = 12 + headerLength;
    while (cursor < headerEnd) {
      final nameLength = view.getUint8(cursor++);
      if (cursor + nameLength + 1 > headerEnd) {
        throw const FormatException('Header AWS Event Stream không hợp lệ.');
      }
      final name = utf8.decode(
        Uint8List.sublistView(
          bytes,
          offset + cursor,
          offset + cursor + nameLength,
        ),
        allowMalformed: true,
      );
      cursor += nameLength;

      final valueType = view.getUint8(cursor++);
      switch (valueType) {
        case 0: // bool true
        case 1: // bool false
          break;
        case 2: // byte
          cursor += 1;
        case 3: // short
          cursor += 2;
        case 4: // int
          cursor += 4;
        case 5: // long
        case 8: // timestamp
          cursor += 8;
        case 6: // byte array
          if (cursor + 2 > headerEnd) {
            throw const FormatException('Header byte array AWS bị cắt.');
          }
          final len = view.getUint16(cursor, Endian.big);
          cursor += 2 + len;
        case 7: // UTF-8 string
          if (cursor + 2 > headerEnd) {
            throw const FormatException('Header chuỗi AWS bị cắt.');
          }
          final len = view.getUint16(cursor, Endian.big);
          cursor += 2;
          if (cursor + len > headerEnd) {
            throw const FormatException('Giá trị header AWS vượt giới hạn.');
          }
          headers[name] = utf8.decode(
            Uint8List.sublistView(bytes, offset + cursor, offset + cursor + len),
            allowMalformed: true,
          );
          cursor += len;
        case 9: // uuid
          cursor += 16;
        default:
          throw FormatException(
            'Kiểu header AWS Event Stream không hỗ trợ: $valueType.',
          );
      }

      if (cursor > headerEnd) {
        throw const FormatException('Header AWS Event Stream vượt độ dài.');
      }
    }

    final payloadStart = offset + headerEnd;
    final payloadEnd = offset + totalLength - 4;
    final rawPayload = payloadEnd > payloadStart
        ? Uint8List.fromList(
            Uint8List.sublistView(bytes, payloadStart, payloadEnd),
          )
        : Uint8List(0);
    Map<String, Object?> payload = const <String, Object?>{};
    final contentType = headers[':content-type']?.toLowerCase() ?? '';
    final messageType = headers[':message-type'] ?? '';
    final eventType = headers[':event-type'] ?? '';
    final expectsJson = contentType.contains('json') ||
        messageType == 'exception' ||
        eventType == 'TranscriptEvent';

    if (rawPayload.isNotEmpty && expectsJson) {
      final text = utf8.decode(rawPayload, allowMalformed: true).trim();
      if (text.isNotEmpty) {
        final decoded = jsonDecode(text);
        if (decoded is Map<String, Object?>) {
          payload = decoded;
        } else if (decoded is Map) {
          payload = Map<String, Object?>.from(decoded);
        }
      }
    }

    messages.add(
      AwsEventStreamMessage(
        headers: headers,
        payload: payload,
        rawPayload: rawPayload,
      ),
    );
    offset += totalLength;
  }

  return messages;
}

@immutable
class AwsTranscriptSnapshot {
  const AwsTranscriptSnapshot({
    required this.finalizedTranscript,
    required this.interimTranscript,
    required this.finalizedSegmentsCount,
  });

  final String finalizedTranscript;
  final String interimTranscript;
  final int finalizedSegmentsCount;
}

/// Maintains finalized and partial Amazon Transcribe Streaming results keyed
/// by `ResultId`, sorted chronologically by `StartTime`.
class AwsTranscribeTranscriptAccumulator {
  final Map<String, ({String text, double start})> _finals =
      <String, ({String text, double start})>{};
  final Map<String, ({String text, double start})> _partials =
      <String, ({String text, double start})>{};

  void reset() {
    _finals.clear();
    _partials.clear();
  }

  AwsTranscriptSnapshot apply(Map<String, Object?> payload) {
    final transcriptObj = payload['Transcript'] ?? payload['transcript'];
    if (transcriptObj is! Map) {
      return snapshot;
    }
    final resultsObj = transcriptObj['Results'] ?? transcriptObj['results'];
    if (resultsObj is! List) {
      return snapshot;
    }

    for (final rawResult in resultsObj) {
      if (rawResult is! Map) continue;
      final alternatives =
          rawResult['Alternatives'] ?? rawResult['alternatives'];
      if (alternatives is! List || alternatives.isEmpty) continue;
      final firstAlt = alternatives.first;
      if (firstAlt is! Map) continue;
      final rawText = firstAlt['Transcript'] ?? firstAlt['transcript'];
      if (rawText is! String) continue;
      final text = rawText.trim();
      if (text.isEmpty) continue;

      final resultId =
          (rawResult['ResultId'] ?? rawResult['resultId'])?.toString() ??
          'seg_${_finals.length + _partials.length}';
      final rawStart = rawResult['StartTime'] ?? rawResult['startTime'];
      final start = rawStart is num ? rawStart.toDouble() : 0.0;
      final isPartial =
          (rawResult['IsPartial'] ?? rawResult['isPartial']) == true;

      if (isPartial) {
        if (!_finals.containsKey(resultId)) {
          _partials[resultId] = (text: text, start: start);
        }
      } else {
        _finals[resultId] = (text: text, start: start);
        _partials.remove(resultId);
      }
    }

    return snapshot;
  }

  AwsTranscriptSnapshot get snapshot => AwsTranscriptSnapshot(
    finalizedTranscript: _joinEntries(_finals.values),
    interimTranscript: _joinEntries(_partials.values),
    finalizedSegmentsCount: _finals.length,
  );

  String _joinEntries(Iterable<({String text, double start})> entries) {
    final sorted = entries.toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return sorted.map((e) => e.text).join(' ').trim();
  }
}

final RegExp _wssUrlRegex = RegExp(r'''wss://[^\s'",)]+''', caseSensitive: false);
final RegExp _amzQueryParamRegex = RegExp(
  r'''X-Amz-[A-Za-z0-9-]+=[^\s&'",)]+''',
  caseSensitive: false,
);

/// Redacts pre-signed WebSocket URLs and AWS SigV4 query parameters before
/// logging or surfacing provider exceptions.
String sanitizeAwsSensitiveText(String text) {
  return text
      .replaceAll(_wssUrlRegex, 'wss://<redacted>')
      .replaceAll(_amzQueryParamRegex, 'X-Amz-<redacted>');
}
