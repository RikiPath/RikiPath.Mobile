import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/calendar/application/learner_calendar_controller.dart';
import 'package:rikipath_mobile/features/calendar/domain/sakura_calendar_models.dart';
import 'package:rikipath_mobile/features/practice/data/daily_review_api_paths.dart';
import 'package:rikipath_mobile/features/profile/data/user_profile_api_paths.dart';

import '../../support/test_auth_session.dart';

class _RecordingCalendarApiClient extends ApiClient {
  _RecordingCalendarApiClient({
    this.withExamDate = true,
    this.homeworkItems = const <Map<String, Object?>>[],
    this.throwOnProfile = false,
  }) : super(Dio(), const ApiErrorMapper());

  final bool withExamDate;
  final List<Map<String, Object?>> homeworkItems;
  final bool throwOnProfile;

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
    if (path == '/api/homework') {
      return _ok(path, homeworkItems);
    }
    if (path == UserProfileApiPaths.me) {
      if (throwOnProfile) {
        throw DioException(
          requestOptions: RequestOptions(path: path),
          type: DioExceptionType.connectionError,
        );
      }
      return _ok(path, <String, Object?>{
        'userId': 42,
        'email': 'learner@example.com',
        'fullName': 'Hoc Vien',
        'avatarUrl': null,
        'role': 'Learner',
        'isEmailVerified': true,
        'targetJlptLevelId': 3,
        'targetJlptLevelName': 'N3',
        'dailyStudyMinutes': 45,
        'targetExamDate': withExamDate ? '2026-12-06T00:00:00Z' : null,
        'emailNotificationsEnabled': true,
        'systemNotificationsEnabled': true,
      });
    }
    if (path == DailyReviewApiPaths.queue) {
      return _ok(path, <String, Object?>{'totalDue': 3, 'items': <Object?>[]});
    }
    if (path == DailyReviewApiPaths.summary) {
      final now = DateTime.now();
      final todayKey =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowKey =
          '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
      return _ok(path, <String, Object?>{
        'totalCards': 20,
        'dueTodayCount': 3,
        'preferredReviewMode': 'flip',
        'dailyNewLimit': 20,
        'dailyReviewLimit': 100,
        'forecastNext7Days': <Object?>[
          <String, Object?>{'date': todayKey, 'label': 'Hôm nay', 'dueCount': 3},
          <String, Object?>{'date': tomorrowKey, 'label': 'Ngày mai', 'dueCount': 5},
          <String, Object?>{'date': '2026-12-30', 'label': 'Rỗng', 'dueCount': 0},
        ],
      });
    }
    throw UnimplementedError('Unexpected GET $path');
  }
}

