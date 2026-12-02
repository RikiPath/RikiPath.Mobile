import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';

abstract final class CohortFeedbackTopic {
  static const String method = 'Method';
  static const String pace = 'Pace';
  static const String content = 'Content';
  static const String materials = 'Materials';
  static const String homework = 'Homework';
  static const String interaction = 'Interaction';
  static const String schedule = 'Schedule';
  static const String other = 'Other';

  static const List<String> all = <String>[
    method,
    pace,
    content,
    materials,
    homework,
    interaction,
    schedule,
    other,
  ];

  static String label(String topic) => switch (topic) {
    method => 'Phương pháp giảng dạy',
    pace => 'Tốc độ giảng dạy',
    content => 'Nội dung bài học',
    materials => 'Tài liệu / giáo trình',
    homework => 'Bài tập về nhà',
    interaction => 'Tương tác lớp học',
    schedule => 'Lịch học / khung giờ',
    other => 'Góp ý khác',
    _ => topic,
  };
}

@immutable
class CohortLearningFeedbackItem {
  const CohortLearningFeedbackItem({
    required this.id,
    required this.courseId,
    this.cohortId,
    this.courseSessionId,
    this.sessionNumber,
    required this.topic,
    required this.message,
    this.learnerName = '',
    this.hasEvidence = false,
    this.response,
    this.respondedAtUtc,
    this.createdAtUtc,
    this.revision = 1,
    this.status = 'AwaitingResponse',
  });

  final int id;
  final int courseId;
  final int? cohortId;
  final int? courseSessionId;
  final int? sessionNumber;
  final String topic;
  final String message;
  final String learnerName;
  final bool hasEvidence;
  final String? response;
  final DateTime? respondedAtUtc;
  final DateTime? createdAtUtc;
  final int revision;
  final String status;

  bool get isResponded =>
      status == 'Responded' || (response ?? '').trim().isNotEmpty;
}

@immutable
class LearnerQuizSkillCount {
  const LearnerQuizSkillCount({
    required this.skillCode,
    required this.questionCount,
  });

  final String skillCode;
  final int questionCount;
}

@immutable
class LearnerQuizSkillResult {
  const LearnerQuizSkillResult({
    required this.skillCode,
    required this.correctCount,
    required this.totalCount,
    required this.scorePercent,
  });

  final String skillCode;
  final int correctCount;
  final int totalCount;
  final double scorePercent;
}

@immutable
class LearnerQuizOption {
  const LearnerQuizOption({
    required this.optionId,
    required this.content,
    this.imageUrl,
    this.isCorrect,
  });

  final int optionId;
  final String content;
  final String? imageUrl;
  final bool? isCorrect;
}

@immutable
class LearnerQuizQuestion {
  const LearnerQuizQuestion({
    required this.questionId,
    required this.skillCode,
    required this.levelCode,
    required this.content,
    this.passageTitle,
    this.passageText,
    this.options = const <LearnerQuizOption>[],
    this.correctOptionId,
    this.selectedOptionId,
    this.isCorrect,
    this.explanation,
  });

  final int questionId;
  final String skillCode;
  final String levelCode;
  final String content;
  final String? passageTitle;
  final String? passageText;
  final List<LearnerQuizOption> options;
  final int? correctOptionId;
  final int? selectedOptionId;
  final bool? isCorrect;
  final String? explanation;
}

@immutable
class LearnerQuizCard {
  const LearnerQuizCard({
    required this.assignmentId,
    required this.quizId,
    required this.cohortId,
    required this.enrollmentId,
    required this.cohortName,
    required this.title,
    required this.levelCode,
    this.skills = const <LearnerQuizSkillCount>[],
    required this.questionCount,
    required this.timeLimitMinutes,
    required this.dueAtUtc,
    required this.status,
    this.attemptId,
    this.completedAtUtc,
    this.scorePercent,
    this.classCompleted = false,
  });

  final int assignmentId;
  final int quizId;
  final int cohortId;
  final int enrollmentId;
  final String cohortName;
  final String title;
  final String levelCode;
  final List<LearnerQuizSkillCount> skills;
  final int questionCount;
  final int timeLimitMinutes;
  final DateTime dueAtUtc;
  final String status;
  final int? attemptId;
  final DateTime? completedAtUtc;
  final double? scorePercent;
  final bool classCompleted;

