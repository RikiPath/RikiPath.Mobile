import 'package:rikipath_mobile/features/mock_test/domain/mock_test_attempt_status.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_dtos.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

abstract final class PlacementTestMapper {
  static PlacementTestStatus status(PlacementTestStatusDto dto) {
    _requirePlacementType(dto.attemptType);
    final allowance = dto.attemptAllowance;
    return PlacementTestStatus(
      attemptType: dto.attemptType,
      hasActiveAttempt: dto.hasActiveAttempt,
      activeAttemptId: dto.activeAttemptId,
      activeAttemptExpiresAt: dto.activeAttemptExpiresAt,
      hasCompletedPlacementTest: dto.hasCompletedPlacementTest,
      latestCompletedAttemptId: dto.latestCompletedAttemptId,
      latestSubmittedAt: dto.latestSubmittedAt,
      latestScorePercent: dto.latestScorePercent,
      assessedJlptLevelId: dto.assessedJlptLevelId,
      assessedJlptLevelName: dto.assessedJlptLevelName,
      recommendedTargetJlptLevelId: dto.recommendedTargetJlptLevelId,
      recommendedTargetJlptLevelName: dto.recommendedTargetJlptLevelName,
      targetJlptLevelId: dto.targetJlptLevelId,
      targetJlptLevelName: dto.targetJlptLevelName,
      dailyStudyMinutes: dto.dailyStudyMinutes,
      targetExamDate: dto.targetExamDate,
      isReadyForLearningPath: dto.isReadyForLearningPath,
      placementDecision: switch (dto.placementDecision.toUpperCase()) {
        'SKIPPED' => PlacementDecision.skipped,
        'COMPLETED' => PlacementDecision.completed,
        _ => PlacementDecision.notTaken,
      },
      attemptAllowance: allowance == null
          ? null
          : PlacementAttemptAllowance(
              limit: allowance.limit,
              started: allowance.started,
              remaining: allowance.remaining,
              pendingSubmissionAttemptId: allowance.pendingSubmissionAttemptId,
            ),
      quotaInitialized: dto.quotaInitialized,
      completedAttempts: dto.completedAttempts
          .map(
            (item) => PlacementScopeAttempt(
              attemptId: item.attemptId,
              attemptNumber: item.attemptNumber,
              submittedAt: item.submittedAt,
              scorePercent: item.scorePercent,
            ),
          )
          .toList(growable: false),
      canStartNewAttempt: dto.canStartNewAttempt,
      cannotStartReason: dto.cannotStartReason,
      assessmentMode: dto.assessmentMode,
      isGoalConfirmed: dto.isGoalConfirmed,
      latestAssessmentLevelId: dto.latestAssessmentLevelId,
      latestAssessmentLevelName: dto.latestAssessmentLevelName,
      latestAssessmentIsComprehensive: dto.latestAssessmentIsComprehensive,
      placementCompatibilityStatus: dto.placementCompatibilityStatus,
      placementCompatibilityReason: dto.placementCompatibilityReason,
      availableAssessmentLevelIds: dto.availableAssessmentLevelIds,
      plannedAssessmentLevelCodes: dto.plannedAssessmentLevelCodes,
      plannedSkillCodes: dto.plannedSkillCodes,
    );
  }

  static PlacementAnswersSaved answersSaved(PlacementAnswersSavedDto dto) {
    return PlacementAnswersSaved(
      attemptId: dto.attemptId,
      savedAt: dto.savedAt,
      savedQuestionCount: dto.savedQuestionCount,
    );
  }

  static PlacementTestAttempt attempt(StartPlacementTestDto dto) {
    _requirePlacementType(dto.attemptType);
    if (dto.status != 'inProgress') {
      throw FormatException(
        'Unsupported active Placement Test status: ${dto.status}',
      );
    }
    final questions = dto.questions
        .map(
          (q) => PlacementTestQuestion(
            id: q.questionId,
            mockTestId: q.mockTestId,
            mockTestSectionId: q.mockTestSectionId,
            sectionTitle: q.sectionTitle,
            sectionOrder: q.sectionOrder,
            jlptLevelId: q.jlptLevelId,
            jlptLevelName: q.jlptLevelName,
            order: q.order,
            content: q.content,
            audioUrl: q.audioUrl,
            imageUrl: q.imageUrl,
            selectedOptionId: q.selectedOptionId,
            questionType: q.questionType,
            options: q.options
                .map(
                  (o) => PlacementTestOption(
                    id: o.optionId,
                    content: o.content,
                    order: o.order,
                  ),
                )
                .toList(growable: false),
          ),
        )
        .toList(growable: false);
    final serverAnswers = <int, int>{};
    for (final question in questions) {
      final selectedId = question.selectedOptionId;
      if (selectedId != null &&
          question.options.any((option) => option.id == selectedId)) {
        serverAnswers[question.id] = selectedId;
      }
    }
    return PlacementTestAttempt(
      id: dto.attemptId,
      attemptType: dto.attemptType,
      status: dto.status,
      isResumed: dto.isResumed,
      startedAt: dto.startedAt,
      expiresAt: dto.expiresAt,
      serverNow: dto.serverNow,
      timeLimitMinutes: dto.timeLimitMinutes,
      totalQuestions: dto.totalQuestions,
      questions: questions,
      answers: serverAnswers,
    );
  }

