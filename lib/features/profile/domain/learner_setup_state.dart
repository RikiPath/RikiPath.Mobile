import 'package:flutter/foundation.dart';

@immutable
class LearnerSetupState {
  const LearnerSetupState({
    required this.onboardingCompleted,
    required this.hasConfirmedGoal,
    this.certificateTypeId,
    this.certificateTypeCode,
    this.targetJlptLevelId,
    this.targetJlptLevelName,
    this.startingJlptLevelId,
    this.startingJlptLevelName,
    required this.dailyStudyMinutes,
    this.dailyStudyMinutesMin,
    this.dailyStudyMinutesMax,
    this.targetExamDate,
    required this.hasValidExamDate,
    required this.learningGoalVersion,
    required this.placementStatus,
    required this.placementDecision,
    required this.hasActivePlacementAttempt,
    this.activePlacementAttemptId,
    required this.hasPendingPlacementSubmission,
    this.pendingSubmissionAttemptId,
    required this.hasValidCompletedPlacement,
    this.latestValidPlacementAttemptId,
    this.latestPlacementScorePercent,
    this.assessedJlptLevelId,
    this.assessedJlptLevelName,
    this.latestPlacementAssessmentLevelId,
    this.latestPlacementAssessmentLevelName,
    required this.latestPlacementIsComprehensive,
    required this.placementCompatibilityStatus,
    this.placementCompatibilityReason,
    required this.isPlacementExplicitlySkipped,
    required this.placementQuotaInitialized,
    required this.placementAttemptLimit,
    required this.placementAttemptsStarted,
    required this.placementAttemptsRemaining,
    required this.placementCanStart,
    this.placementCannotStartReason,
    required this.standardRoadmapEligible,
    required this.aiRoadmapEligible,
    required this.hasInitializedRoadmap,
    required this.aiRoadmapState,
    required this.hasActiveAiRoadmap,
    required this.activeAiRoadmapMatchesGoal,
    this.activeAiRoadmapId,
    this.activeAiRoadmapTargetLevelId,
    required this.hasDraftAiRoadmapPreview,
    this.draftAiRoadmapPreviewId,
    required this.activeRoadmapType,
    required this.hasAnyValidRoadmap,
    required this.setupStage,
    required this.nextAction,
    this.blockingErrorCode,
    required this.hasValidRoadmapProgress,
    required this.roadmapCompletedLessons,
    required this.roadmapTotalLessons,
    required this.roadmapCompletionPercent,
  });

  final bool onboardingCompleted;
  final bool hasConfirmedGoal;
  final int? certificateTypeId;
  final String? certificateTypeCode;
  final int? targetJlptLevelId;
  final String? targetJlptLevelName;
  final int? startingJlptLevelId;
  final String? startingJlptLevelName;
  final int dailyStudyMinutes;
  final int? dailyStudyMinutesMin;
  final int? dailyStudyMinutesMax;
  final DateTime? targetExamDate;
  final bool hasValidExamDate;
  final int learningGoalVersion;
  final String placementStatus;
  final String placementDecision;
  final bool hasActivePlacementAttempt;
  final int? activePlacementAttemptId;
  final bool hasPendingPlacementSubmission;
  final int? pendingSubmissionAttemptId;
  final bool hasValidCompletedPlacement;
  final int? latestValidPlacementAttemptId;
  final double? latestPlacementScorePercent;
  final int? assessedJlptLevelId;
  final String? assessedJlptLevelName;
  final int? latestPlacementAssessmentLevelId;
  final String? latestPlacementAssessmentLevelName;
  final bool latestPlacementIsComprehensive;
  final String placementCompatibilityStatus;
  final String? placementCompatibilityReason;
  final bool isPlacementExplicitlySkipped;
  final bool placementQuotaInitialized;
  final int placementAttemptLimit;
  final int placementAttemptsStarted;
  final int placementAttemptsRemaining;
  final bool placementCanStart;
  final String? placementCannotStartReason;
  final bool standardRoadmapEligible;
  final bool aiRoadmapEligible;
  final bool hasInitializedRoadmap;
  final String aiRoadmapState;
  final bool hasActiveAiRoadmap;
  final bool activeAiRoadmapMatchesGoal;
  final int? activeAiRoadmapId;
  final int? activeAiRoadmapTargetLevelId;
  final bool hasDraftAiRoadmapPreview;
  final int? draftAiRoadmapPreviewId;
  final String activeRoadmapType;
  final bool hasAnyValidRoadmap;
  final String setupStage;
  final String nextAction;
  final String? blockingErrorCode;
  final bool hasValidRoadmapProgress;
  final int roadmapCompletedLessons;
  final int roadmapTotalLessons;
  final double roadmapCompletionPercent;
}
