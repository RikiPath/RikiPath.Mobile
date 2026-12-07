import 'package:flutter/foundation.dart';

@immutable
class RecommendedLearningPath {
  const RecommendedLearningPath({
    required this.userId,
    required this.generatedAt,
    required this.summary,
    required this.strengths,
    required this.weaknesses,
    required this.feasibility,
    required this.isExamDateRealistic,
    required this.recommendedStudyDays,
    required this.focusTopics,
    required this.dailySchedules,
    this.phases = const <LearningPathPhase>[],
    this.sectionAssessments = const <LearningPathSectionAssessment>[],
    this.studyTimeAdvice = '',
    this.estimationNote = '',
    this.dailyStudyMinutes = 0,
    this.totalStudyDays = 0,
    this.planningExamDate,
    this.isAlternativePlan = false,
    this.suggestedExamDate,
    this.pathId,
    this.version,
    this.status,
    this.startingJlptLevelId,
    this.targetJlptLevelId,
    this.baseActivePathId,
    this.previewExpiresAt,
    this.confirmedAt,
    this.horizon,
    this.planDurationDays,
    this.targetExamDate,
    this.daysUntilExam,
    this.hasTargetExamDate,
  });

  final int userId;
  final DateTime generatedAt;
  final String summary;
  final List<String> strengths;
  final List<String> weaknesses;
  final String feasibility;
  final bool? isExamDateRealistic;
  final int recommendedStudyDays;
  final List<LearningPathPhase> phases;
  final List<LearningPathSectionAssessment> sectionAssessments;
  final String studyTimeAdvice;
  final String estimationNote;
  final int dailyStudyMinutes;
  final int totalStudyDays;
  final DateTime? planningExamDate;
  final bool isAlternativePlan;
  final DateTime? suggestedExamDate;
  final int? pathId;
  final int? version;
  final LearningPathStatus? status;
  final int? startingJlptLevelId;
  final int? targetJlptLevelId;
  final int? baseActivePathId;
  final DateTime? previewExpiresAt;
  final DateTime? confirmedAt;
  final String? horizon;
  final int? planDurationDays;
  final DateTime? targetExamDate;
  final int? daysUntilExam;
  final bool? hasTargetExamDate;
  final List<String> focusTopics;
  final List<RecommendedLearningDay> dailySchedules;

  List<RecommendedLesson> get orderedLessons => dailySchedules
      .expand((schedule) => schedule.lessons)
      .toList(growable: false);

  RecommendedLesson? recommendationAfter(int lessonId) {
    final lessons = orderedLessons;
    final currentIndex = lessons.indexWhere(
      (item) => item.lessonId == lessonId,
    );
    if (currentIndex >= 0 && currentIndex + 1 < lessons.length) {
      final next = lessons[currentIndex + 1];
      final nextDay = dailySchedules
          .where(
            (day) => day.lessons.any((item) => item.lessonId == next.lessonId),
          )
          .firstOrNull;
      if (nextDay?.canStart == false &&
          nextDay?.isStarted != true &&
          nextDay?.isCompleted != true) {
        return null;
      }
      return next;
    }
    return null;
  }
}

@immutable
class LearningPathPhase {
  const LearningPathPhase({
    required this.title,
    required this.focus,
    required this.startDay,
    required this.endDay,
    this.startDate,
    this.endDate,
  });

  final String title;
  final String focus;
  final int startDay;
  final int endDay;
  final DateTime? startDate;
  final DateTime? endDate;
}

@immutable
class LearningPathSectionAssessment {
  const LearningPathSectionAssessment({
    required this.sectionTitle,
    required this.skill,
    required this.skillCode,
    this.estimatedLevelCode,
    this.hasData = false,
    this.scorePercent,
    this.correctCount = 0,
    this.totalCount = 0,
    this.recommendation = '',
  });

  final String sectionTitle;
  final String skill;
  final String skillCode;
  final String? estimatedLevelCode;
  final bool hasData;
  final double? scorePercent;
  final int correctCount;
  final int totalCount;
  final String recommendation;
}

@immutable
class LearningPathGenerationStatus {
  const LearningPathGenerationStatus({
    required this.state,
    this.kind,
    this.stage,
    this.completedBatches,
    this.totalBatches,
    this.planDurationDays,
    this.continuesWhenClientLeaves = false,
    this.pathId,
    this.errorCode,
    this.errorMessage,
    this.creditsPreserved,
  });

  final String state;
  final String? kind;
  final String? stage;
  final int? completedBatches;
  final int? totalBatches;
  final int? planDurationDays;
  final bool continuesWhenClientLeaves;
  final int? pathId;
  final String? errorCode;
  final String? errorMessage;
  final bool? creditsPreserved;

  bool get isRunning => state == 'running';
  bool get isSucceeded => state == 'succeeded';
  bool get isFailed => state == 'failed';
}

enum LearningPathStatus { draft, active, superseded, cancelled }

@immutable
class RecommendedLearningDay {
  const RecommendedLearningDay({
    required this.day,
    required this.title,
    required this.focus,
    required this.lessons,
    this.date,
    this.coreStudyMinutes = 0,
    this.skills = const <String>[],
    this.canStart,
    this.isStarted,
    this.isCompleted,
    this.startedAt,
    this.completedAt,
  });

  final int day;
  final String title;
  final String focus;
  final List<RecommendedLesson> lessons;
  final DateTime? date;
  final int coreStudyMinutes;
  final List<String> skills;
  final bool? canStart;
  final bool? isStarted;
  final bool? isCompleted;
  final DateTime? startedAt;
  final DateTime? completedAt;
}

@immutable
class RecommendedLesson {
  const RecommendedLesson({required this.lessonId, required this.title});

  final int lessonId;
  final String title;
  String get routeId => '$lessonId';
}