  bool get isCompleted => status == 'Completed';
  bool get isOverdue => status == 'Overdue';
}

@immutable
class LearnerQuizResult {
  const LearnerQuizResult({
    required this.quiz,
    required this.correctCount,
    required this.totalCount,
    required this.scorePercent,
    required this.durationSeconds,
    this.skills = const <LearnerQuizSkillResult>[],
    required this.answersReleased,
    this.answersReleaseAtUtc,
    this.questions = const <LearnerQuizQuestion>[],
  });

  final LearnerQuizCard quiz;
  final int correctCount;
  final int totalCount;
  final double scorePercent;
  final int durationSeconds;
  final List<LearnerQuizSkillResult> skills;
  final bool answersReleased;
  final DateTime? answersReleaseAtUtc;
  final List<LearnerQuizQuestion> questions;
}

@immutable
class CohortCompetencySkillItem {
  const CohortCompetencySkillItem({
    required this.skillCode,
    required this.skillLabel,
    this.averageScorePercent,
    this.sampleCount = 0,
    this.baselineScorePercent,
    this.deltaPercent,
    this.status,
  });

  final String skillCode;
  final String skillLabel;
  final double? averageScorePercent;
  final int sampleCount;
  final double? baselineScorePercent;
  final double? deltaPercent;
  final String? status;
}

@immutable
class CohortCompetencyProfile {
  const CohortCompetencyProfile({
    required this.learnerId,
    this.cohortId,
    this.enrollmentId,
    this.assessedJlptLevel,
    this.targetJlptLevel,
    this.targetExamDate,
    this.skills = const <CohortCompetencySkillItem>[],
    this.assignedHomeworkCount = 0,
    this.submittedHomeworkCount = 0,
    this.passedHomeworkCount = 0,
    this.attendancePresentCount = 0,
    this.attendanceMarkedCount = 0,
    this.attendanceRatePercent,
    this.averageHomeworkScore10,
    this.baselineOverallPercent,
    this.currentOverallPercent,
    this.overallDeltaPercent,
    this.strengths = const <String>[],
    this.focusAreas = const <String>[],
    this.recommendations = const <String>[],
    this.finalAssessmentSummary,
  });

  final int learnerId;
  final int? cohortId;
  final int? enrollmentId;
  final String? assessedJlptLevel;
  final String? targetJlptLevel;
  final DateTime? targetExamDate;
  final List<CohortCompetencySkillItem> skills;
  final int assignedHomeworkCount;
  final int submittedHomeworkCount;
  final int passedHomeworkCount;
  final int attendancePresentCount;
  final int attendanceMarkedCount;
  final double? attendanceRatePercent;
  final double? averageHomeworkScore10;
  final double? baselineOverallPercent;
  final double? currentOverallPercent;
  final double? overallDeltaPercent;
  final List<String> strengths;
  final List<String> focusAreas;
  final List<String> recommendations;
  final CourseFinalAssessmentResultSummary? finalAssessmentSummary;
}

@immutable
class CourseFinalAssessmentResultSummary {
  const CourseFinalAssessmentResultSummary({
    required this.availability,
    this.levelCode,
    this.overallScorePercent,
    this.correctCount,
    this.totalQuestions,
    this.passed,
    this.passThresholdPercent = 70,
    this.completedAtUtc,
  });

  final String availability;
  final String? levelCode;
  final double? overallScorePercent;
  final int? correctCount;
  final int? totalQuestions;
  final bool? passed;
  final double passThresholdPercent;
  final DateTime? completedAtUtc;
}

@immutable
class CourseFinalAssessmentStatus {
  const CourseFinalAssessmentStatus({
    required this.enrollmentId,
    required this.cohortId,
    required this.cohortName,
    this.levelCode,
    this.isClassCompleted = false,
    required this.availability,
    this.canStart = false,
    this.cannotStartReason,
    this.attemptLimit = 1,
    this.attemptsUsed = 0,
    this.activeAttemptId,
    this.pendingSubmissionAttemptId,
    this.completedAttemptId,
    this.completedAtUtc,
    this.plannedLevelCodes = const <String>[],
    this.plannedSkillCodes = const <String>[],
    this.plannedQuestionCount = 0,
    this.timeLimitMinutes = 0,
  });

