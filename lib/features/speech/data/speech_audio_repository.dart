import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/speech/data/speech_api_paths.dart';
import 'package:rikipath_mobile/features/writing_practice/data/api_essay_writing_repository.dart';
import 'package:rikipath_mobile/features/writing_practice/domain/essay_writing.dart';

class SpeechAudioRepository {
  const SpeechAudioRepository(this._client);

  final ApiClient _client;

  Future<String> transcribeAudio({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final form = FormData.fromMap(<String, Object?>{
      'audioFile': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final response = await _client.post<Object?>(
      SpeechApiPaths.transcribe,
      data: form,
      options: Options(
        receiveTimeout: const Duration(seconds: 180),
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    final body = response.data;
    if (body is Map) {
      final nested = body['result'] ?? body['data'];
      if (nested is String) return nested.trim();
      final payload = nested is Map ? nested : body;
      if (payload['recognized'] == false) {
        return '';
      }
      final direct = payload['text'];
      if (direct is String) return direct.trim();
    }
    throw const FormatException('Invalid Speech transcribe response.');
  }

  Future<EssayWritingResult> gradeAudio({
    required Uint8List bytes,
    required String fileName,
    int? certificateLevelId,
    String? topic,
  }) async {
    final form = FormData.fromMap(<String, Object?>{
      'audioFile': MultipartFile.fromBytes(bytes, filename: fileName),
      if (certificateLevelId != null && certificateLevelId > 0)
        'certificateLevelId': certificateLevelId,
      if (topic != null && topic.trim().isNotEmpty) 'topic': topic.trim(),
    });
    final response = await _client.post<Object?>(
      SpeechApiPaths.grade,
      data: form,
      options: Options(
        receiveTimeout: const Duration(seconds: 180),
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    return parseEssayWritingResult(response.data);
  }

  Future<EssayWritingResult> gradeTranscript({
    int? certificateLevelId,
    required String textContent,
    String? topic,
  }) async {
    final response = await _client.post<Object?>(
      '/api/PracticeSubmission/submit',
      data: <String, Object?>{
        'type': 'Speaking',
        if (certificateLevelId != null && certificateLevelId > 0)
          'certificateLevelId': certificateLevelId,
        'textContent': textContent.trim(),
        if (topic != null && topic.trim().isNotEmpty) 'topic': topic.trim(),
      },
    );
    return parseEssayWritingResult(response.data);
  }
}

final speechAudioRepositoryProvider = Provider<SpeechAudioRepository>(
  (ref) => SpeechAudioRepository(ref.watch(apiClientProvider)),
);
