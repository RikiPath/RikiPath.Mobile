import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/learning/data/learning_api_paths.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_practice.dart';

/// Sử dụng PracticeExercises V2 (/api/practice-exercises/*) với fallback V1 khi cần.
class ApiLessonPracticeRepository
    implements
        LessonPracticeRepository,
        LessonPracticeV2Repository,
        CheckpointPracticeRepository {
  const ApiLessonPracticeRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<LessonPracticeExercise>> loadForLesson(int lessonId) async {
    final response = await _client.get<Object?>(
      '/api/PracticeExercise/lesson/$lessonId',
    );
    return _parseExercises(response.data, expectedLessonId: lessonId);
  }

  @override
  Future<List<LessonPracticeExercise>> loadForLessonV2(int lessonId) async {
    try {
      final response = await _client.get<Object?>(
        LearningApiPaths.v2LessonExercises(lessonId),
      );
      final parsed = _parseExercises(response.data, expectedLessonId: lessonId);
      if (parsed.isNotEmpty) return parsed;
    } on NotFoundError {
      // Fallback below.
    }
    return loadForLesson(lessonId);
  }

  @override
  Future<LessonPracticeAttempt> start(int exerciseId) async {
    final response = await _client.post<Object?>(
      '/api/PracticeExercise/$exerciseId/start',
    );
    return _parseAttempt(response.data, expectedExerciseId: exerciseId);
  }

  @override
  Future<LessonPracticeAttempt> startV2(
    int exerciseId, {
    bool fromCatalog = false,
    String? skill,
  }) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.startV2ExerciseAttempt(exerciseId),
      queryParameters: <String, Object?>{
        if (fromCatalog) 'fromCatalog': true,
        if (skill != null && skill.isNotEmpty) 'skill': skill,
      },
    );
    return _parseAttempt(response.data, expectedExerciseId: exerciseId);
  }

  @override
  Future<LessonPracticeResult> submit({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  }) async {
    final response = await _client.post<Object?>(
      '/api/PracticeExercise/attempt/$attemptId/submit',
      data: _submitPayload(selectedOptionIds, textAnswers),
    );
    return _parseResult(response.data, expectedAttemptId: attemptId);
  }

  @override
  Future<LessonPracticeResult> submitV2({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  }) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.submitV2ExerciseAttempt(attemptId),
      data: _submitPayload(selectedOptionIds, textAnswers),
    );
    return _parseResult(response.data, expectedAttemptId: attemptId);
  }

  @override
  Future<List<LessonPracticeExercise>> loadCheckpoints({int? topicId}) async {
    final response = await _client.get<Object?>(
      LearningApiPaths.checkpoints,
      queryParameters: <String, Object?>{'topicId': ?topicId},
    );
    return _parseExercises(response.data);
  }

  @override
  Future<LessonPracticeAttempt> startCheckpoint(int exerciseId) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.startCheckpointAttempt(exerciseId),
    );
    return _parseAttempt(response.data, expectedExerciseId: exerciseId);
  }

  @override
  Future<LessonPracticeResult> submitCheckpoint({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
  }) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.submitCheckpointAttempt(attemptId),
      data: _submitPayload(selectedOptionIds, const <int, String>{}),
    );
    return _parseResult(response.data, expectedAttemptId: attemptId);
  }

  @override
  Future<List<LessonPracticeExercise>> loadForAssessmentRoadmapLesson(
    int lessonId,
  ) async {
    final response = await _client.get<Object?>(
      LearningApiPaths.assessmentLessonExercises(lessonId),
    );
    return _parseExercises(response.data, expectedLessonId: lessonId);
  }

  @override
  Future<LessonPracticeAttempt> startAssessmentRoadmapAttempt(
    int exerciseId,
  ) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.startAssessmentExerciseAttempt(exerciseId),
    );
    return _parseAttempt(response.data, expectedExerciseId: exerciseId);
  }

  @override
  Future<LessonPracticeResult> submitAssessmentRoadmapAttempt({
    required int attemptId,
    required Map<int, int> selectedOptionIds,
    required Map<int, String> textAnswers,
  }) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.submitAssessmentExerciseAttempt(attemptId),
      data: _submitPayload(selectedOptionIds, textAnswers),
    );
    return _parseResult(response.data, expectedAttemptId: attemptId);
  }

  Map<String, Object?> _submitPayload(
    Map<int, int> selectedOptionIds,
    Map<int, String> textAnswers,
  ) {
    return <String, Object?>{
      'answers': <Map<String, Object?>>[
        for (final questionId in {
          ...selectedOptionIds.keys,
          ...textAnswers.keys,
        })
          <String, Object?>{
            'questionId': questionId,
            'selectedOptionId': selectedOptionIds[questionId],
            'textAnswer': textAnswers[questionId],
          },
      ],
    };
  }

  List<LessonPracticeExercise> _parseExercises(
    Object? body, {
    int? expectedLessonId,
  }) {
    final result = _result(body);
    if (result is! List<Object?>) {
      throw const FormatException('Practice exercise list is invalid.');
    }
    return result
        .map((item) {
          final json = _object(item);
          final parsedLessonId = json['lessonId'] is int
              ? json['lessonId']! as int
              : (expectedLessonId ?? 0);
          final exercise = LessonPracticeExercise(
            id: _positiveInt(json, 'id'),
            lessonId: parsedLessonId,
            title: _string(json, 'title'),
            description: _optionalString(json, 'description'),
            questionCount: _nonNegativeInt(json, 'questionCount'),
            bestScorePercent: _optionalNumber(json, 'bestScorePercent'),
            passingScorePercent:
                _optionalNumber(json, 'passingScorePercent') ?? 70,
            scope: _optionalString(json, 'scope'),
          );
          if (expectedLessonId != null &&
              json['lessonId'] is int &&
              exercise.lessonId != expectedLessonId) {
            throw const FormatException(
              'Practice exercise belongs to another lesson.',
            );
          }
          return exercise;
        })
        .toList(growable: false);
  }

  LessonPracticeAttempt _parseAttempt(
    Object? body, {
    required int expectedExerciseId,
  }) {
    final json = _object(_result(body));
    final questions = _list(json, 'questions')
        .map((item) {
          final question = _object(item);
          final qId = question['id'] is int
              ? question['id']! as int
              : _positiveInt(question, 'questionId');
          return LessonPracticeQuestion(
            id: qId,
            text: _optionalString(question, 'questionText') ??
                _string(question, 'content'),
            options: _list(question, 'options')
                .map((item) {
                  final option = _object(item);
                  final oId = option['id'] is int
                      ? option['id']! as int
                      : _positiveInt(option, 'optionId');
                  return LessonPracticeOption(
                    id: oId,
                    text: _optionalString(option, 'optionText') ??
                        _string(option, 'content'),
                  );
                })
                .toList(growable: false),
          );
        })
        .toList(growable: false);
    final saved = <int, int>{};
    final savedText = <int, String>{};
    final rawSaved = json['savedAnswers'];
    if (rawSaved is List<Object?>) {
      for (final item in rawSaved) {
        final answer = _object(item);
        final questionId = _positiveInt(answer, 'questionId');
        final selectedId = answer['selectedOptionId'];
        if (selectedId is int && selectedId > 0) {
          saved[questionId] = selectedId;
        }
        final text = answer['textAnswer'];
        if (text is String && text.trim().isNotEmpty) {
          savedText[questionId] = text;
        }
      }
    }
    final parsedExerciseId = json['practiceExerciseId'] is int
        ? json['practiceExerciseId']! as int
        : expectedExerciseId;
    final attempt = LessonPracticeAttempt(
      attemptId: _positiveInt(json, 'attemptId'),
      exerciseId: parsedExerciseId,
      title: _optionalString(json, 'title') ?? '',
      questions: questions,
      savedOptionIds: saved,
      savedTextAnswers: savedText,
      resumed: json['resumed'] == true,
    );
    if (attempt.exerciseId != expectedExerciseId) {
      throw const FormatException(
        'Practice attempt belongs to another exercise.',
      );
    }
    return attempt;
  }

  LessonPracticeResult _parseResult(
    Object? body, {
    required int expectedAttemptId,
  }) {
    final json = _object(_result(body));
    final scorePercent = _number(json, 'scorePercent');
    final rawWeak = json['weakAreas'];
    final weakAreas = rawWeak is List<Object?>
        ? rawWeak.whereType<String>().toList(growable: false)
        : const <String>[];
    final rawQuestionResults = json['questionResults'];
    final questionResults = <LessonPracticeQuestionResult>[
      if (rawQuestionResults is List<Object?>)
        for (final item in rawQuestionResults)
          if (item is Map)
            () {
              final q = _object(item);
              return LessonPracticeQuestionResult(
                questionId: readIntOrZero(q, 'questionId'),
                questionText: readStringOrEmpty(q, 'questionText'),
                isCorrect: readBoolOrFalse(q, 'isCorrect'),
                selectedOptionText: _optionalString(q, 'selectedOptionText'),
                correctOptionText: _optionalString(q, 'correctOptionText'),
                explanation: _optionalString(q, 'explanation'),
              );
            }(),
    ];
    final rawSuggestions = json['reviewVocabularySuggestions'];
    final suggestions = <LessonSrsSuggestion>[
      if (rawSuggestions is List<Object?>)
        for (final item in rawSuggestions)
          if (item is Map)
            () {
              final s = _object(item);
              return LessonSrsSuggestion(
                suggestedKey: readStringOrEmpty(s, 'suggestedKey'),
                cardType: readOptionalString(s, 'cardType') ?? 'Vocabulary',
                sourceType: readOptionalString(s, 'sourceType') ?? 'Lesson',
                sourceId: readOptionalInt(s, 'sourceId'),
                lessonId: readOptionalInt(s, 'lessonId'),
                vocabularyId: readOptionalInt(s, 'vocabularyId'),
                kanjiId: readOptionalInt(s, 'kanjiId'),
                grammarPatternId: readOptionalInt(s, 'grammarPatternId'),
                srsCardTemplateId: readOptionalInt(s, 'srsCardTemplateId'),
                jlptLevel: readOptionalString(s, 'jlptLevel'),
                frontText: readStringOrEmpty(s, 'frontText'),
                backText: readStringOrEmpty(s, 'backText'),
                reading: readOptionalString(s, 'reading'),
                meaning: readOptionalString(s, 'meaning'),
                exampleSentence: readOptionalString(s, 'exampleSentence'),
                exampleMeaning: readOptionalString(s, 'exampleMeaning'),
                audioUrl: readOptionalString(s, 'audioUrl'),
                sourceLabel: readOptionalString(s, 'sourceLabel'),
                alreadyEnrolled: readBoolOrFalse(s, 'alreadyEnrolled'),
                existingReviewCardId: readOptionalInt(
                  s,
                  'existingReviewCardId',
                ),
              );
            }(),
    ];
    final rawProg = json['progression'];
    LessonPracticeProgression? progression;
    if (rawProg is Map) {
      final p = _object(rawProg);
      progression = LessonPracticeProgression(
        milestone: readOptionalString(p, 'milestone') ?? 'NONE',
        nextLessonId: readOptionalInt(p, 'nextLessonId'),
        nextLessonTitle: readOptionalString(p, 'nextLessonTitle'),
        nextStageId: readOptionalInt(p, 'nextStageId'),
        checkpointExerciseId: readOptionalInt(p, 'checkpointExerciseId'),
      );
    }
    final result = LessonPracticeResult(
      attemptId: _positiveInt(json, 'attemptId'),
      scorePercent: scorePercent,
      correctCount: _nonNegativeInt(json, 'correctCount'),
      gradedQuestions: json['gradedQuestions'] is int
          ? json['gradedQuestions']! as int
          : _nonNegativeInt(json, 'totalQuestions'),
      totalQuestions: _nonNegativeInt(json, 'totalQuestions'),
      passed: json['passed'] is bool ? json['passed']! as bool : null,
      needsReview: readBoolOrFalse(json, 'needsReview'),
      unlocksNextLearningPathDay: readBoolOrFalse(
        json,
        'unlocksNextLearningPathDay',
      ),
      weakAreas: weakAreas,
      nextRecommendation: _optionalString(json, 'nextRecommendation'),
      questionResults: List<LessonPracticeQuestionResult>.unmodifiable(
        questionResults,
      ),
      reviewVocabularySuggestions: List<LessonSrsSuggestion>.unmodifiable(
        suggestions,
      ),
      progression: progression,
    );
    if (result.attemptId != expectedAttemptId) {
      throw const FormatException(
        'Practice result belongs to another attempt.',
      );
    }
    return result;
  }
}

