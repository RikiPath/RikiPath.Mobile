import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/mock_test/data/mock_test_api_paths.dart';
import 'package:rikipath_mobile/features/mock_test/data/mock_test_dtos.dart';
import 'package:rikipath_mobile/features/mock_test/data/mock_test_mapper.dart';
import 'package:rikipath_mobile/features/mock_test/data/mock_test_v2_mapper.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_repository.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_v2.dart';

class ApiMockTestRepository
    implements MockTestRepository, MockTestV2Repository {
  const ApiMockTestRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<LiveMockTestSummary>> loadTestsByLevel(int jlptLevelId) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.testsByLevel(jlptLevelId),
    );
    return readMockTestSummaries(
      response.data,
    ).map(MockTestMapper.summary).toList(growable: false);
  }

  @override
  Future<LiveMockTestAttempt> start(int mockTestId) async {
    final response = await _client.post<Object?>(
      MockTestApiPaths.start(mockTestId),
    );
    return MockTestMapper.attempt(readStartAttempt(response.data));
  }

  @override
  Future<LiveMockTestAttempt?> loadActive(int mockTestId) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.active(mockTestId),
    );
    final attempt = readActiveAttempt(response.data);
    return attempt == null ? null : MockTestMapper.attempt(attempt);
  }

  @override
  Future<LiveMockTestResult> submit(
    int attemptId,
    List<MockTestAnswerSubmission> answers,
  ) async {
    final response = await _client.post<Object?>(
      MockTestApiPaths.submit(attemptId),
      data: <String, Object?>{
        'answers': answers
            .map((answer) => answer.toJson())
            .toList(growable: false),
      },
    );
    return MockTestMapper.result(readAttemptResult(response.data));
  }

  @override
  Future<void> saveAnswer(
    int attemptId,
    MockTestAnswerSubmission answer,
  ) async {
    await _client.put<Object?>(
      MockTestApiPaths.saveAnswer(attemptId),
      data: answer.toJson(),
    );
  }

  @override
  Future<LiveMockTestResult> finalizeExpired(int attemptId) async {
    final response = await _client.post<Object?>(
      MockTestApiPaths.finalizeExpired(attemptId),
    );
    return MockTestMapper.result(readAttemptResult(response.data));
  }

  @override
  Future<LiveMockTestResult> loadResult(int attemptId) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.result(attemptId),
    );
    return MockTestMapper.result(readAttemptResult(response.data));
  }

  @override
  Future<LiveMockTestDetailedResult> loadDetailedResult(int attemptId) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.detailedResult(attemptId),
    );
    return MockTestMapper.detailed(readDetailedAttemptResult(response.data));
  }

  Future<List<MockTestHistoryRecord>> loadHistory() async {
    final response = await _client.get<Object?>(MockTestApiPaths.history);
    return readMockTestHistory(
      response.data,
    ).map(MockTestMapper.historyRecord).toList(growable: false);
  }

  Future<List<MockTestWrongQuestionCard>> loadWrongQuestions({
    int? practiceTestId,
  }) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.wrongQuestions(practiceTestId: practiceTestId),
    );
    return readMockTestWrongQuestions(
      response.data,
    ).map(MockTestMapper.wrongQuestion).toList(growable: false);
  }

  @override
  Future<void> saveAnswersBatch(
    int attemptId,
    List<MockTestAnswerSubmission> answers,
  ) async {
    await _client.put<Object?>(
      MockTestApiPaths.saveAnswersBatch(attemptId),
      data: <String, Object?>{
        'answers': answers.map((a) => a.toJson()).toList(growable: false),
      },
    );
  }

  @override
  Future<List<PracticeSetSummary>> loadPracticeSets({
    int? certificateLevelId,
    String? examKind,
    String? keyword,
    String? status,
  }) async {
    final normalizedKeyword = keyword?.trim();
    final response = await _client.get<Object?>(
      MockTestApiPaths.practiceSets,
      queryParameters: <String, Object?>{
        'certificateLevelId': ?certificateLevelId,
        'examKind': ?examKind,
        if (normalizedKeyword != null && normalizedKeyword.isNotEmpty)
          'keyword': normalizedKeyword,
        'status': ?status,
      },
    );
    return MockTestV2Mapper.readPracticeSetsEnvelope(response.data);
  }

  @override
  Future<PracticeSetPreview> loadPracticeSetPreview(int practiceTestId) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.practiceSetPreview(practiceTestId),
    );
    return MockTestV2Mapper.readPreviewEnvelope(response.data);
  }

  @override
  Future<MockTestHistoryPage> loadPagedHistory({
    String? kind,
    String? status,
    String? level,
    int page = 1,
    int pageSize = 10,
  }) async {
    final response = await _client.get<Object?>(
      MockTestApiPaths.historyPaged,
      queryParameters: <String, Object?>{
        'kind': ?kind,
        'status': ?status,
        'level': ?level,
        'page': page,
        'pageSize': pageSize,
      },
    );
    return MockTestV2Mapper.readPagedHistoryEnvelope(response.data);
  }

  @override
  Future<MockQuestionAiExplanation> explainQuestion(
    int attemptId,
    int questionId,
  ) async {
    final response = await _client.post<Object?>(
      MockTestApiPaths.explainQuestion(attemptId, questionId),
    );
    return MockTestV2Mapper.readExplanationEnvelope(response.data);
  }
}
