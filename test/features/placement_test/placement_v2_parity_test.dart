import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/mock_test/domain/mock_test_attempt_status.dart';
import 'package:rikipath_mobile/features/placement_test/application/placement_test_controller.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_draft_store.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_dtos.dart';
import 'package:rikipath_mobile/features/placement_test/data/placement_test_mapper.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_attempt_comparison.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test_repository.dart';
import 'package:rikipath_mobile/features/placement_test/presentation/widgets/placement_comparison_card.dart';

import '../../support/test_auth_session.dart';
import '../../support/test_json_preference_store.dart';

void main() {
  test('PlacementTestMapper restores selectedOptionId from server snapshot', () {
    final dto = readActivePlacementTest(<String, Object?>{
      'statusCode': 200,
      'isSuccess': true,
      'result': <String, Object?>{
        'attemptId': 120,
        'attemptType': 'placement',
        'status': 'inProgress',
        'isResumed': true,
        'startedAt': '2026-10-27T01:00:00Z',
        'expiresAt': '2026-10-27T01:20:00Z',
        'serverNow': '2026-10-27T01:05:00Z',
        'timeLimitMinutes': 20,
        'totalQuestions': 1,
        'questions': <Object?>[
          <String, Object?>{
            'questionId': 901,
            'mockTestId': 1,
            'mockTestSectionId': 10,
            'sectionTitle': 'Từ vựng N4',
            'sectionOrder': 1,
            'jlptLevelId': 2,
            'jlptLevelName': 'N4',
            'order': 1,
            'content': '食べる',
            'selectedOptionId': 3002,
            'options': <Object?>[
              <String, Object?>{'optionId': 3001, 'content': 'みる', 'order': 1},
              <String, Object?>{'optionId': 3002, 'content': 'たべる', 'order': 2},
            ],
          },
        ],
      },
    })!;

    final attempt = PlacementTestMapper.attempt(dto);
    expect(attempt.answers[901], 3002);
  });

  test('PlacementTestController blocks start when 2-attempt quota is exhausted and autosaves answers', () async {
    final session = createTestAuthSession();
    final repo = _FakePlacementV2Repo();
    final container = ProviderContainer(
      overrides: [
        authSessionControllerProvider.overrideWithValue(session),
        placementTestRepositoryProvider.overrideWithValue(repo),
        placementTestDraftStoreProvider.overrideWithValue(
          PlacementTestDraftStore(TestJsonPreferenceStore()),
        ),
        placementTestElapsedProvider.overrideWithValue(() => Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(session.dispose);

    final initial = await container.read(placementTestControllerProvider.future);
    expect(initial.status.quotaInitialized, isTrue);
    expect(initial.status.attemptAllowance?.remaining, 0);

    final started = await container
        .read(placementTestControllerProvider.notifier)
        .startTest();
    expect(started, isFalse);
    expect(
      container.read(placementTestControllerProvider).requireValue.actionIssue,
      PlacementTestActionIssue.attemptLimitReached,
    );

    repo.allowStart = true;
    await container
        .read(placementTestControllerProvider.notifier)
        .switchScope(assessmentMode: 'COMPREHENSIVE');
    expect(repo.lastScopeMode, 'COMPREHENSIVE');

    final startedComp = await container
        .read(placementTestControllerProvider.notifier)
        .startTest();
    expect(startedComp, isTrue);

    await container
        .read(placementTestControllerProvider.notifier)
        .selectAnswer(901, 3002);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(repo.savedCalls, 1);

    final comparison = await container
        .read(placementTestControllerProvider.notifier)
        .loadComparison();
    expect(comparison, isNotNull);
    expect(comparison!.deltaPercent, 50.0);
    expect(comparison.rows.length, 1);
  });

  testWidgets('PlacementComparisonCard renders Lần 1 vs Lần 2 delta and skill rows', (tester) async {
    final comparison = PlacementAttemptComparison.fromResults(
      _result(attemptId: 10, score: 50, correct: 1, total: 2, skillCorrect: 1),
      _result(attemptId: 11, score: 100, correct: 2, total: 2, skillCorrect: 2),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlacementComparisonCard(comparison: comparison),
        ),
      ),
    );

    expect(find.text('So sánh Lần 1 vs Lần 2'), findsOneWidget);
    expect(find.text('+50 đpt'), findsWidgets);
    expect(find.text('Từ vựng (N4)'), findsOneWidget);
  });
}

PlacementTestResult _result({
  required int attemptId,
  required double score,
  required int correct,
  required int total,
  required int skillCorrect,
}) {
  return PlacementTestResult(
    attemptId: attemptId,
    status: MockTestAttemptStatus.completed,
    startedAt: DateTime.utc(2026, 10, 27),
    submittedAt: DateTime.utc(2026, 10, 27, 0, 10),
    totalScore: score,
    correctCount: correct,
    totalQuestions: total,
    assessedJlptLevelId: 2,
    assessedJlptLevelName: 'N4',
    recommendedTargetJlptLevelId: 3,
    recommendedTargetJlptLevelName: 'N3',
    wrongQuestionIds: const <int>[],
    levelBreakdowns: const <PlacementLevelBreakdown>[],
    sections: const <PlacementSectionResult>[],
    skillAssessments: <PlacementSkillAssessment>[
      PlacementSkillAssessment(
        skillCode: 'vocabulary',
        skillName: 'Từ vựng',
        correctCount: skillCorrect,
        totalCount: 2,
        scorePercent: skillCorrect * 50.0,
        targetLevelCode: 'N4',
      ),
    ],
  );
}

class _FakePlacementV2Repo
    implements
        PlacementTestRepository,
        PlacementAnswersSaveRepository,
        PlacementScopedRepository {
  bool allowStart = false;
  String? lastScopeMode;
  int savedCalls = 0;

  @override
  Future<PlacementTestStatus> loadStatus() => loadStatusScoped();

  @override
  Future<PlacementTestStatus> loadStatusScoped({
    int? assessmentLevelId,
    String? assessmentMode,
  }) async {
    lastScopeMode = assessmentMode;
    return PlacementTestStatus(
      hasCompletedPlacementTest: false,
      quotaInitialized: true,
      attemptAllowance: PlacementAttemptAllowance(
        limit: 2,
        started: allowStart ? 1 : 2,
        remaining: allowStart ? 1 : 0,
      ),
      canStartNewAttempt: allowStart,
      cannotStartReason: allowStart ? null : 'PLACEMENT_ATTEMPT_LIMIT_REACHED',
      assessmentMode: assessmentMode ?? 'TARGETED',
      completedAttempts: <PlacementScopeAttempt>[
        const PlacementScopeAttempt(attemptId: 10, attemptNumber: 1, scorePercent: 50),
        const PlacementScopeAttempt(attemptId: 11, attemptNumber: 2, scorePercent: 70),
      ],
    );
  }

  @override
  Future<PlacementTestAttempt?> loadActiveAttempt() async => null;

  @override
  Future<PlacementTestAttempt> start() => startScoped();

  @override
  Future<PlacementTestAttempt> startScoped({
    bool retakeTargetAssessment = false,
    bool restartExisting = false,
    int? assessmentLevelId,
    String? assessmentMode,
  }) async {
    return PlacementTestAttempt(
      id: 205,
      startedAt: DateTime.now().toUtc(),
      timeLimitMinutes: 20,
      totalQuestions: 1,
      questions: const <PlacementTestQuestion>[
        PlacementTestQuestion(
          id: 901,
          mockTestId: 1,
          mockTestSectionId: 10,
          sectionTitle: 'Từ vựng',
          sectionOrder: 1,
          jlptLevelId: 2,
          jlptLevelName: 'N4',
          order: 1,
          content: '食べる',
          options: <PlacementTestOption>[
            PlacementTestOption(id: 3001, content: 'みる', order: 1),
            PlacementTestOption(id: 3002, content: 'たべる', order: 2),
          ],
        ),
      ],
    );
  }

  @override
  Future<PlacementAnswersSaved> saveAnswers(
    int attemptId,
    List<PlacementTestAnswerSubmission> answers,
  ) async {
    savedCalls++;
    return PlacementAnswersSaved(
      attemptId: attemptId,
      savedAt: DateTime.now().toUtc(),
      savedQuestionCount: answers.length,
    );
  }

  @override
  Future<PlacementTestResult> loadResult(int attemptId) async {
    if (attemptId == 10) {
      return _result(attemptId: 10, score: 50, correct: 1, total: 2, skillCorrect: 1);
    }
    return _result(attemptId: 11, score: 100, correct: 2, total: 2, skillCorrect: 2);
  }

  @override
  Future<PlacementTestResult> submit(
    int attemptId,
    List<PlacementTestAnswerSubmission> answers,
  ) => loadResult(attemptId);
}
