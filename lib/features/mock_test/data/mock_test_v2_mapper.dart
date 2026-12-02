import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_v2.dart';

abstract final class MockTestV2Mapper {
  static List<PracticeSetSummary> readPracticeSetsEnvelope(Object? body) {
    return readEnvelopeList(body)
        .map(
          (m) => PracticeSetSummary(
            id: readRequiredPositiveInt(m, 'mockTestId'),
            title: readStringOrEmpty(m, 'title'),
            description: readStringOrEmpty(m, 'description'),
            jlptLevelName: readStringOrEmpty(m, 'jlptLevelName'),
            examKind: readOptionalString(m, 'examKind') ?? 'PracticeSet',
            timeLimitMinutes: readIntOrZero(m, 'timeLimitMinutes'),
            questionCount: readIntOrZero(m, 'questionCount'),
            includedSkills: _stringList(m['includedSkills']),
            userStatus: readOptionalString(m, 'userStatus') ?? 'NOT_STARTED',
            activeAttemptId: readOptionalInt(m, 'activeAttemptId'),
            activeAnsweredCount: readOptionalInt(m, 'activeAnsweredCount'),
            activeTotalQuestions: readOptionalInt(m, 'activeTotalQuestions'),
            canStart: readOptionalBool(m, 'canStart') ?? true,
          ),
        )
        .toList(growable: false);
  }

  static PracticeSetPreview readPreviewEnvelope(Object? body) {
    final m = readEnvelopeObject(body);
    return PracticeSetPreview(
      mockTestId: readRequiredPositiveInt(m, 'mockTestId'),
      title: readStringOrEmpty(m, 'title'),
      description: readStringOrEmpty(m, 'description'),
      jlptLevelName: readStringOrEmpty(m, 'jlptLevelName'),
      timeLimitMinutes: readIntOrZero(m, 'timeLimitMinutes'),
      questionCount: readIntOrZero(m, 'questionCount'),
      includedSkills: _stringList(m['includedSkills']),
      userStatus: readOptionalString(m, 'userStatus') ?? 'NOT_STARTED',
    );
  }

  static MockTestHistoryPage readPagedHistoryEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    final rawItems = map['items'] is List<Object?>
        ? (map['items'] as List<Object?>)
              .whereType<Map<Object?, Object?>>()
              .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
              .toList(growable: false)
        : const <Map<String, Object?>>[];
    return MockTestHistoryPage(
      items: rawItems
          .map(
            (m) => MockTestHistoryRecord(
              attemptId: readRequiredPositiveInt(m, 'attemptId'),
              mockTestId: readRequiredPositiveInt(m, 'mockTestId'),
              title: readStringOrEmpty(m, 'title'),
              jlptLevelName: readStringOrEmpty(m, 'jlptLevelName'),
              submittedAt:
                  readOptionalTimestamp(m, 'submittedAt')?.value ??
                  DateTime.now().toUtc(),
              totalScore: readDoubleOrZero(m, 'totalScore'),
            ),
          )
          .toList(growable: false),
      page: readOptionalInt(map, 'page') ?? 1,
      pageSize: readOptionalInt(map, 'pageSize') ?? 10,
      totalCount: readIntOrZero(map, 'totalCount'),
      totalPages: readOptionalInt(map, 'totalPages') ?? 1,
    );
  }

  static MockQuestionAiExplanation readExplanationEnvelope(Object? body) {
    final map = readEnvelopeObject(body);
    final rawOpts = map['options'] is List<Object?>
        ? (map['options'] as List<Object?>)
              .whereType<Map<Object?, Object?>>()
              .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
              .toList(growable: false)
        : const <Map<String, Object?>>[];
    return MockQuestionAiExplanation(
      questionId: readRequiredPositiveInt(map, 'questionId'),
      score: readIntOrZero(map, 'score'),
      maxScore: readIntOrZero(map, 'maxScore'),
      explanation: readStringOrEmpty(map, 'explanation'),
      options: rawOpts
          .map(
            (o) => MockOptionExplanation(
              optionId: readIntOrZero(o, 'optionId'),
              selected: readBoolOrFalse(o, 'selected'),
              isCorrect: readBoolOrFalse(o, 'isCorrect'),
              reason: readStringOrEmpty(o, 'reason'),
            ),
          )
          .toList(growable: false),
    );
  }

  static List<String> _stringList(Object? raw) {
    if (raw is! List<Object?>) return const <String>[];
    return raw.whereType<String>().toList(growable: false);
  }
}
