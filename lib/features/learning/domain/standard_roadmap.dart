import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

@immutable
class AdaptiveSkillProfileItem {
  const AdaptiveSkillProfileItem({
    required this.skillCode,
    required this.skillLabel,
    required this.proficiencyStatus,
    this.proficiencyPercent,
    this.confidence = 'low',
    this.priority = 'needs_assessment',
    this.evidenceCount = 0,
    this.weightedQuestionCount = 0,
    this.summary = '',
  });

  final String skillCode;
  final String skillLabel;
  final String proficiencyStatus;
  final double? proficiencyPercent;
  final String confidence;
  final String priority;
  final int evidenceCount;
  final double weightedQuestionCount;
  final String summary;

  bool get isNotYetAssessed =>
      proficiencyStatus.toUpperCase() == 'NOT_YET_ASSESSED' ||
      proficiencyPercent == null;
}

@immutable
class RoadmapCheckpoint {
  const RoadmapCheckpoint({
    required this.exerciseId,
    required this.title,
    this.description,
    required this.scope,
    required this.skillCode,
    required this.questionCount,
    this.passingScorePercent = 70,
    required this.isUnlocked,
    required this.isPassed,
    this.isCompleted = false,
    this.needsReview = false,
    this.bestScorePercent,
    this.attemptCount = 0,
    required this.status,
    this.lockReason,
  });

  final int exerciseId;
  final String title;
  final String? description;
  final String scope;
  final String skillCode;
  final int questionCount;
  final double passingScorePercent;
  final bool isUnlocked;
  final bool isPassed;
  final bool isCompleted;
  final bool needsReview;
  final double? bestScorePercent;
  final int attemptCount;
  final String status;
  final String? lockReason;
}

@immutable
class StandardRoadmapStage {
  const StandardRoadmapStage({
    required this.stageId,
    this.stageCode,
    required this.title,
    this.description,
    this.learningObjectives,
    required this.levelCode,
    this.isBridgeStage = false,
    required this.sortOrder,
    required this.status,
    this.needsReview = false,
    required this.totalLessons,
    required this.completedLessons,
    this.estimatedMinutesTotal = 0,
    required this.lessons,
    this.groupQuiz,
    this.stageAssessment,
  });

  final int stageId;
  final String? stageCode;
  final String title;
  final String? description;
  final String? learningObjectives;
  final String levelCode;
  final bool isBridgeStage;
  final int sortOrder;
  final String status;
  final bool needsReview;
  final int totalLessons;
  final int completedLessons;
  final int estimatedMinutesTotal;
  final List<StandardRoadmapLesson> lessons;
  final RoadmapCheckpoint? groupQuiz;
  final RoadmapCheckpoint? stageAssessment;
}

@immutable
class StandardRoadmap {
  const StandardRoadmap({
    required this.currentStudyLevelId,
    required this.currentStudyLevelName,
    required this.targetJlptLevelId,
    required this.targetJlptLevelName,
    required this.learningMode,
    required this.totalLessons,
    required this.completedLessons,
    required this.nextLessonId,
    required this.lessons,
    this.hasPlacementEvidence = false,
    this.placementDecision = 'NOT_TAKEN',
    this.dailyStudyMinutes = 30,
    this.srsDueTodayCount = 0,
    this.daysSinceLastStudy = 0,
    this.workloadAdvice,
    this.adaptiveNotice,
    this.nextRecommendationReason,
    this.nextActionType,
    this.nextCheckpointExerciseId,
    this.skillProfile = const <AdaptiveSkillProfileItem>[],
    this.stages = const <StandardRoadmapStage>[],
  });

  final int currentStudyLevelId;
  final String currentStudyLevelName;
  final int? targetJlptLevelId;
  final String? targetJlptLevelName;
  final LearningMode learningMode;
  final int totalLessons;
  final int completedLessons;
  final int? nextLessonId;
  final List<StandardRoadmapLesson> lessons;
  final bool hasPlacementEvidence;
  final String placementDecision;
  final int dailyStudyMinutes;
  final int srsDueTodayCount;
  final int daysSinceLastStudy;
  final String? workloadAdvice;
  final String? adaptiveNotice;
  final String? nextRecommendationReason;
  final String? nextActionType;
  final int? nextCheckpointExerciseId;
  final List<AdaptiveSkillProfileItem> skillProfile;
  final List<StandardRoadmapStage> stages;
}

@immutable
class StandardRoadmapLesson {
  const StandardRoadmapLesson({
    required this.lessonId,
    required this.title,
    required this.sortOrder,
    required this.progressPercent,
    required this.isCompleted,
    this.isStudied = false,
    this.skillCode,
    this.languageSkillName,
    this.levelCode,
    this.topicTitle,
    this.description,
    this.learningObjectives,
    this.hasPracticeExercise = false,
    this.practicePassed = false,
    this.needsReview = false,
    this.isLocked = false,
    this.estimatedMinutes = 15,
    this.completionState = 'NotStarted',
    this.isRecommendedNext = false,
    this.isRemediation = false,
    this.recommendationReason,
    this.bestPracticeScore,
    this.vocabularyCount = 0,
    this.kanjiCount = 0,
    this.grammarCount = 0,
    this.quickCheckExerciseId,
    this.quickCheckQuestionCount = 0,
    this.quickCheckPassingScorePercent,
  });

  final int lessonId;
  final String title;
  final int sortOrder;
  final int progressPercent;
  final bool isCompleted;
  final bool isStudied;
  final String? skillCode;
  final String? languageSkillName;
  final String? levelCode;
  final String? topicTitle;
  final String? description;
  final String? learningObjectives;
  final bool hasPracticeExercise;
  final bool practicePassed;
  final bool needsReview;
  final bool isLocked;
  final int estimatedMinutes;
  final String completionState;
  final bool isRecommendedNext;
  final bool isRemediation;
  final String? recommendationReason;
  final double? bestPracticeScore;
  final int vocabularyCount;
  final int kanjiCount;
  final int grammarCount;
  final int? quickCheckExerciseId;
  final int quickCheckQuestionCount;
  final double? quickCheckPassingScorePercent;
}