  final int enrollmentId;
  final int cohortId;
  final String cohortName;
  final String? levelCode;
  final bool isClassCompleted;
  final String availability;
  final bool canStart;
  final String? cannotStartReason;
  final int attemptLimit;
  final int attemptsUsed;
  final int? activeAttemptId;
  final int? pendingSubmissionAttemptId;
  final int? completedAttemptId;
  final DateTime? completedAtUtc;
  final List<String> plannedLevelCodes;
  final List<String> plannedSkillCodes;
  final int plannedQuestionCount;
  final int timeLimitMinutes;
}

@immutable
class CohortAssessmentOption {
  const CohortAssessmentOption({
    required this.optionId,
    required this.content,
    required this.order,
  });

  final int optionId;
  final String content;
  final int order;
}

@immutable
class CohortAssessmentQuestion {
  const CohortAssessmentQuestion({
    required this.questionId,
    required this.sectionTitle,
    required this.order,
    required this.content,
    this.selectedOptionId,
    this.options = const <CohortAssessmentOption>[],
  });

  final int questionId;
  final String sectionTitle;
  final int order;
  final String content;
  final int? selectedOptionId;
  final List<CohortAssessmentOption> options;
}

@immutable
class CohortAssessmentAttemptSnapshot {
  const CohortAssessmentAttemptSnapshot({
    required this.attemptId,
    required this.attemptType,
    required this.status,
    required this.isResumed,
    required this.timeLimitMinutes,
    required this.totalQuestions,
    required this.questions,
    this.expiresAt,
  });

  final int attemptId;
  final String attemptType;
  final String status;
  final bool isResumed;
  final int timeLimitMinutes;
  final int totalQuestions;
  final List<CohortAssessmentQuestion> questions;
  final DateTime? expiresAt;
}

/// Sibling capability interface for Class Workspace V2 (Tabs, Multi-file/Audio Homework,
/// Learning Feedback, Class Quizzes, Course Competency, Final Assessment, Global Homework Hub).
abstract interface class CohortWorkspaceV2Repository {
  Future<List<CohortHomeworkAssignment>> fetchAllHomework();

  Future<void> submitHomeworkFiles({
    required int assignmentId,
    String? textContent,
    required List<({Uint8List bytes, String fileName, String contentType})> files,
    List<String> keepFileKeys = const <String>[],
  });

  Future<void> submitHomeworkAudio({
    required int assignmentId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  });

  Future<({Uint8List bytes, String contentType})> downloadHomeworkAudio(
    int assignmentId,
  );

  Future<({Uint8List bytes, String contentType})> downloadHomeworkSubmissionFile({
    required int assignmentId,
    required String fileKey,
  });

  Future<List<CohortLearningFeedbackItem>> fetchLearningFeedback(int cohortId);

  Future<CohortLearningFeedbackItem> submitLearningFeedback({
    required int courseId,
    required String topic,
    required String message,
    int? courseSessionId,
    required String idempotencyKey,
    Uint8List? evidenceBytes,
    String? evidenceFileName,
    String? evidenceContentType,
  });

  Future<({Uint8List bytes, String contentType})>
  downloadLearningFeedbackEvidence(int feedbackId);

  Future<List<LearnerQuizCard>> fetchClassQuizzes({int? cohortId});

  Future<CohortAssessmentAttemptSnapshot> startClassQuiz(int assignmentId);

  Future<LearnerQuizResult> fetchClassQuizResult(int assignmentId);

  Future<CohortCompetencyProfile> fetchCourseCompetency(int enrollmentId);

  Future<CourseFinalAssessmentStatus> fetchFinalAssessmentStatus(
    int enrollmentId,
  );

  Future<CohortAssessmentAttemptSnapshot> startFinalAssessment(
    int enrollmentId,
  );

  Future<void> saveAssessmentAnswers(
    int attemptId,
    List<({int questionId, int selectedOptionId})> answers,
  );

  Future<void> submitAssessmentAttempt(
    int attemptId,
    List<({int questionId, int selectedOptionId})> answers,
  );
}