  static PlacementTestResult result(PlacementTestResultDto dto) {
    _requirePlacementType(dto.attemptType);
    final status = MockTestAttemptStatus.fromApiValue(dto.status);
    if (status == null) {
      throw FormatException('Unsupported Placement Test status: ${dto.status}');
    }
    return PlacementTestResult(
      attemptId: dto.attemptId,
      attemptType: dto.attemptType,
      status: status,
      startedAt: dto.startedAt,
      submittedAt: dto.submittedAt,
      totalScore: dto.totalScore,
      correctCount: dto.correctCount,
      totalQuestions: dto.totalQuestions,
      assessedJlptLevelId: dto.assessedJlptLevelId,
      assessedJlptLevelName: dto.assessedJlptLevelName,
      recommendedTargetJlptLevelId: dto.recommendedTargetJlptLevelId,
      recommendedTargetJlptLevelName: dto.recommendedTargetJlptLevelName,
      wrongQuestionIds: dto.wrongQuestionIds,
      levelBreakdowns: dto.levelBreakdowns
          .map(
            (item) => PlacementLevelBreakdown(
              jlptLevelId: item.jlptLevelId,
              jlptLevelName: item.jlptLevelName,
              correctCount: item.correctCount,
              totalCount: item.totalCount,
              scorePercent: item.scorePercent,
            ),
          )
          .toList(growable: false),
      sections: dto.sections
          .map(
            (s) => PlacementSectionResult(
              mockTestSectionId: s.mockTestSectionId,
              sectionTitle: s.sectionTitle,
              languageSkillName: s.languageSkillName,
              correctCount: s.correctCount,
              totalCount: s.totalCount,
              score: s.score,
            ),
          )
          .toList(growable: false),
      durationSeconds: dto.durationSeconds,
      assessmentTargetLevelId: dto.assessmentTargetLevelId,
      isComprehensiveAssessment: dto.isComprehensiveAssessment,
      isShortenedAssessment: dto.isShortenedAssessment,
      screeningLevelName: dto.screeningLevelName,
      assessmentMessage: dto.assessmentMessage,
      nextActions: dto.nextActions,
      evaluatedQuestionCount: dto.evaluatedQuestionCount,
      evaluatedCorrectCount: dto.evaluatedCorrectCount,
      evaluatedBlankCount: dto.evaluatedBlankCount,
      unevaluatedQuestionCount: dto.unevaluatedQuestionCount,
      skillAssessments: dto.skillAssessments
          .map(
            (item) => PlacementSkillAssessment(
              skillCode: item.skillCode,
              skillName: item.skillName,
              correctCount: item.correctCount,
              totalCount: item.totalCount,
              scorePercent: item.scorePercent,
              estimatedLevelCode: item.estimatedLevelCode,
              recommendedStudyLevelCode: item.recommendedStudyLevelCode,
              targetLevelCode: item.targetLevelCode,
              priority: item.priority,
              comment: item.comment,
              recommendation: item.recommendation,
              hasSufficientEvidence: item.hasSufficientEvidence,
              hasData: item.hasData,
              levelBreakdowns: item.levelBreakdowns
                  .map(
                    (b) => PlacementSkillLevelBreakdown(
                      levelCode: b.levelCode,
                      correctCount: b.correctCount,
                      totalCount: b.totalCount,
                      scorePercent: b.scorePercent,
                      meetsPlanningThreshold: b.meetsPlanningThreshold,
                    ),
                  )
                  .toList(growable: false),
            ),
          )
          .toList(growable: false),
    );
  }

  static void _requirePlacementType(String attemptType) {
    if (attemptType != 'placement') {
      throw FormatException(
        'Unsupported Placement Test attemptType: $attemptType',
      );
    }
  }
}
