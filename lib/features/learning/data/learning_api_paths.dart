abstract final class LearningApiPaths {
  static const String lessons = '/api/LessonProgress/lessons';
  static const String standardRoadmap = '/api/StandardRoadmap';
  static const String standardRoadmapAdaptive = '/api/StandardRoadmap/adaptive';
  static const String standardRoadmapActivate = '/api/StandardRoadmap/activate';
  static const String generatePath = '/api/LearningPath/generate';
  static const String latestPath = '/api/LearningPath/latest';
  static const String activePath = '/api/LearningPath/active';
  static const String pathHistory = '/api/LearningPath/history';
  static const String previewPath = '/api/LearningPath/preview';
  static const String checkpoints = '/api/practice-exercises/checkpoints';
  static const String reviewEnroll = '/api/Review/enroll';

  static String startActiveDay(int day) =>
      '/api/LearningPath/active/days/$day/start';
  static String completeActiveDay(int day) =>
      '/api/LearningPath/active/days/$day/complete';

  static String confirmPreview(int pathId) =>
      '/api/LearningPath/previews/$pathId/confirm';
  static String cancelPreview(int pathId) =>
      '/api/LearningPath/previews/$pathId';

  static String lesson(int lessonId) => '$lessons/$lessonId';
  static String lessonSrsSuggestions(int lessonId) =>
      '${lesson(lessonId)}/srs-suggestions';
  static String playback(int lessonId) =>
      '${lesson(lessonId)}/playback-position';
  static String complete(int lessonId) => '${lesson(lessonId)}/complete';

  static String assessmentRoadmapLesson(int lessonId) =>
      '/api/StandardRoadmap/assessment/lessons/$lessonId';
  static String completeAssessmentRoadmapLesson(int lessonId) =>
      '/api/StandardRoadmap/assessment/lessons/$lessonId/complete';

  static String startCheckpointAttempt(int exerciseId) =>
      '/api/practice-exercises/checkpoints/$exerciseId/attempts';
  static String submitCheckpointAttempt(int attemptId) =>
      '/api/practice-exercises/checkpoints/attempts/$attemptId/submit';

  static String assessmentLessonExercises(int lessonId) =>
      '/api/practice-exercises/assessment-roadmap/lessons/$lessonId';
  static String startAssessmentExerciseAttempt(int exerciseId) =>
      '/api/practice-exercises/$exerciseId/assessment-roadmap/attempts';
  static String submitAssessmentExerciseAttempt(int attemptId) =>
      '/api/practice-exercises/assessment-roadmap/attempts/$attemptId/submit';
}
