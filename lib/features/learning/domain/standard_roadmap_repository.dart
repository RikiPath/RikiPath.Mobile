import 'package:rikipath_mobile/features/learning/domain/lesson.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';

abstract interface class StandardRoadmapRepository {
  Future<StandardRoadmap> load();
}

abstract interface class AdaptiveRoadmapRepository {
  Future<StandardRoadmap> loadAdaptive();

  Future<StandardRoadmap> activate();

  Future<Lesson> loadAssessmentLesson(int lessonId);

  Future<LessonProgress> completeAssessmentLesson(int lessonId);
}
