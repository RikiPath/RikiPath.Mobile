import 'package:rikipath_mobile/features/learning/domain/lesson.dart';

abstract interface class LessonRepository {
  Future<Lesson> loadLesson(String routeId);

  Future<LessonProgress> updatePlaybackPosition({
    required String routeId,
    required int positionSeconds,
    required int durationSeconds,
  });

  Future<LessonProgress> completeLesson({required String routeId});
}

abstract interface class LessonSrsSuggestionsRepository {
  Future<List<LessonSrsSuggestion>> loadSrsSuggestions(int lessonId);

  Future<void> enrollSrsSuggestion(LessonSrsSuggestion suggestion);
}

abstract interface class LessonUnifiedSyncRepository {
  Future<Lesson> loadLessonForSource(String routeId, {String? sourceMode});

  Future<LessonProgress> completeLessonForSource(
    String routeId, {
    String? sourceMode,
  });

  Future<void> recordInteraction(int lessonId);

  Future<void> enrollSrsSuggestionsBatch(
    List<LessonSrsSuggestion> suggestions,
  );
}
