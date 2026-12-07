import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/network/json_read_helpers.dart';
import 'package:rikipath_mobile/features/learning/data/learning_api_paths.dart';
import 'package:rikipath_mobile/features/learning/data/learning_dtos.dart';
import 'package:rikipath_mobile/features/learning/data/learning_mapper.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

class ApiStandardRoadmapRepository
    implements StandardRoadmapRepository, AdaptiveRoadmapRepository {
  const ApiStandardRoadmapRepository(this._client);

  final ApiClient _client;

  @override
  Future<StandardRoadmap> load() async {
    final response = await _client.get<Object?>(
      LearningApiPaths.standardRoadmap,
    );
    return _readRoadmap(response.data, strictLessonCount: true);
  }

  @override
  Future<StandardRoadmap> loadAdaptive() async {
    final response = await _client.get<Object?>(
      LearningApiPaths.standardRoadmapAdaptive,
    );
    return _readRoadmap(response.data, strictLessonCount: false);
  }

  @override
  Future<StandardRoadmap> activate() async {
    final response = await _client.post<Object?>(
      LearningApiPaths.standardRoadmapActivate,
    );
    return _readRoadmap(response.data, strictLessonCount: false);
  }

  @override
  Future<Lesson> loadAssessmentLesson(int lessonId) async {
    final response = await _client.get<Object?>(
      LearningApiPaths.assessmentRoadmapLesson(lessonId),
    );
    try {
      return LearningMapper.lesson(readLessonDetail(response.data));
    } on FormatException {
      throw const UnknownError(
        message: 'The assessment lesson response did not match the contract.',
      );
    }
  }

  @override
  Future<LessonProgress> completeAssessmentLesson(int lessonId) async {
    final response = await _client.post<Object?>(
      LearningApiPaths.completeAssessmentRoadmapLesson(lessonId),
    );
    try {
      return LearningMapper.progress(readLessonDetail(response.data));
    } on FormatException {
      throw const UnknownError(
        message: 'The assessment lesson progress did not match the contract.',
      );
    }
  }

  StandardRoadmap _readRoadmap(
    Object? body, {
    required bool strictLessonCount,
  }) {
    try {
      final result = readEnvelopeObject(body);
      final rawLessons = result['lessons'];
      if (rawLessons is! List<Object?>) {
        throw const FormatException('Expected roadmap lessons.');
      }
      final lessons = rawLessons.map(_parseLesson).toList(growable: false);
      final rawStages = result['stages'];
      final stages = rawStages is List<Object?>
          ? rawStages.map(_parseStage).toList(growable: false)
          : const <StandardRoadmapStage>[];
      final rawSkills = result['skillProfile'];
      final skillProfile = rawSkills is List<Object?>
          ? rawSkills.map(_parseSkillProfile).toList(growable: false)
          : const <AdaptiveSkillProfileItem>[];

      final total = _int(result, 'totalLessons');
      final completed = _int(result, 'completedLessons');
      if (total < 0 || completed < 0 || completed > total) {
        throw const FormatException('Invalid roadmap counts.');
      }
      if (strictLessonCount && lessons.length != total) {
        throw const FormatException('Invalid roadmap lesson count.');
      }

      final mode = _string(result, 'learningMode');
      final effectiveLessons = lessons.isNotEmpty
          ? lessons
          : stages.expand((stage) => stage.lessons).toList(growable: false);

      return StandardRoadmap(
        currentStudyLevelId: _positiveInt(result, 'currentStudyLevelId'),
        currentStudyLevelName: _string(result, 'currentStudyLevelName'),
        targetJlptLevelId: _optionalPositiveInt(result, 'targetJlptLevelId'),
        targetJlptLevelName: readOptionalString(result, 'targetJlptLevelName'),
        learningMode: switch (mode) {
          'STANDARD' => LearningMode.standard,
          'AI_PERSONALIZED' => LearningMode.aiPersonalized,
          _ => throw const FormatException('Unsupported learning mode.'),
        },
        totalLessons: total,
        completedLessons: completed,
        nextLessonId: _optionalPositiveInt(result, 'nextLessonId'),
        lessons: effectiveLessons,
        hasPlacementEvidence: readBoolOrFalse(result, 'hasPlacementEvidence'),
        placementDecision:
            readOptionalString(result, 'placementDecision') ?? 'NOT_TAKEN',
        dailyStudyMinutes:
            readOptionalInt(result, 'dailyStudyMinutes') ?? 30,
        srsDueTodayCount: readIntOrZero(result, 'srsDueTodayCount'),
        daysSinceLastStudy: readIntOrZero(result, 'daysSinceLastStudy'),
        workloadAdvice: readOptionalString(result, 'workloadAdvice'),
        adaptiveNotice: readOptionalString(result, 'adaptiveNotice'),
        nextRecommendationReason: readOptionalString(
          result,
          'nextRecommendationReason',
        ),
        nextActionType: readOptionalString(result, 'nextActionType'),
        nextCheckpointExerciseId: readOptionalInt(
          result,
          'nextCheckpointExerciseId',
        ),
        skillProfile: skillProfile,
        stages: stages,
      );
    } on FormatException {
      throw const UnknownError(
        message: 'The Standard Roadmap response did not match the contract.',
      );
    }
  }

  StandardRoadmapLesson _parseLesson(Object? item) {
    final lesson = _map(item);
    final progress = _int(lesson, 'progressPercent');
    if (progress < 0 || progress > 100) {
      throw const FormatException('Invalid lesson progress.');
    }
    final quickScore = lesson['quickCheckPassingScorePercent'];
    final bestScore = lesson['bestPracticeScore'];
    return StandardRoadmapLesson(
      lessonId: _positiveInt(lesson, 'lessonId'),
      title: _string(lesson, 'title'),
      sortOrder: _int(lesson, 'sortOrder'),
      progressPercent: progress,
      isCompleted: readBoolOrFalse(lesson, 'isCompleted'),
      isStudied: readBoolOrFalse(lesson, 'isStudied'),
      skillCode: readOptionalString(lesson, 'skillCode'),
      languageSkillName: readOptionalString(lesson, 'languageSkillName'),
      levelCode: readOptionalString(lesson, 'levelCode'),
      topicTitle: readOptionalString(lesson, 'topicTitle'),
      description: readOptionalString(lesson, 'description'),
      learningObjectives: readOptionalString(lesson, 'learningObjectives'),
      hasPracticeExercise: readBoolOrFalse(lesson, 'hasPracticeExercise'),
      practicePassed: readBoolOrFalse(lesson, 'practicePassed'),
      needsReview: readBoolOrFalse(lesson, 'needsReview'),
      isLocked: readBoolOrFalse(lesson, 'isLocked'),
      estimatedMinutes: readOptionalInt(lesson, 'estimatedMinutes') ?? 15,
      completionState:
          readOptionalString(lesson, 'completionState') ?? 'NotStarted',
      isRecommendedNext: readBoolOrFalse(lesson, 'isRecommendedNext'),
      isRemediation: readBoolOrFalse(lesson, 'isRemediation'),
      recommendationReason: readOptionalString(lesson, 'recommendationReason'),
      bestPracticeScore: bestScore is num ? bestScore.toDouble() : null,
      vocabularyCount: readIntOrZero(lesson, 'vocabularyCount'),
      kanjiCount: readIntOrZero(lesson, 'kanjiCount'),
      grammarCount: readIntOrZero(lesson, 'grammarCount'),
      quickCheckExerciseId: readOptionalInt(lesson, 'quickCheckExerciseId'),
      quickCheckQuestionCount:
          readIntOrZero(lesson, 'quickCheckQuestionCount'),
      quickCheckPassingScorePercent:
          quickScore is num ? quickScore.toDouble() : null,
    );
  }

  AdaptiveSkillProfileItem _parseSkillProfile(Object? item) {
    final json = _map(item);
    final rawPercent = json['proficiencyPercent'];
    return AdaptiveSkillProfileItem(
      skillCode: readStringOrEmpty(json, 'skillCode'),
      skillLabel: readStringOrEmpty(json, 'skillLabel'),
      proficiencyStatus:
          readOptionalString(json, 'proficiencyStatus') ?? 'NOT_YET_ASSESSED',
      proficiencyPercent: rawPercent is num ? rawPercent.toDouble() : null,
      confidence: readOptionalString(json, 'confidence') ?? 'low',
      priority: readOptionalString(json, 'priority') ?? 'needs_assessment',
      evidenceCount: readIntOrZero(json, 'evidenceCount'),
      weightedQuestionCount: readDoubleOrZero(json, 'weightedQuestionCount'),
      summary: readStringOrEmpty(json, 'summary'),
    );
  }

  RoadmapCheckpoint _parseCheckpoint(Object? item) {
    final json = _map(item);
    final rawBest = json['bestScorePercent'];
    return RoadmapCheckpoint(
      exerciseId: readRequiredPositiveInt(json, 'exerciseId'),
      title: readStringOrEmpty(json, 'title'),
      description: readOptionalString(json, 'description'),
      scope: readStringOrEmpty(json, 'scope'),
      skillCode: readStringOrEmpty(json, 'skillCode'),
      questionCount: readIntOrZero(json, 'questionCount'),
      passingScorePercent:
          readOptionalInt(json, 'passingScorePercent')?.toDouble() ??
          (json['passingScorePercent'] is num
              ? (json['passingScorePercent']! as num).toDouble()
              : 70),
      isUnlocked: readBoolOrFalse(json, 'isUnlocked'),
      isPassed: readBoolOrFalse(json, 'isPassed'),
      isCompleted: readBoolOrFalse(json, 'isCompleted'),
      needsReview: readBoolOrFalse(json, 'needsReview'),
      bestScorePercent: rawBest is num ? rawBest.toDouble() : null,
      attemptCount: readIntOrZero(json, 'attemptCount'),
      status: readOptionalString(json, 'status') ?? 'Locked',
      lockReason: readOptionalString(json, 'lockReason'),
    );
  }

  StandardRoadmapStage _parseStage(Object? item) {
    final json = _map(item);
    final rawLessons = json['lessons'];
    final stageLessons = rawLessons is List<Object?>
        ? rawLessons.map(_parseLesson).toList(growable: false)
        : const <StandardRoadmapLesson>[];
    final rawGroupQuiz = json['groupQuiz'];
    final rawStageAssessment = json['stageAssessment'];
    return StandardRoadmapStage(
      stageId: readIntOrZero(json, 'stageId'),
      stageCode: readOptionalString(json, 'stageCode'),
      title: readStringOrEmpty(json, 'title'),
      description: readOptionalString(json, 'description'),
      learningObjectives: readOptionalString(json, 'learningObjectives'),
      levelCode: readStringOrEmpty(json, 'levelCode'),
      isBridgeStage: readBoolOrFalse(json, 'isBridgeStage'),
      sortOrder: readIntOrZero(json, 'sortOrder'),
      status: readOptionalString(json, 'status') ?? 'NotStarted',
      needsReview: readBoolOrFalse(json, 'needsReview'),
      totalLessons: readIntOrZero(json, 'totalLessons'),
      completedLessons: readIntOrZero(json, 'completedLessons'),
      estimatedMinutesTotal: readIntOrZero(json, 'estimatedMinutesTotal'),
      lessons: stageLessons,
      groupQuiz: rawGroupQuiz is Map<Object?, Object?>
          ? _parseCheckpoint(rawGroupQuiz)
          : null,
      stageAssessment: rawStageAssessment is Map<Object?, Object?>
          ? _parseCheckpoint(rawStageAssessment)
          : null,
    );
  }
}

Map<String, Object?> _map(Object? value) {
  if (value is! Map<Object?, Object?>) {
    throw const FormatException('Expected JSON object.');
  }
  return value.map((key, item) {
    if (key is! String) throw const FormatException('Expected JSON keys.');
    return MapEntry(key, item);
  });
}

int _int(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw FormatException('Expected integer $key.');
}

int _positiveInt(Map<String, Object?> json, String key) {
  final value = _int(json, key);
  if (value > 0) return value;
  throw FormatException('Expected positive integer $key.');
}

int? _optionalPositiveInt(Map<String, Object?> json, String key) {
  if (json[key] == null) return null;
  return _positiveInt(json, key);
}

String _string(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected string $key.');
}
