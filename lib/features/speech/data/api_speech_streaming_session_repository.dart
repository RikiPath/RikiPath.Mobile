import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/speech/data/speech_api_paths.dart';
import 'package:rikipath_mobile/features/speech/data/speech_streaming_session_dto.dart';
import 'package:rikipath_mobile/features/speech/domain/speech_session.dart';

class ApiSpeechStreamingSessionRepository
    implements SpeechStreamingSessionRepository {
  const ApiSpeechStreamingSessionRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<SpeechStreamingSession> createStreamingSession() async {
    final response = await _apiClient.post<Object?>(
      SpeechApiPaths.streamingSession,
    );
    try {
      return SpeechStreamingSessionDto.fromEnvelope(response.data).toDomain();
    } on FormatException catch (error) {
      throw UnknownError(
        message:
            'Cấu hình phiên nhận diện AWS từ máy chủ không hợp lệ: ${error.message}',
      );
    }
  }
}