void main() {
  group('LearnerCalendar V2 4-source parity', () {
    test(
      'learnerCalendarHomeworkEventsProvider maps due assignments and skips null dueAt',
      () async {
        final client = _RecordingCalendarApiClient(
          homeworkItems: const <Map<String, Object?>>[
            <String, Object?>{
              'id': 11,
              'title': 'Bài Kanji Tuần 1',
              'status': 'Assigned',
              'assignmentScope': 'CohortCommon',
              'cohortId': 10,
              'cohortName': 'Lớp N3 Tối',
              'dueAt': '2026-12-10T12:00:00Z',
            },
            <String, Object?>{
              'id': 12,
              'title': 'Bài Ngữ pháp Tuần 1',
              'status': 'Submitted',
              'assignmentScope': 'CohortCommon',
              'cohortId': 10,
              'cohortName': 'Lớp N3 Tối',
              'dueAt': '2026-12-11T12:00:00Z',
            },
            <String, Object?>{
              'id': 13,
              'title': 'Bài Đọc hiểu Tuần 2',
              'status': 'Graded',
              'assignmentScope': 'CohortCommon',
              'cohortId': 10,
              'cohortName': 'Lớp N3 Tối',
              'dueAt': '2026-12-12T12:00:00Z',
            },
            <String, Object?>{
              'id': 14,
              'title': 'Bài không có hạn nộp',
              'status': 'Assigned',
              'assignmentScope': 'CohortCommon',
              'cohortId': 10,
            },
          ],
        );

        final container = ProviderContainer(
          overrides: [
            authSessionControllerProvider.overrideWith(
              (_) => createTestAuthSession(),
            ),
            apiClientProvider.overrideWithValue(client),
          ],
        );
        addTearDown(container.dispose);

        final events = await container.read(
          learnerCalendarHomeworkEventsProvider.future,
        );
        expect(events, hasLength(3));
        expect(events[0].type, SakuraCalendarEventType.homeworkDeadline);
        expect(events[0].title, 'Hạn BTVN: Bài Kanji Tuần 1');
        expect(events[0].statusLabel, 'Cần nộp');
        expect(events[0].navigationTarget, 'homework');
        expect(events[1].statusLabel, 'Đã nộp');
        expect(events[2].statusLabel, 'Đã chấm');
      },
    );

    test(
      'learnerCalendarHomeworkEventsProvider degrades cleanly to empty without apiClientProvider',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final events = await container.read(
          learnerCalendarHomeworkEventsProvider.future,
        );
        expect(events, isEmpty);
      },
    );

    test(
      'learnerCalendarExamEventsProvider maps targetExamDate and handles missing date or error safely',
      () async {
        final withExam = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(_RecordingCalendarApiClient()),
          ],
        );
        addTearDown(withExam.dispose);

        final examEvents = await withExam.read(
          learnerCalendarExamEventsProvider.future,
        );
        expect(examEvents, hasLength(1));
        expect(examEvents.single.type, SakuraCalendarEventType.examDate);
        expect(examEvents.single.title, 'Kỳ thi mục tiêu N3');
        expect(examEvents.single.statusLabel, 'Ngày thi JLPT');
        expect(examEvents.single.navigationTarget, 'jlptGoal');
        expect(examEvents.single.isAllDay, isTrue);

        final withoutExam = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(
              _RecordingCalendarApiClient(withExamDate: false),
            ),
          ],
        );
        addTearDown(withoutExam.dispose);
        expect(
          await withoutExam.read(learnerCalendarExamEventsProvider.future),
          isEmpty,
        );

        final errored = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(
              _RecordingCalendarApiClient(throwOnProfile: true),
            ),
          ],
        );
        addTearDown(errored.dispose);
        expect(
          await errored.read(learnerCalendarExamEventsProvider.future),
          isEmpty,
        );
      },
    );

    test(
      'learnerCalendarSrsEventsProvider merges SrsV2Repository forecastNext7Days without duplicating today',
      () async {
        final container = ProviderContainer(
          overrides: [
            apiClientProvider.overrideWithValue(_RecordingCalendarApiClient()),
          ],
        );
        addTearDown(container.dispose);

        final events = await container.read(
          learnerCalendarSrsEventsProvider.future,
        );
        expect(events, hasLength(2));
        expect(events.first.sourceProvider, 'dailyReviewRepositoryProvider');
        expect(events.first.title, '3 thẻ cần ôn');
        expect(events.last.sourceProvider, 'srsV2Summary');
        expect(events.last.title, 'Dự kiến 5 thẻ SRS');
        expect(events.last.navigationTarget, 'dailyReview');
      },
    );

    test(
      'SakuraCalendarEventType uses Learner-safe labels for homework, exam, and open cohorts',
      () {
        expect(SakuraCalendarEventType.availableSlot.labelVi, 'Lịch lớp sắp mở');
        expect(
          SakuraCalendarEventType.availableSlot.labelVi.toLowerCase(),
          isNot(contains('mentor')),
        );
        expect(SakuraCalendarEventType.homeworkDeadline.labelVi, 'Hạn nộp bài tập');
        expect(SakuraCalendarEventType.examDate.labelVi, 'Ngày thi JLPT');
      },
    );
  });
}
