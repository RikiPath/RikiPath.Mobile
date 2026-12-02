import 'package:rikipath_mobile/features/cohorts/domain/cohort_workspace_v2.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';

abstract final class CohortWorkspaceV2Json {
  static Map<String, Object?> _asMap(Object? raw) {
    if (raw is Map<String, Object?>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return const <String, Object?>{};
  }

  static List<Map<String, Object?>> _asList(Object? raw) {
    if (raw is! List) return const <Map<String, Object?>>[];
    return raw
        .whereType<Map>()
        .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
        .toList(growable: false);
  }

  static DateTime _parseDate(Object? v) =>
      DateTime.parse(v?.toString() ?? DateTime.now().toUtc().toIso8601String())
          .toLocal();

  static DateTime? _optDate(Object? v) {
    final s = v?.toString();
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s)?.toLocal();
  }

  static List<HomeworkAttachmentFile> homeworkFiles(Object? raw) {
    return _asList(raw)
        .map(
          (f) => HomeworkAttachmentFile(
            key: f['key']?.toString() ?? '',
            fileName: f['fileName']?.toString() ?? '',
            contentType: f['contentType']?.toString() ?? 'application/octet-stream',
            sizeBytes: (f['sizeBytes'] as num?)?.toInt() ?? 0,
            kind: f['kind']?.toString(),
          ),
        )
        .where((f) => f.key.isNotEmpty)
        .toList(growable: false);
  }

  static CohortHomeworkAssignment homeworkItem(Map<String, Object?> j) {
    final subMap = j['submission'] is Map ? _asMap(j['submission']) : null;
    final gradeMap =
        j['publishedGrade'] is Map ? _asMap(j['publishedGrade']) : null;
    return CohortHomeworkAssignment(
      id: (j['id'] as num?)?.toInt() ?? 0,
      title: j['title']?.toString() ?? '',
      instructions: j['instructions']?.toString(),
      assignedAt: _optDate(j['assignedAt']),
      dueAt: _optDate(j['dueAt']),
      status: j['status']?.toString() ?? 'Assigned',
      assignmentScope: j['assignmentScope']?.toString() ?? 'CohortCommon',
      cohortId: (j['cohortId'] as num?)?.toInt(),
      cohortName: j['cohortName']?.toString(),
      classCompleted: j['classCompleted'] as bool? ?? false,
      attachments: homeworkFiles(j['attachments']),
      submission: subMap == null
          ? null
          : CohortHomeworkSubmission(
              id: (subMap['id'] as num?)?.toInt() ?? 0,
              textContent: subMap['textContent']?.toString(),
              submittedAt: _parseDate(subMap['submittedAt']),
              revisionCount: (subMap['revisionCount'] as num?)?.toInt() ?? 1,
              lastRevisedAtUtc: _optDate(subMap['lastRevisedAtUtc']),
              hasScan: subMap['hasScan'] as bool? ?? false,
              hasAudio: subMap['hasAudio'] as bool? ?? false,
              files: homeworkFiles(subMap['files']),
            ),
      publishedGrade: gradeMap == null
          ? null
          : CohortHomeworkPublishedGrade(
              passed: gradeMap['passed'] as bool?,
              score: (gradeMap['score'] as num?)?.toDouble(),
              feedback: gradeMap['feedback']?.toString() ?? '',
              publishedAtUtc: _parseDate(gradeMap['publishedAtUtc']),
            ),
    );
  }

  static CohortLearningFeedbackItem learningFeedback(Map<String, Object?> j) {
    return CohortLearningFeedbackItem(
      id: (j['id'] as num?)?.toInt() ?? 0,
      courseId: (j['courseId'] as num?)?.toInt() ?? 0,
      cohortId: (j['cohortId'] as num?)?.toInt(),
      courseSessionId: (j['courseSessionId'] as num?)?.toInt(),
      sessionNumber: (j['sessionNumber'] as num?)?.toInt(),
      topic: j['topic']?.toString() ?? CohortFeedbackTopic.other,
      message: j['message']?.toString() ?? '',
      learnerName: j['learnerName']?.toString() ?? '',
      hasEvidence: j['hasEvidence'] as bool? ?? false,
      response: j['response']?.toString(),
      respondedAtUtc: _optDate(j['respondedAtUtc']),
      createdAtUtc: _optDate(j['createdAtUtc']),
      revision: (j['revision'] as num?)?.toInt() ?? 1,
      status: j['status']?.toString() ?? 'AwaitingResponse',
    );
  }

