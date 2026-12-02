import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_attempt_status.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

@immutable
class PlacementAttemptAllowance {
  const PlacementAttemptAllowance({
    required this.limit,
    required this.started,
    required this.remaining,
    this.pendingSubmissionAttemptId,
  });

  final int limit;
  final int started;
  final int remaining;
  final int? pendingSubmissionAttemptId;
}

@immutable
class PlacementScopeAttempt {
  const PlacementScopeAttempt({
    required this.attemptId,
    required this.attemptNumber,
    this.submittedAt,
    this.scorePercent,
  });

  final int attemptId;
  final int attemptNumber;
  final DateTime? submittedAt;
  final double? scorePercent;
}

@immutable
class PlacementAnswersSaved {
  const PlacementAnswersSaved({
    required this.attemptId,
    required this.savedAt,
    required this.savedQuestionCount,
  });

  final int attemptId;
  final DateTime savedAt;
  final int savedQuestionCount;
}

@immutable
class PlacementTestStatus {
  const PlacementTestStatus({
    required this.hasCompletedPlacementTest,
    this.attemptType = 'placement',
    this.hasActiveAttempt = false,
    this.activeAttemptId,
    this.activeAttemptExpiresAt,
    this.latestCompletedAttemptId,
    this.latestSubmittedAt,
    this.latestScorePercent,
    this.assessedJlptLevelId,
    this.assessedJlptLevelName,
    this.recommendedTargetJlptLevelId,
    this.recommendedTargetJlptLevelName,
    this.targetJlptLevelId,
    this.targetJlptLevelName,
    this.dailyStudyMinutes = 0,
    this.targetExamDate,
    this.isReadyForLearningPath = false,
    this.placementDecision = PlacementDecision.notTaken,
    this.attemptAllowance,
    this.quotaInitialized = false,
    this.completedAttempts = const <PlacementScopeAttempt>[],
    this.canStartNewAttempt = true,
    this.cannotStartReason,
    this.assessmentMode = 'TARGETED',
    this.isGoalConfirmed = false,
    this.latestAssessmentLevelId,
    this.latestAssessmentLevelName,
    this.latestAssessmentIsComprehensive = false,
    this.placementCompatibilityStatus = 'NONE',
    this.placementCompatibilityReason,
    this.availableAssessmentLevelIds = const <int>[],
    this.plannedAssessmentLevelCodes = const <String>[],
    this.plannedSkillCodes = const <String>[],
  });

  final String attemptType;
  final bool hasActiveAttempt;
  final int? activeAttemptId;
  final DateTime? activeAttemptExpiresAt;
  final bool hasCompletedPlacementTest;
  final int? latestCompletedAttemptId;
  int? get latestAttemptId => latestCompletedAttemptId;
  final DateTime? latestSubmittedAt;
  final double? latestScorePercent;
  final int? assessedJlptLevelId;
  final String? assessedJlptLevelName;
  final int? recommendedTargetJlptLevelId;
  final String? recommendedTargetJlptLevelName;
  final int? targetJlptLevelId;
  final String? targetJlptLevelName;
  final int dailyStudyMinutes;
  final DateTime? targetExamDate;
  final bool isReadyForLearningPath;
  final PlacementDecision placementDecision;
  final PlacementAttemptAllowance? attemptAllowance;
  final bool quotaInitialized;
  final List<PlacementScopeAttempt> completedAttempts;
  final bool canStartNewAttempt;
  final String? cannotStartReason;
  final String assessmentMode;
  final bool isGoalConfirmed;
  final int? latestAssessmentLevelId;
  final String? latestAssessmentLevelName;
  final bool latestAssessmentIsComprehensive;
  final String placementCompatibilityStatus;
  final String? placementCompatibilityReason;
  final List<int> availableAssessmentLevelIds;
  final List<String> plannedAssessmentLevelCodes;
  final List<String> plannedSkillCodes;

