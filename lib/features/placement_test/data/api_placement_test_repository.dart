import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_api_paths.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_dtos.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_mapper.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test_repository.dart';

class ApiPlacementTestRepository
    implements
        PlacementTestRepository,
        PlacementSkipRepository,
        PlacementAnswersSaveRepository,
        PlacementScopedRepository {
  const ApiPlacementTestRepository(this._client);

  final ApiClient _client;

  @override
  Future<PlacementTestStatus> loadStatus() => loadStatusScoped();

  @override
  Future<PlacementTestStatus> loadStatusScoped({
    int? assessmentLevelId,
    String? assessmentMode,
  }) async {
    final query = <String, Object?>{
      'assessmentLevelId': ?assessmentLevelId,
      if (assessmentMode != null && assessmentMode.isNotEmpty)
        'assessmentMode': assessmentMode,
    };
    final response = await _client.get<Object?>(
      PlacementTestApiPaths.status,
      queryParameters: query.isEmpty ? null : query,
    );
    return PlacementTestMapper.status(readPlacementTestStatus(response.data));
  }

  @override
  Future<PlacementTestStatus> skip() async {
    final response = await _client.post<Object?>(PlacementTestApiPaths.skip);
    return PlacementTestMapper.status(readPlacementTestStatus(response.data));
  }

  @override
  Future<PlacementTestAttempt?> loadActiveAttempt() async {
    final response = await _client.get<Object?>(
      PlacementTestApiPaths.activeAttempt,
    );
    final dto = readActivePlacementTest(response.data);
    return dto == null ? null : PlacementTestMapper.attempt(dto);
  }

  @override
  Future<PlacementTestAttempt> start() => startScoped();

  @override
  Future<PlacementTestAttempt> startScoped({
    bool retakeTargetAssessment = false,
    bool restartExisting = false,
    int? assessmentLevelId,
    String? assessmentMode,
  }) async {
    final body = <String, Object?>{
      if (retakeTargetAssessment) 'retakeTargetAssessment': true,
      if (restartExisting) 'restartExisting': true,
      'assessmentLevelId': ?assessmentLevelId,
      if (assessmentMode != null && assessmentMode.isNotEmpty)
        'assessmentMode': assessmentMode,
    };
    final response = await _client.post<Object?>(
      PlacementTestApiPaths.start,
      data: body.isEmpty ? null : body,
    );
    return PlacementTestMapper.attempt(readStartPlacementTest(response.data));
  }

  @override
  Future<PlacementAnswersSaved> saveAnswers(
    int attemptId,
    List<PlacementTestAnswerSubmission> answers,
  ) async {
    final response = await _client.put<Object?>(
      PlacementTestApiPaths.saveAnswers(attemptId),
      data: <String, Object?>{
        'answers': answers
            .map(
              (answer) => <String, Object?>{
                'questionId': answer.questionId,
                'selectedOptionId': answer.selectedOptionId,
              },
            )
            .toList(growable: false),
      },
    );
    return PlacementTestMapper.answersSaved(
      readPlacementAnswersSaved(response.data),
    );
  }

  @override
  Future<PlacementTestResult> submit(
    int attemptId,
    List<PlacementTestAnswerSubmission> answers,
  ) async {
    final response = await _client.post<Object?>(
      PlacementTestApiPaths.submit(attemptId),
      data: <String, Object?>{
        'answers': answers
            .map(
              (answer) => <String, Object?>{
                'questionId': answer.questionId,
                'selectedOptionId': answer.selectedOptionId,
              },
            )
            .toList(growable: false),
      },
    );
    return PlacementTestMapper.result(readPlacementTestResult(response.data));
  }

  @override
  Future<PlacementTestResult> loadResult(int attemptId) async {
    final response = await _client.get<Object?>(
      PlacementTestApiPaths.result(attemptId),
    );
    return PlacementTestMapper.result(readPlacementTestResult(response.data));
  }
}
