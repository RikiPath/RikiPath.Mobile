import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/cohorts/data/cohort_repository.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_operations.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_workspace_v2.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/learner_cohort_detail_screen.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/learner_homework_hub_screen.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

void main() {
  group('Cohort Workspace V2 API contract & mapper parity', () {
    test(
      'ApiCohortRepository implements CohortWorkspaceV2Repository endpoints & guards unreleased quiz keys',
      () async {
        final client = _RecordingCohortV2ApiClient();
        final repo = ApiCohortRepository(client);

        final allHw = await repo.fetchAllHomework();
        expect(allHw.single.cohortName, 'N3 Evening Cohort');
        expect(allHw.single.submission?.hasAudio, isTrue);
        expect(allHw.single.submission?.files.single.key, 'file-uuid-1');

        await repo.submitHomeworkFiles(
          assignmentId: 91,
          textContent: 'Bài nộp nhiều tệp',
          files: <({Uint8List bytes, String fileName, String contentType})>[
            (
              bytes: Uint8List.fromList(<int>[1, 2, 3]),
              fileName: 'page1.png',
              contentType: 'image/png',
            ),
          ],
          keepFileKeys: const <String>['existing-key-1'],
        );

        await repo.submitHomeworkAudio(
          assignmentId: 91,
          bytes: Uint8List.fromList(<int>[9, 8, 7]),
          fileName: 'speech.mp3',
          contentType: 'audio/mpeg',
        );

        final fbList = await repo.fetchLearningFeedback(10);
        expect(fbList.single.topic, CohortFeedbackTopic.pace);
        expect(fbList.single.isResponded, isTrue);

        final fbCreated = await repo.submitLearningFeedback(
          courseId: 55,
          topic: CohortFeedbackTopic.method,
          message: 'Giảng rất dễ hiểu',
          courseSessionId: 101,
          idempotencyKey: 'fb-key-1',
        );
        expect(fbCreated.id, 702);

        final quizzes = await repo.fetchClassQuizzes(cohortId: 10);
        expect(quizzes.single.assignmentId, 301);

        final quizSnap = await repo.startClassQuiz(301);
        expect(quizSnap.attemptId, 8801);
        expect(quizSnap.questions.single.options.length, 2);

        // Verify answersReleased == false strips keys & explanations client-side.
        final lockedResult = await repo.fetchClassQuizResult(301);
        expect(lockedResult.answersReleased, isFalse);
        expect(lockedResult.questions.single.correctOptionId, isNull);
        expect(lockedResult.questions.single.explanation, isNull);
        expect(lockedResult.questions.single.options.single.isCorrect, isNull);

        final comp = await repo.fetchCourseCompetency(55);
        expect(comp.assessedJlptLevel, 'N4');
        expect(comp.targetJlptLevel, 'N3');
        expect(comp.skills.single.averageScorePercent, 82);

        final finalStatus = await repo.fetchFinalAssessmentStatus(55);
        expect(finalStatus.availability, 'Available');
        expect(finalStatus.canStart, isTrue);

        final finalSnap = await repo.startFinalAssessment(55);
        expect(finalSnap.attemptId, 8802);

        await repo.saveAssessmentAnswers(8801, const [
          (questionId: 1, selectedOptionId: 11),
        ]);
        await repo.submitAssessmentAttempt(8801, const [
          (questionId: 1, selectedOptionId: 11),
        ]);

        expect(
          client.paths,
          containsAll(<String>[
            'GET /api/homework',
            'POST /api/homework/91/submit-files',
            'POST /api/homework/91/audio',
            'GET /api/study-courses/cohorts/10/learning-feedback',
            'POST /api/study-courses/55/learning-feedback',
            'GET /api/class-quizzes',
            'POST /api/class-quizzes/assignments/301/start',
            'GET /api/class-quizzes/assignments/301/result',
            'GET /api/my-courses/55/competency',
            'GET /api/my-courses/55/final-assessment',
            'POST /api/my-courses/55/final-assessment/start',
            'PUT /api/PlacementTest/attempts/8801/answers',
            'POST /api/PlacementTest/attempts/8801/submit',
          ]),
        );
      },
    );
  });

  group('LearnerCohortDetailScreen 7-tab Workspace & Homework Hub UI', () {
    testWidgets(
      'renders 7 tabs, Competency/Final Assessment tab, Quizzes tab, Learning Feedback tab, and 409 lock banner',
      (tester) async {
        final repo = _FakeCohortV2Repository(
          courseStatus: 'Active',
          throwConflictOnQuizStart: true,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [cohortRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LearnerCohortDetailScreen(courseId: 55),
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (int i = 0; i < 7; i++) {
          expect(
            find.byKey(ValueKey<String>('cohort_tab_$i')),
            findsOneWidget,
          );
        }

        // Tab 2: Bài tập + In-Class Quizzes + 409 Conflict lock banner
        await tester.tap(find.byKey(const ValueKey<String>('cohort_tab_2')));
        await tester.pumpAndSettle();
        final startQuizBtn = find.byKey(
          const ValueKey<String>('cohort_quiz_start_301'),
        );
        await tester.dragUntilVisible(
          startQuizBtn,
          find.byType(Scrollable).first,
          const Offset(0, -250),
        );
        expect(startQuizBtn, findsOneWidget);

        await tester.tap(startQuizBtn);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('cohort_readonly_lock_banner')),
          findsOneWidget,
        );

        // Tab 4: Năng lực + Đánh giá cuối khóa
        await tester.tap(find.byKey(const ValueKey<String>('cohort_tab_4')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('cohort_competency_profile_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('cohort_final_assessment_card')),
          findsOneWidget,
        );

        // Tab 5: Đánh giá + Góp ý chất lượng
        await tester.tap(find.byKey(const ValueKey<String>('cohort_tab_5')));
        await tester.pumpAndSettle();
        final feedbackCard = find.byKey(
          const ValueKey<String>('cohort_feedback_item_701'),
        );
        await tester.dragUntilVisible(
          feedbackCard,
          find.byType(Scrollable).first,
          const Offset(0, -250),
        );
        expect(feedbackCard, findsOneWidget);
      },
    );

    testWidgets(
      'LearnerHomeworkHubScreen filters assignments across cohorts',
      (tester) async {
        final repo = _FakeCohortV2Repository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [cohortRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              theme: AppTheme.light,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LearnerHomeworkHubScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Bài tập Kanji N3'), findsOneWidget);
        expect(find.text('Bài tập Ngữ pháp N3'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('homework_hub_status_filter')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Đã chấm').last);
        await tester.pumpAndSettle();

        expect(find.text('Bài tập Kanji N3'), findsNothing);
        expect(find.text('Bài tập Ngữ pháp N3'), findsOneWidget);
      },
    );
  });
}

class _RecordingCohortV2ApiClient extends ApiClient {
  _RecordingCohortV2ApiClient() : super(Dio(), const ApiErrorMapper());

  final List<String> paths = <String>[];

  Response<T> _ok<T>(String path, Object? result) => Response<T>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: <String, Object?>{'isSuccess': true, 'statusCode': 200, 'result': result}
        as T,
  );

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    paths.add('GET $path');
    if (path == '/api/homework') {
      return _ok(path, <Object?>[
        <String, Object?>{
          'id': 91,
          'title': 'BTVN N3',
          'status': 'Submitted',
          'assignmentScope': 'CohortCommon',
          'cohortId': 10,
          'cohortName': 'N3 Evening Cohort',
          'submission': <String, Object?>{
            'id': 501,
            'textContent': 'Done',
            'submittedAt': '2026-11-10T10:00:00Z',
            'revisionCount': 1,
            'hasScan': false,
            'hasAudio': true,
            'files': <Object?>[
              <String, Object?>{
                'key': 'file-uuid-1',
                'fileName': 'page1.png',
                'contentType': 'image/png',
                'sizeBytes': 1024,
              },
            ],
          },
        },
      ]);
    }
    if (path == '/api/study-courses/cohorts/10/learning-feedback') {
      return _ok(path, <Object?>[
        <String, Object?>{
          'id': 701,
          'courseId': 55,
          'cohortId': 10,
          'topic': 'Pace',
          'message': 'Tốc độ vừa phải',
          'response': 'Cảm ơn em!',
          'status': 'Responded',
        },
      ]);
    }
    if (path == '/api/class-quizzes') {
      return _ok(path, <Object?>[
        <String, Object?>{
          'assignmentId': 301,
          'quizId': 40,
          'cohortId': 10,
          'enrollmentId': 55,
          'cohortName': 'N3 Evening Cohort',
          'title': 'Quiz Tuần 3',
          'levelCode': 'N3',
          'questionCount': 5,
          'timeLimitMinutes': 10,
          'dueAtUtc': '2026-12-20T12:00:00Z',
          'status': 'NotStarted',
        },
      ]);
    }
    if (path == '/api/class-quizzes/assignments/301/result') {
      return _ok(path, <String, Object?>{
        'quiz': <String, Object?>{
          'assignmentId': 301,
          'quizId': 40,
          'cohortId': 10,
          'enrollmentId': 55,
          'cohortName': 'N3 Evening Cohort',
          'title': 'Quiz Tuần 3',
          'levelCode': 'N3',
          'questionCount': 1,
          'timeLimitMinutes': 10,
          'dueAtUtc': '2026-12-20T12:00:00Z',
          'status': 'Completed',
        },
        'correctCount': 1,
        'totalCount': 1,
        'scorePercent': 100.0,
        'durationSeconds': 90,
        'answersReleased': false,
        'questions': <Object?>[
          <String, Object?>{
            'questionId': 1,
            'skillCode': 'grammar',
            'levelCode': 'N3',
            'content': 'Câu 1',
            'correctOptionId': 11,
            'explanation': 'Should be hidden client-side',
            'options': <Object?>[
              <String, Object?>{
                'optionId': 11,
                'content': 'A',
                'isCorrect': true,
              },
            ],
          },
        ],
      });
    }
    if (path == '/api/my-courses/55/competency') {
      return _ok(path, <String, Object?>{
        'learnerId': 42,
        'cohortId': 10,
        'enrollmentId': 55,
        'assessedJlptLevel': 'N4',
        'targetJlptLevel': 'N3',
        'skills': <Object?>[
          <String, Object?>{
            'skill': 'grammar',
            'skillLabel': 'Ngữ pháp',
            'averageScorePercent': 82.0,
            'sampleCount': 4,
          },
        ],
        'homeworkStats': <String, Object?>{
          'assignedCount': 5,
          'submittedCount': 4,
          'passedCount': 4,
        },
      });
    }
    if (path == '/api/my-courses/55/final-assessment') {
      return _ok(path, <String, Object?>{
        'enrollmentId': 55,
        'cohortId': 10,
        'cohortName': 'N3 Evening Cohort',
        'levelCode': 'N3',
        'isClassCompleted': true,
        'availability': 'Available',
        'canStart': true,
        'attemptLimit': 1,
        'attemptsUsed': 0,
        'plannedQuestionCount': 20,
        'timeLimitMinutes': 30,
      });
    }
    throw UnimplementedError('Unexpected GET $path');
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    paths.add('POST $path');
    if (path == '/api/study-courses/55/learning-feedback') {
      return _ok(path, <String, Object?>{
        'id': 702,
        'courseId': 55,
        'cohortId': 10,
        'topic': 'Method',
        'message': 'Giảng rất dễ hiểu',
        'status': 'AwaitingResponse',
      });
    }
    if (path == '/api/class-quizzes/assignments/301/start') {
      return _ok(path, <String, Object?>{
        'attemptId': 8801,
        'attemptType': 'class_quiz',
        'status': 'inProgress',
        'isResumed': false,
        'timeLimitMinutes': 10,
        'totalQuestions': 1,
        'questions': <Object?>[
          <String, Object?>{
            'questionId': 1,
            'sectionTitle': 'Grammar',
            'order': 1,
            'content': 'Chọn đáp án',
            'options': <Object?>[
              <String, Object?>{'optionId': 11, 'content': 'A', 'order': 1},
              <String, Object?>{'optionId': 12, 'content': 'B', 'order': 2},
            ],
          },
        ],
      });
    }
    if (path == '/api/my-courses/55/final-assessment/start') {
      return _ok(path, <String, Object?>{
        'attemptId': 8802,
        'attemptType': 'course_final',
        'status': 'inProgress',
        'isResumed': false,
        'timeLimitMinutes': 30,
        'totalQuestions': 1,
        'questions': const <Object?>[],
      });
    }
    return _ok(path, <String, Object?>{});
  }

  @override
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    paths.add('PUT $path');
    return _ok(path, <String, Object?>{});
  }
}

class _FakeCohortV2Repository
    implements CohortRepository, CohortWorkspaceV2Repository {
  _FakeCohortV2Repository({
    this.courseStatus = 'Active',
    this.throwConflictOnQuizStart = false,
  });

  final String courseStatus;
  final bool throwConflictOnQuizStart;

  @override
  Future<List<LearnerStudyCourseDetail>> fetchMyCourses() async => [
    LearnerStudyCourseDetail(
      id: 55,
      name: 'N3 Evening Cohort',
      planId: 1,
      cohortId: 10,
      sessionType: 'Group',
      level: 'N3',
      mentorId: 2,
      mentorName: 'Tanaka Sensei',
      durationMonths: 2,
      sessionsPerWeek: 2,
      totalSessions: 2,
      sessionMinutes: 90,
      amount: 2500000,
      paymentStatus: 'Paid',
      status: courseStatus,
      startsAt: DateTime(2026, 11, 1),
      endsAt: DateTime(2026, 12, 30),
      completedAt: null,
      eligibility: const CourseEligibilitySummary(
        canClaim: false,
        passedOnTimeHomework: 1,
        requiredHomework: 2,
        absentSessions: 0,
        countedSessions: 2,
        reasons: <String>[],
      ),
      sessions: <CourseSessionItem>[
        CourseSessionItem(
          id: 101,
          number: 1,
          attempt: 1,
          scheduledAt: DateTime(2026, 11, 20, 19, 0),
          status: 'Present',
          meetingUrl: '/meeting-room/room-55',
        ),
      ],
      requests: const <CourseRetakeRequestItem>[],
    ),
  ];

  @override
  Future<List<CohortHomeworkAssignment>> fetchAllHomework() async =>
      const <CohortHomeworkAssignment>[
        CohortHomeworkAssignment(
          id: 91,
          title: 'Bài tập Kanji N3',
          status: 'Assigned',
          assignmentScope: 'CohortCommon',
          cohortId: 10,
          cohortName: 'N3 Evening Cohort',
        ),
        CohortHomeworkAssignment(
          id: 92,
          title: 'Bài tập Ngữ pháp N3',
          status: 'Graded',
          assignmentScope: 'CohortCommon',
          cohortId: 10,
          cohortName: 'N3 Evening Cohort',
        ),
      ];

  @override
  Future<List<CohortHomeworkAssignment>> fetchCohortHomework(int cohortId) =>
      fetchAllHomework();

  @override
  Future<List<CohortLearningFeedbackItem>> fetchLearningFeedback(
    int cohortId,
  ) async => const <CohortLearningFeedbackItem>[
    CohortLearningFeedbackItem(
      id: 701,
      courseId: 55,
      cohortId: 10,
      topic: CohortFeedbackTopic.pace,
      message: 'Tốc độ vừa phải',
      response: 'Cảm ơn em!',
      status: 'Responded',
    ),
  ];

  @override
  Future<List<LearnerQuizCard>> fetchClassQuizzes({int? cohortId}) async =>
      <LearnerQuizCard>[
        LearnerQuizCard(
          assignmentId: 301,
          quizId: 40,
          cohortId: 10,
          enrollmentId: 55,
          cohortName: 'N3 Evening Cohort',
          title: 'Quiz Kỹ năng Tuần 3',
          levelCode: 'N3',
          questionCount: 5,
          timeLimitMinutes: 10,
          dueAtUtc: DateTime.utc(2026, 12, 20),
          status: 'NotStarted',
        ),
      ];

  @override
  Future<CohortAssessmentAttemptSnapshot> startClassQuiz(int assignmentId) async {
    if (throwConflictOnQuizStart) {
      throw const ConflictError(message: 'Lớp đã kết thúc');
    }
    return const CohortAssessmentAttemptSnapshot(
      attemptId: 8801,
      attemptType: 'class_quiz',
      status: 'inProgress',
      isResumed: false,
      timeLimitMinutes: 10,
      totalQuestions: 0,
      questions: <CohortAssessmentQuestion>[],
    );
  }

  @override
  Future<CohortCompetencyProfile> fetchCourseCompetency(int enrollmentId) async =>
      const CohortCompetencyProfile(
        learnerId: 42,
        cohortId: 10,
        enrollmentId: 55,
        assessedJlptLevel: 'N4',
        targetJlptLevel: 'N3',
        skills: <CohortCompetencySkillItem>[
          CohortCompetencySkillItem(
            skillCode: 'grammar',
            skillLabel: 'Ngữ pháp',
            averageScorePercent: 85,
          ),
        ],
      );

  @override
  Future<CourseFinalAssessmentStatus> fetchFinalAssessmentStatus(
    int enrollmentId,
  ) async => const CourseFinalAssessmentStatus(
    enrollmentId: 55,
    cohortId: 10,
    cohortName: 'N3 Evening Cohort',
    levelCode: 'N3',
    availability: 'Available',
    canStart: true,
    plannedQuestionCount: 20,
    timeLimitMinutes: 30,
  );

  @override
  Future<CohortCompletionSummary> fetchCompletionSummary(int courseId) async =>
      CohortCompletionSummary(
        courseId: courseId,
        cohortId: 10,
        cohortName: 'N3 Evening Cohort',
        level: 'N3',
        intensity: 'Standard',
        intensityLabel: 'Tiêu chuẩn',
        isCompleted: courseStatus == 'Completed',
        mentors: const <CompletionMentorItem>[],
        sessions: const CompletionSessionCounts(total: 1, delivered: 1),
        attendance: const <CompletionAttendanceItem>[],
        homework: const CompletionHomeworkCounts(
          assigned: 2,
          submitted: 1,
          graded: 1,
        ),
        mentorFeedback: const [],
        skillProgressAvailable: false,
        note: '',
      );

  @override
  Future<List<CohortMentorReview>> fetchCourseMentorReviews(
    int courseId,
  ) async => const <CohortMentorReview>[];

  @override
  Future<List<CohortComplaint>> fetchMyComplaints({String? status}) async =>
      const <CohortComplaint>[];

  @override
  Future<List<CohortEntitlementItem>> fetchMyEntitlements() async =>
      const <CohortEntitlementItem>[];

  @override
  Future<List<CohortTransferRequestItem>> fetchMyTransferRequests() async =>
      const <CohortTransferRequestItem>[];

  @override
  Future<List<StudyCohortSummary>> fetchCohorts({
    int? mentorId,
    String? level,
    String? intensity,
    int? weekday,
    String? fromTime,
    String? toTime,
  }) async => const <StudyCohortSummary>[];

  @override
  Future<MentorCohortReviewSummary> fetchMentorReviewSummary(
    int mentorId,
  ) async => MentorCohortReviewSummary(
    mentorId: mentorId,
    averageRating: 0,
    reviewCount: 0,
  );

  @override
  Future<void> cancelCohortEnrollment({required int courseId, String? reason}) async {}

  @override
  Future<void> cancelPendingEnrollment(int courseId) async {}

  @override
  Future<CohortCheckoutResult> checkoutCohort({
    required int cohortId,
    required String idempotencyKey,
    String? entitlementReference,
  }) => throw UnimplementedError();

  @override
  Future<({Uint8List bytes, String contentType})> downloadHomeworkAudio(
    int assignmentId,
  ) => throw UnimplementedError();

  @override
  Future<({Uint8List bytes, String contentType})> downloadHomeworkScan(
    int assignmentId,
  ) => throw UnimplementedError();

  @override
  Future<({Uint8List bytes, String contentType})>
  downloadHomeworkSubmissionFile({
    required int assignmentId,
    required String fileKey,
  }) => throw UnimplementedError();

  @override
  Future<({Uint8List bytes, String contentType})>
  downloadLearningFeedbackEvidence(int feedbackId) => throw UnimplementedError();

  @override
  Future<({Uint8List bytes, String contentType})> downloadRetakeEvidence({
    required int courseId,
    required int requestId,
  }) => throw UnimplementedError();

  @override
  Future<({Uint8List bytes, String contentType})> downloadTransferEvidence(
    int requestId,
  ) => throw UnimplementedError();

  @override
  Future<int> enrollCohort({
    required int cohortId,
    required String idempotencyKey,
    String? entitlementReference,
  }) => throw UnimplementedError();

  @override
  Future<LearnerQuizResult> fetchClassQuizResult(int assignmentId) =>
      throw UnimplementedError();

  @override
  Future<void> reconcileCoursePayment(int courseId) async {}

  @override
  Future<CohortTransferRequestItem> requestCohortTransfer({
    required int courseId,
    int? targetCohortId,
    required String reason,
    required String idempotencyKey,
    Uint8List? evidenceBytes,
    String? evidenceFileName,
    String? evidenceContentType,
  }) => throw UnimplementedError();

  @override
  Future<void> requestJlptRetake({
    required int courseId,
    required DateTime examDate,
    required DateTime resultPublishedAt,
    required String reason,
    Uint8List? evidenceBytes,
    String? evidenceFileName,
    String? evidenceContentType,
  }) async {}

  @override
  Future<void> saveAssessmentAnswers(
    int attemptId,
    List<({int questionId, int selectedOptionId})> answers,
  ) async {}

  @override
  Future<CohortAssessmentAttemptSnapshot> startFinalAssessment(
    int enrollmentId,
  ) => throw UnimplementedError();

  @override
  Future<void> submitAssessmentAttempt(
    int attemptId,
    List<({int questionId, int selectedOptionId})> answers,
  ) async {}

  @override
  Future<CohortComplaint?> submitComplaint({
    required int courseId,
    required String category,
    required String message,
    int? mentorId,
    bool refundReviewRequested = false,
    required String idempotencyKey,
    Uint8List? evidenceBytes,
    String? evidenceFileName,
    String? evidenceContentType,
  }) async => null;

  @override
  Future<void> submitHomeworkAudio({
    required int assignmentId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {}

  @override
  Future<void> submitHomeworkFiles({
    required int assignmentId,
    String? textContent,
    required List<({Uint8List bytes, String fileName, String contentType})> files,
    List<String> keepFileKeys = const <String>[],
  }) async {}

  @override
  Future<void> submitHomeworkScan({
    required int assignmentId,
    String? textContent,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {}

  @override
  Future<void> submitHomeworkText({
    required int assignmentId,
    required String textContent,
  }) async {}

  @override
  Future<CohortLearningFeedbackItem> submitLearningFeedback({
    required int courseId,
    required String topic,
    required String message,
    int? courseSessionId,
    required String idempotencyKey,
    Uint8List? evidenceBytes,
    String? evidenceFileName,
    String? evidenceContentType,
  }) => throw UnimplementedError();

  @override
  Future<CohortMentorReview?> submitMentorReview({
    required int courseId,
    required int mentorId,
    required int rating,
    required String comment,
  }) async => null;

  @override
  Future<CohortMentorReview?> updateMentorReview({
    required int courseId,
    required int reviewId,
    required int mentorId,
    required int rating,
    required String comment,
  }) async => null;

  @override
  Future<void> withdrawCohortTransfer(int requestId) async {}
}