Object? _result(Object? body) {
  final envelope = _object(body);
  if (envelope['isSuccess'] != true) {
    throw const FormatException('Practice response was not successful.');
  }
  return envelope['result'];
}

Map<String, Object?> _object(Object? value) {
  if (value is! Map<Object?, Object?> ||
      value.keys.any((key) => key is! String)) {
    throw const FormatException('Expected a JSON object.');
  }
  return value.cast<String, Object?>();
}

List<Object?> _list(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is! List<Object?>) {
    throw FormatException('Expected a list field named $field.');
  }
  return value;
}

int _positiveInt(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is int && value > 0) return value;
  throw FormatException('Expected a positive integer field named $field.');
}

int _nonNegativeInt(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is int && value >= 0) return value;
  throw FormatException('Expected a non-negative integer field named $field.');
}

String _string(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is String) return value;
  throw FormatException('Expected a string field named $field.');
}

String? _optionalString(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value == null || value is String) return value as String?;
  throw FormatException('Expected a nullable string field named $field.');
}

double _number(Map<String, Object?> json, String field) {
  final value = json[field];
  if (value is num) return value.toDouble();
  throw FormatException('Expected a number field named $field.');
}

double? _optionalNumber(Map<String, Object?> json, String field) {
  if (json[field] == null) return null;
  return _number(json, field);
}