  static LearnerQuizCard quizCard(Map<String, Object?> j) {
    return LearnerQuizCard(
      assignmentId: (j['assignmentId'] as num?)?.toInt() ?? 0,
      quizId: (j['quizId'] as num?)?.toInt() ?? 0,
      cohortId: (j['cohortId'] as num?)?.toInt() ?? 0,
      enrollmentId: (j['enrollmentId'] as num?)?.toInt() ?? 0,
      cohortName: j['cohortName']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      levelCode: j['levelCode']?.toString() ?? '',
      skills: _asList(j['skills'])
          .map(
            (s) => LearnerQuizSkillCount(
              skillCode: s['skillCode']?.toString() ?? '',
              questionCount: (s['questionCount'] as num?)?.toInt() ?? 0,
            ),
          )
          .toList(growable: false),
      questionCount: (j['questionCount'] as num?)?.toInt() ?? 0,
      timeLimitMinutes: (j['timeLimitMinutes'] as num?)?.toInt() ?? 0,
      dueAtUtc: _parseDate(j['dueAtUtc']),
      status: j['status']?.toString() ?? 'NotStarted',
      attemptId: (j['attemptId'] as num?)?.toInt(),
      completedAtUtc: _optDate(j['completedAtUtc']),
      scorePercent: (j['scorePercent'] as num?)?.toDouble(),
      classCompleted: j['classCompleted'] as bool? ?? false,
    );
  }

  static LearnerQuizResult quizResult(Map<String, Object?> j) {
    final released = j['answersReleased'] as bool? ?? false;
    return LearnerQuizResult(
      quiz: quizCard(_asMap(j['quiz'])),
      correctCount: (j['correctCount'] as num?)?.toInt() ?? 0,
      totalCount: (j['totalCount'] as num?)?.toInt() ?? 0,
      scorePercent: (j['scorePercent'] as num?)?.toDouble() ?? 0,
      durationSeconds: (j['durationSeconds'] as num?)?.toInt() ?? 0,
      skills: _asList(j['skills'])
          .map(
            (s) => LearnerQuizSkillResult(
              skillCode: s['skillCode']?.toString() ?? '',
              correctCount: (s['correctCount'] as num?)?.toInt() ?? 0,
              totalCount: (s['totalCount'] as num?)?.toInt() ?? 0,
              scorePercent: (s['scorePercent'] as num?)?.toDouble() ?? 0,
            ),
          )
          .toList(growable: false),
      answersReleased: released,
      answersReleaseAtUtc: _optDate(j['answersReleaseAtUtc']),
      questions: _asList(j['questions'])
          .map(
            (q) => LearnerQuizQuestion(
              questionId: (q['questionId'] as num?)?.toInt() ?? 0,
              skillCode: q['skillCode']?.toString() ?? '',
              levelCode: q['levelCode']?.toString() ?? '',
              content: q['content']?.toString() ?? '',
              passageTitle: q['passageTitle']?.toString(),
              passageText: q['passageText']?.toString(),
              options: _asList(q['options'])
                  .map(
                    (o) => LearnerQuizOption(
                      optionId: (o['optionId'] as num?)?.toInt() ?? 0,
                      content: o['content']?.toString() ?? '',
                      imageUrl: o['imageUrl']?.toString(),
                      isCorrect: released ? o['isCorrect'] as bool? : null,
                    ),
                  )
                  .toList(growable: false),
              correctOptionId:
                  released ? (q['correctOptionId'] as num?)?.toInt() : null,
              selectedOptionId: (q['selectedOptionId'] as num?)?.toInt(),
              isCorrect: released ? q['isCorrect'] as bool? : null,
              explanation: released ? q['explanation']?.toString() : null,
            ),
          )
          .toList(growable: false),
    );
  }