  PlacementTestStatus copyWith({
    bool? hasActiveAttempt,
    int? activeAttemptId,
    DateTime? activeAttemptExpiresAt,
    bool? hasCompletedPlacementTest,
    int? latestCompletedAttemptId,
    DateTime? latestSubmittedAt,
    double? latestScorePercent,
    int? assessedJlptLevelId,
    String? assessedJlptLevelName,
    int? recommendedTargetJlptLevelId,
    String? recommendedTargetJlptLevelName,
    int? targetJlptLevelId,
    String? targetJlptLevelName,
    int? dailyStudyMinutes,
    DateTime? targetExamDate,
    bool? isReadyForLearningPath,
    PlacementDecision? placementDecision,
    PlacementAttemptAllowance? attemptAllowance,
    bool? quotaInitialized,
    List<PlacementScopeAttempt>? completedAttempts,
    bool? canStartNewAttempt,
    String? cannotStartReason,
    String? assessmentMode,
    bool? isGoalConfirmed,
    int? latestAssessmentLevelId,
    String? latestAssessmentLevelName,
    bool? latestAssessmentIsComprehensive,
    String? placementCompatibilityStatus,
    String? placementCompatibilityReason,
    List<int>? availableAssessmentLevelIds,
    List<String>? plannedAssessmentLevelCodes,
    List<String>? plannedSkillCodes,
    bool clearActiveAttempt = false,
  }) {
    return PlacementTestStatus(
      attemptType: attemptType,
      hasActiveAttempt: hasActiveAttempt ?? this.hasActiveAttempt,
      activeAttemptId: clearActiveAttempt
          ? null
          : activeAttemptId ?? this.activeAttemptId,
      activeAttemptExpiresAt: clearActiveAttempt
          ? null
          : activeAttemptExpiresAt ?? this.activeAttemptExpiresAt,
      hasCompletedPlacementTest:
          hasCompletedPlacementTest ?? this.hasCompletedPlacementTest,
      latestCompletedAttemptId:
          latestCompletedAttemptId ?? this.latestCompletedAttemptId,
      latestSubmittedAt: latestSubmittedAt ?? this.latestSubmittedAt,
      latestScorePercent: latestScorePercent ?? this.latestScorePercent,
      assessedJlptLevelId: assessedJlptLevelId ?? this.assessedJlptLevelId,
      assessedJlptLevelName:
          assessedJlptLevelName ?? this.assessedJlptLevelName,
      recommendedTargetJlptLevelId:
          recommendedTargetJlptLevelId ?? this.recommendedTargetJlptLevelId,
      recommendedTargetJlptLevelName:
          recommendedTargetJlptLevelName ?? this.recommendedTargetJlptLevelName,
      targetJlptLevelId: targetJlptLevelId ?? this.targetJlptLevelId,
      targetJlptLevelName: targetJlptLevelName ?? this.targetJlptLevelName,
      dailyStudyMinutes: dailyStudyMinutes ?? this.dailyStudyMinutes,
      targetExamDate: targetExamDate ?? this.targetExamDate,
      isReadyForLearningPath:
          isReadyForLearningPath ?? this.isReadyForLearningPath,
      placementDecision: placementDecision ?? this.placementDecision,
      attemptAllowance: attemptAllowance ?? this.attemptAllowance,
      quotaInitialized: quotaInitialized ?? this.quotaInitialized,
      completedAttempts: completedAttempts ?? this.completedAttempts,
      canStartNewAttempt: canStartNewAttempt ?? this.canStartNewAttempt,
      cannotStartReason: cannotStartReason ?? this.cannotStartReason,
      assessmentMode: assessmentMode ?? this.assessmentMode,
      isGoalConfirmed: isGoalConfirmed ?? this.isGoalConfirmed,
      latestAssessmentLevelId:
          latestAssessmentLevelId ?? this.latestAssessmentLevelId,
      latestAssessmentLevelName:
          latestAssessmentLevelName ?? this.latestAssessmentLevelName,
      latestAssessmentIsComprehensive:
          latestAssessmentIsComprehensive ??
          this.latestAssessmentIsComprehensive,
      placementCompatibilityStatus:
          placementCompatibilityStatus ?? this.placementCompatibilityStatus,
      placementCompatibilityReason:
          placementCompatibilityReason ?? this.placementCompatibilityReason,
      availableAssessmentLevelIds:
          availableAssessmentLevelIds ?? this.availableAssessmentLevelIds,
      plannedAssessmentLevelCodes:
          plannedAssessmentLevelCodes ?? this.plannedAssessmentLevelCodes,
      plannedSkillCodes: plannedSkillCodes ?? this.plannedSkillCodes,
    );
  }
}

