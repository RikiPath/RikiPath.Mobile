import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/learning/data/learning_api_paths.dart';
import 'package:rikipath_mobile/features/learning/data/learning_dtos.dart';
import 'package:rikipath_mobile/features/learning/data/learning_mapper.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_repository.dart';

class ApiLessonRepository
    implements
        LessonRepository,
        LessonSrsSuggestionsRepository,
        LessonUnifiedSyncRepository {
  const ApiLessonRepository(this._client);

  final ApiClient _client;

  @override
  Future<Lesson> loadLesson(String routeId) async {
    final id = _lessonId(routeId);
    final response = await _client.get<Object?>(LearningApiPaths.lesson(id));
    return _readLesson(response.data, expectedId: id);
  }

  @override
  Future<Lesson> loadLessonForSource(
    String routeId, {
    String? sourceMode,
  }) async {
    final id = _lessonId(routeId);
    final path = sourceMode == 'roadmap'
        ? LearningApiPaths.assessmentRoadmapLesson(id)
        : LearningApiPaths.lesson(id);
    final response = await _client.get<Object?>(path);
    return _readLesson(response.data, expectedId: id);
  }

  @override
  Future<LessonProgress> updatePlaybackPosition({
    required String routeId,
    required int positionSeconds,
    required int durationSeconds,
  }) async {
    final id = _lessonId(routeId);
    final response = await _client.patch<Object?>(
      LearningApiPaths.playback(id),
      data: <String, Object?>{
        'positionSeconds': positionSeconds,
        'durationSeconds': durationSeconds,
      },
    );
    return _readProgress(response.data, expectedId: id);
  }

  @override
  Future<LessonProgress> completeLesson({required String routeId}) async {
    final id = _lessonId(routeId);
    final response = await _client.post<Object?>(LearningApiPaths.complete(id));
    return _readProgress(response.data, expectedId: id);
  }

  @override
  Future<LessonProgress> completeLessonForSource(
    String routeId, {
    String? sourceMode,
  }) async {
    final id = _lessonId(routeId);
    final path = sourceMode == 'roadmap'
        ? LearningApiPaths.completeAssessmentRoadmapLesson(id)
        : LearningApiPaths.complete(id);
    final response = await _client.post<Object?>(path);
    return _readProgress(response.data, expectedId: id);
  }

  @override
  Future<void> recordInteraction(int lessonId) async {
    await _client.post<Object?>(LearningApiPaths.lessonInteract(lessonId));
  }

  @override
  Future<void> enrollSrsSuggestionsBatch(
    List<LessonSrsSuggestion> suggestions,
  ) async {
    if (suggestions.isEmpty) return;
    await _client.post<Object?>(
      LearningApiPaths.reviewEnrollBatch,
      data: <String, Object?>{
        'cards': <Map<String, Object?>>[
          for (final suggestion in suggestions)
            <String, Object?>{
              'vocabularyId': ?suggestion.vocabularyId,
              'kanjiId': ?suggestion.kanjiId,
              'grammarPatternId': ?suggestion.grammarPatternId,
              'srsCardTemplateId': ?suggestion.srsCardTemplateId,
              'lessonId': ?suggestion.lessonId,
              'sourceId': ?suggestion.sourceId,
              'sourceType': suggestion.sourceType,
              'sourceLabel': ?suggestion.sourceLabel,
              'cardType': suggestion.cardType,
              'frontText': suggestion.frontText,
              'backText': suggestion.backText,
            },
        ],
      },
    );
  }

  @override
  Future<List<LessonSrsSuggestion>> loadSrsSuggestions(int lessonId) async {
    final response = await _client.get<Object?>(
      LearningApiPaths.lessonSrsSuggestions(lessonId),
    );
    try {
      final list = readEnvelopeList(response.data);
      return list
          .map(
            (json) => LessonSrsSuggestion(
              suggestedKey: readStringOrEmpty(json, 'suggestedKey'),
              cardType: readOptionalString(json, 'cardType') ?? 'Vocabulary',
              sourceType: readOptionalString(json, 'sourceType') ?? 'Lesson',
              sourceId: readOptionalInt(json, 'sourceId'),
              lessonId: readOptionalInt(json, 'lessonId') ?? lessonId,
              vocabularyId: readOptionalInt(json, 'vocabularyId'),
              kanjiId: readOptionalInt(json, 'kanjiId'),
              grammarPatternId: readOptionalInt(json, 'grammarPatternId'),
              srsCardTemplateId: readOptionalInt(json, 'srsCardTemplateId'),
              jlptLevel: readOptionalString(json, 'jlptLevel'),
              frontText: readStringOrEmpty(json, 'frontText'),
              backText: readStringOrEmpty(json, 'backText'),
              reading: readOptionalString(json, 'reading'),
              meaning: readOptionalString(json, 'meaning'),
              exampleSentence: readOptionalString(json, 'exampleSentence'),
              exampleMeaning: readOptionalString(json, 'exampleMeaning'),
              audioUrl: readOptionalString(json, 'audioUrl'),
              sourceLabel: readOptionalString(json, 'sourceLabel'),
              alreadyEnrolled: readBoolOrFalse(json, 'alreadyEnrolled'),
              existingReviewCardId: readOptionalInt(
                json,
                'existingReviewCardId',
              ),
            ),
          )
          .toList(growable: false);
    } on FormatException {
      throw const UnknownError(
        message: 'The lesson SRS suggestions response did not match the contract.',
      );
    }
  }

  @override
  Future<void> enrollSrsSuggestion(LessonSrsSuggestion suggestion) async {
    await _client.post<Object?>(
      LearningApiPaths.reviewEnroll,
      data: <String, Object?>{
        'vocabularyId': ?suggestion.vocabularyId,
        'kanjiId': ?suggestion.kanjiId,
        'grammarPatternId': ?suggestion.grammarPatternId,
        'srsCardTemplateId': ?suggestion.srsCardTemplateId,
        'lessonId': ?suggestion.lessonId,
        'sourceId': ?suggestion.sourceId,
        'sourceType': suggestion.sourceType,
        'sourceLabel': ?suggestion.sourceLabel,
        'cardType': suggestion.cardType,
        'frontText': suggestion.frontText,
        'backText': suggestion.backText,
      },
    );
  }

  Lesson _readLesson(Object? body, {required int expectedId}) {
    try {
      final lesson = LearningMapper.lesson(readLessonDetail(body));
      if (lesson.remoteLessonId != expectedId) {
        throw const FormatException('Mismatched lesson ID.');
      }
      return lesson;
    } on FormatException {
      throw const UnknownError(
        message: 'The lesson detail response did not match the contract.',
      );
    }
  }

  LessonProgress _readProgress(Object? body, {required int expectedId}) {
    try {
      final dto = readLessonDetail(body);
      if (dto.lessonId != expectedId) {
        throw const FormatException('Mismatched lesson ID.');
      }
      return LearningMapper.progress(dto);
    } on FormatException {
      throw const UnknownError(
        message: 'The lesson progress response did not match the contract.',
      );
    }
  }

  int _lessonId(String routeId) {
    final id = int.tryParse(routeId);
    if (id == null || id <= 0 || '$id' != routeId) {
      throw ArgumentError.value(
        routeId,
        'routeId',
        'Expected a backend lesson ID.',
      );
    }
    return id;
  }
}