  static CohortCompetencyProfile competency(Map<String, Object?> j) {
    final hwStats = _asMap(j['homeworkStats']);
    final inClass = _asMap(j['inClassCompetency']);
    final comparison = _asMap(j['comparison']);
    final finalRaw = j['finalAssessment'] is Map ? _asMap(j['finalAssessment']) : null;

    final skillRows = <CohortCompetencySkillItem>[];
    final compSkills = _asList(comparison['skillComparisons']);
    if (compSkills.isNotEmpty) {
      for (final s in compSkills) {
        skillRows.add(
          CohortCompetencySkillItem(
            skillCode: s['skillCode']?.toString() ?? '',
            skillLabel: s['skillLabel']?.toString() ?? '',
            baselineScorePercent: (s['baselineScorePercent'] as num?)?.toDouble(),
            averageScorePercent: (s['currentScorePercent'] as num?)?.toDouble(),
            deltaPercent: (s['deltaPercent'] as num?)?.toDouble(),
            status: s['status']?.toString(),
          ),
        );
      }
    } else {
      for (final s in _asList(j['skills'])) {
        skillRows.add(
          CohortCompetencySkillItem(
            skillCode: s['skill']?.toString() ?? '',
            skillLabel: s['skillLabel']?.toString() ?? s['skill']?.toString() ?? '',
            averageScorePercent: (s['averageScorePercent'] as num?)?.toDouble(),
            sampleCount: (s['sampleCount'] as num?)?.toInt() ?? 0,
          ),
        );
      }
    }

    List<String> stringList(Object? raw) {
      if (raw is! List) return const <String>[];
      return raw.map((e) => e.toString()).toList(growable: false);
    }

    return CohortCompetencyProfile(
      learnerId: (j['learnerId'] as num?)?.toInt() ?? 0,
      cohortId: (j['cohortId'] as num?)?.toInt(),
      enrollmentId: (j['enrollmentId'] as num?)?.toInt(),
      assessedJlptLevel: j['assessedJlptLevel']?.toString(),
      targetJlptLevel: j['targetJlptLevel']?.toString(),
      targetExamDate: _optDate(j['targetExamDate']),
      skills: skillRows,
      assignedHomeworkCount: (hwStats['assignedCount'] as num?)?.toInt() ?? 0,
      submittedHomeworkCount: (hwStats['submittedCount'] as num?)?.toInt() ?? 0,
      passedHomeworkCount: (hwStats['passedCount'] as num?)?.toInt() ?? 0,
      attendancePresentCount:
          (inClass['attendancePresentCount'] as num?)?.toInt() ?? 0,
      attendanceMarkedCount:
          (inClass['attendanceMarkedCount'] as num?)?.toInt() ?? 0,
      attendanceRatePercent:
          (inClass['attendanceRatePercent'] as num?)?.toDouble(),
      averageHomeworkScore10:
          (inClass['averageHomeworkScore10'] as num?)?.toDouble(),
      baselineOverallPercent:
          (comparison['baselineOverallPercent'] as num?)?.toDouble(),
      currentOverallPercent:
          (comparison['currentOverallPercent'] as num?)?.toDouble(),
      overallDeltaPercent:
          (comparison['overallDeltaPercent'] as num?)?.toDouble(),
      strengths: stringList(
        comparison['currentStrengths'] ?? inClass['strengths'],
      ),
      focusAreas: stringList(
        comparison['focusSkills'] ?? inClass['focusAreas'],
      ),
      recommendations: stringList(comparison['nextRecommendations']),
      finalAssessmentSummary: finalRaw == null
          ? null
          : CourseFinalAssessmentResultSummary(
              availability: finalRaw['availability']?.toString() ?? 'NotOpen',
              levelCode: finalRaw['levelCode']?.toString(),
              overallScorePercent:
                  (finalRaw['overallScorePercent'] as num?)?.toDouble(),
              correctCount: (finalRaw['correctCount'] as num?)?.toInt(),
              totalQuestions: (finalRaw['totalQuestions'] as num?)?.toInt(),
              passed: finalRaw['passed'] as bool?,
              passThresholdPercent:
                  (finalRaw['passThresholdPercent'] as num?)?.toDouble() ?? 70,
              completedAtUtc: _optDate(finalRaw['completedAtUtc']),
            ),
    );
  }