@immutable
class PlacementTestOption {
  const PlacementTestOption({
    required this.id,
    required this.content,
    required this.order,
  });

  final int id;
  final String content;
  final int order;
}

@immutable
class PlacementTestQuestion {
  const PlacementTestQuestion({
    required this.id,
    required this.mockTestId,
    required this.mockTestSectionId,
    required this.sectionTitle,
    required this.sectionOrder,
    required this.jlptLevelId,
    required this.jlptLevelName,
    required this.order,
    required this.content,
    this.audioUrl,
    this.imageUrl,
    this.selectedOptionId,
    this.questionType = 'SingleChoice',
    required this.options,
  });

  final int id;
  final int mockTestId;
  final int mockTestSectionId;
  final String sectionTitle;
  final int sectionOrder;
  final int jlptLevelId;
  final String jlptLevelName;
  final int order;
  final String content;
  final String? audioUrl;
  final String? imageUrl;
  final int? selectedOptionId;
  final String questionType;
  final List<PlacementTestOption> options;
}

@immutable
class PlacementTestAttempt {
  const PlacementTestAttempt({
    required this.id,
    required this.startedAt,
    required this.timeLimitMinutes,
    required this.totalQuestions,
    required this.questions,
    this.attemptType = 'placement',
    this.status = 'inProgress',
    this.isResumed = false,
    this.expiresAt,
    this.serverNow,
    this.serverElapsedAtSync = Duration.zero,
    this.answers = const <int, int>{},
    this.currentQuestionIndex = 0,
  });

  final int id;
  final String attemptType;
  final String status;
  final bool isResumed;
  final DateTime startedAt;
  final DateTime? expiresAt;
  final DateTime? serverNow;
  final Duration serverElapsedAtSync;
  final int timeLimitMinutes;
  final int totalQuestions;
  final List<PlacementTestQuestion> questions;
  final Map<int, int> answers;
  final int currentQuestionIndex;

  DateTime get deadline =>
      (expiresAt ?? startedAt.add(Duration(minutes: timeLimitMinutes))).toUtc();

  Duration remainingAtElapsed(Duration elapsed) {
    final serverElapsed = elapsed - serverElapsedAtSync;
    final remaining =
        deadline.difference((serverNow ?? startedAt).toUtc()) - serverElapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  PlacementTestAttempt copyWith({
    Map<int, int>? answers,
    int? currentQuestionIndex,
    Duration? serverElapsedAtSync,
  }) {
    return PlacementTestAttempt(
      id: id,
      attemptType: attemptType,
      status: status,
      isResumed: isResumed,
      startedAt: startedAt,
      expiresAt: expiresAt,
      serverNow: serverNow,
      serverElapsedAtSync: serverElapsedAtSync ?? this.serverElapsedAtSync,
      timeLimitMinutes: timeLimitMinutes,
      totalQuestions: totalQuestions,
      questions: questions,
      answers: answers ?? this.answers,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
    );
  }
}

@immutable
class PlacementTestAnswerSubmission {
  const PlacementTestAnswerSubmission({
    required this.questionId,
    required this.selectedOptionId,
  });

  final int questionId;
  final int? selectedOptionId;
}

@immutable
class PlacementLevelBreakdown {
  const PlacementLevelBreakdown({
    required this.jlptLevelId,
    required this.jlptLevelName,
    required this.correctCount,
    required this.totalCount,
    required this.scorePercent,
  });

