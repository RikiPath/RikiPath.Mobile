import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test.dart';

@immutable
class PracticeSetSummary {
  const PracticeSetSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.jlptLevelName,
    required this.examKind,
    required this.timeLimitMinutes,
    required this.questionCount,
    this.includedSkills = const <String>[],
    this.userStatus = 'NOT_STARTED',
    this.activeAttemptId,
    this.activeAnsweredCount,
    this.activeTotalQuestions,
    this.canStart = true,
  });

  final int id;
  final String title;
  final String description;
  final String jlptLevelName;
  final String examKind;
  final int timeLimitMinutes;
  final int questionCount;
  final List<String> includedSkills;
  final String userStatus;
  final int? activeAttemptId;
  final int? activeAnsweredCount;
  final int? activeTotalQuestions;
  final bool canStart;

  LiveMockTestSummary toLiveSummary() {
    return LiveMockTestSummary(
      id: id,
      title: title,
      description: description,
      jlptLevelName: jlptLevelName,
      timeLimitMinutes: timeLimitMinutes,
    );
  }
}

@immutable
class PracticeSetPreview {
  const PracticeSetPreview({
    required this.mockTestId,
    required this.title,
    required this.description,
    required this.jlptLevelName,
    required this.timeLimitMinutes,
    required this.questionCount,
    this.includedSkills = const <String>[],
    this.userStatus = 'NOT_STARTED',
  });

  final int mockTestId;
  final String title;
  final String description;
  final String jlptLevelName;
  final int timeLimitMinutes;
  final int questionCount;
  final List<String> includedSkills;
  final String userStatus;
}

@immutable
class MockTestHistoryPage {
  const MockTestHistoryPage({
    this.items = const <MockTestHistoryRecord>[],
    this.page = 1,
    this.pageSize = 10,
    this.totalCount = 0,
    this.totalPages = 1,
  });

  final List<MockTestHistoryRecord> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  bool get hasMore => page < totalPages;
}

@immutable
class MockOptionExplanation {
  const MockOptionExplanation({
    required this.optionId,
    required this.selected,
    required this.isCorrect,
    required this.reason,
  });

  final int optionId;
  final bool selected;
  final bool isCorrect;
  final String reason;
}

@immutable
class MockQuestionAiExplanation {
  const MockQuestionAiExplanation({
    required this.questionId,
    required this.score,
    required this.maxScore,
    required this.explanation,
    this.options = const <MockOptionExplanation>[],
  });

  final int questionId;
  final int score;
  final int maxScore;
  final String explanation;
  final List<MockOptionExplanation> options;
}

/// Sibling MockTest V2 capability interface implemented by [ApiMockTestRepository].
abstract interface class MockTestV2Repository {
  Future<void> saveAnswersBatch(
    int attemptId,
    List<MockTestAnswerSubmission> answers,
  );

  Future<List<PracticeSetSummary>> loadPracticeSets({
    int? certificateLevelId,
    String? examKind,
    String? keyword,
    String? status,
  });

  Future<PracticeSetPreview> loadPracticeSetPreview(int practiceTestId);

  Future<MockTestHistoryPage> loadPagedHistory({
    String? kind,
    String? status,
    String? level,
    int page = 1,
    int pageSize = 10,
  });

  Future<MockQuestionAiExplanation> explainQuestion(
    int attemptId,
    int questionId,
  );
}