  static CourseFinalAssessmentStatus finalAssessmentStatus(
    Map<String, Object?> j,
  ) {
    List<String> stringList(Object? raw) {
      if (raw is! List) return const <String>[];
      return raw.map((e) => e.toString()).toList(growable: false);
    }

    return CourseFinalAssessmentStatus(
      enrollmentId: (j['enrollmentId'] as num?)?.toInt() ?? 0,
      cohortId: (j['cohortId'] as num?)?.toInt() ?? 0,
      cohortName: j['cohortName']?.toString() ?? '',
      levelCode: j['levelCode']?.toString(),
      isClassCompleted: j['isClassCompleted'] as bool? ?? false,
      availability: j['availability']?.toString() ?? 'NotOpen',
      canStart: j['canStart'] as bool? ?? false,
      cannotStartReason: j['cannotStartReason']?.toString(),
      attemptLimit: (j['attemptLimit'] as num?)?.toInt() ?? 1,
      attemptsUsed: (j['attemptsUsed'] as num?)?.toInt() ?? 0,
      activeAttemptId: (j['activeAttemptId'] as num?)?.toInt(),
      pendingSubmissionAttemptId:
          (j['pendingSubmissionAttemptId'] as num?)?.toInt(),
      completedAttemptId: (j['completedAttemptId'] as num?)?.toInt(),
      completedAtUtc: _optDate(j['completedAtUtc']),
      plannedLevelCodes: stringList(j['plannedLevelCodes']),
      plannedSkillCodes: stringList(j['plannedSkillCodes']),
      plannedQuestionCount: (j['plannedQuestionCount'] as num?)?.toInt() ?? 0,
      timeLimitMinutes: (j['timeLimitMinutes'] as num?)?.toInt() ?? 0,
    );
  }

  static CohortAssessmentAttemptSnapshot attemptSnapshot(
    Map<String, Object?> j,
  ) {
    return CohortAssessmentAttemptSnapshot(
      attemptId: (j['attemptId'] as num?)?.toInt() ?? 0,
      attemptType: j['attemptType']?.toString() ?? 'class_quiz',
      status: j['status']?.toString() ?? 'inProgress',
      isResumed: j['isResumed'] as bool? ?? false,
      timeLimitMinutes: (j['timeLimitMinutes'] as num?)?.toInt() ?? 0,
      totalQuestions: (j['totalQuestions'] as num?)?.toInt() ?? 0,
      expiresAt: _optDate(j['expiresAt']),
      questions: _asList(j['questions'])
          .map(
            (q) => CohortAssessmentQuestion(
              questionId: (q['questionId'] as num?)?.toInt() ?? 0,
              sectionTitle: q['sectionTitle']?.toString() ?? '',
              order: (q['order'] as num?)?.toInt() ?? 0,
              content: q['content']?.toString() ?? '',
              selectedOptionId: (q['selectedOptionId'] as num?)?.toInt(),
              options: _asList(q['options'])
                  .map(
                    (o) => CohortAssessmentOption(
                      optionId: (o['optionId'] as num?)?.toInt() ?? 0,
                      content: o['content']?.toString() ?? '',
                      order: (o['order'] as num?)?.toInt() ?? 0,
                    ),
                  )
                  .toList(growable: false),
            ),
          )
          .toList(growable: false),
    );
  }
}