  final int jlptLevelId;
  final String jlptLevelName;
  final int correctCount;
  final int totalCount;
  final double scorePercent;
}

@immutable
class PlacementSectionResult {
  const PlacementSectionResult({
    required this.mockTestSectionId,
    required this.sectionTitle,
    required this.languageSkillName,
    required this.correctCount,
    required this.totalCount,
    required this.score,
  });

  final int mockTestSectionId;
  final String sectionTitle;
  final String languageSkillName;
  final int correctCount;
  final int totalCount;
  final double score;
}

@immutable
class PlacementSkillLevelBreakdown {
  const PlacementSkillLevelBreakdown({
    required this.levelCode,
    required this.correctCount,
    required this.totalCount,
    this.scorePercent,
    this.meetsPlanningThreshold = false,
  });

  final String levelCode;
  final int correctCount;
  final int totalCount;
  final double? scorePercent;
  final bool meetsPlanningThreshold;
}

@immutable
class PlacementSkillAssessment {
  const PlacementSkillAssessment({
    required this.skillCode,
    required this.skillName,
    required this.correctCount,
    required this.totalCount,
    this.scorePercent,
    this.estimatedLevelCode,
    this.recommendedStudyLevelCode,
    this.targetLevelCode,
    this.priority = 'medium',
    this.comment = '',
    this.recommendation = '',
    this.hasSufficientEvidence = true,
    this.hasData = true,
    this.levelBreakdowns = const <PlacementSkillLevelBreakdown>[],
  });

  final String skillCode;
  final String skillName;
  final int correctCount;
  final int totalCount;
  final double? scorePercent;
  final String? estimatedLevelCode;
  final String? recommendedStudyLevelCode;
  final String? targetLevelCode;
  final String priority;
  final String comment;
  final String recommendation;
  final bool hasSufficientEvidence;
  final bool hasData;
  final List<PlacementSkillLevelBreakdown> levelBreakdowns;
}

@immutable
class PlacementTestResult {
  const PlacementTestResult({
    required this.attemptId,
    required this.status,
    required this.startedAt,
    required this.submittedAt,
    required this.totalScore,
    required this.correctCount,
    required this.totalQuestions,
    required this.assessedJlptLevelId,
    required this.assessedJlptLevelName,
    required this.recommendedTargetJlptLevelId,
    required this.recommendedTargetJlptLevelName,
    required this.wrongQuestionIds,
    required this.levelBreakdowns,
    required this.sections,
    this.attemptType = 'placement',
    this.durationSeconds = 0,
    this.assessmentTargetLevelId,
    this.isComprehensiveAssessment = false,
    this.isShortenedAssessment = false,
    this.screeningLevelName,
    this.assessmentMessage,
    this.nextActions = const <String>[],
    this.evaluatedQuestionCount,
    this.evaluatedCorrectCount,
    this.evaluatedBlankCount,
    this.unevaluatedQuestionCount,
    this.skillAssessments = const <PlacementSkillAssessment>[],
  });

  final int attemptId;
  final String attemptType;
  final MockTestAttemptStatus status;
  final DateTime startedAt;
  final DateTime? submittedAt;
  final double totalScore;
  final int correctCount;
  final int totalQuestions;
  final int assessedJlptLevelId;
  final String assessedJlptLevelName;
  final int recommendedTargetJlptLevelId;
  final String recommendedTargetJlptLevelName;
  final List<int> wrongQuestionIds;
  final List<PlacementLevelBreakdown> levelBreakdowns;
  final List<PlacementSectionResult> sections;
  final int durationSeconds;
  final int? assessmentTargetLevelId;
  final bool isComprehensiveAssessment;
  final bool isShortenedAssessment;
  final String? screeningLevelName;
  final String? assessmentMessage;
  final List<String> nextActions;
  final int? evaluatedQuestionCount;
  final int? evaluatedCorrectCount;
  final int? evaluatedBlankCount;
  final int? unevaluatedQuestionCount;
  final List<PlacementSkillAssessment> skillAssessments;

  bool get canRetakeFromResult => nextActions.contains('RETAKE_TARGET_ASSESSMENT');
}
