import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/features/calendar/domain/sakura_calendar_models.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_workspace_v2.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/meeting/domain/meeting_models.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

final learnerCalendarEventsProvider =
    FutureProvider.autoDispose<List<SakuraCalendarEvent>>((ref) async {
      final courses = await ref
          .watch(learnerMyCoursesProvider.future)
          .timeout(const Duration(seconds: 10));

      final events = <SakuraCalendarEvent>[];

      for (final course in courses) {
        if (course.status == 'Cancelled') continue;
        final sessionMinutes =
            course.sessionMinutes > 0 ? course.sessionMinutes : 90;

        for (final session in course.sessions) {
          final start = session.scheduledAt.toLocal();
          final end = start.add(Duration(minutes: sessionMinutes));

          final (status, statusText) = switch (session.status) {
            'Completed' || 'Present' => (
              MentorMeetingStatus.completed,
              'Đã hoàn thành',
            ),
            'Cancelled' => (MentorMeetingStatus.cancelled, 'Đã hủy'),
            _ => (MentorMeetingStatus.accepted, 'Đã lên lịch'),
          };

          events.add(
            SakuraCalendarEvent(
              id: 'cohort_course_${course.id}_session_${session.id}',
              title: '${course.name} · Buổi ${session.number}',
              subtitle:
                  course.level.isNotEmpty ? 'JLPT ${course.level}' : null,
              startTime: start,
              endTime: end,
              type: SakuraCalendarEventType.consultation,
              status: status,
              statusLabel: statusText,
              participantName: course.mentorName,
              participantRole: 'Giáo viên hướng dẫn',
              jlptLevel: course.level.isNotEmpty ? 'JLPT ${course.level}' : null,
              meetingLink: session.meetingUrl,
              roomId: session.roomId,
              bookingId: course.id,
              sourceProvider: 'learnerMyCoursesProvider',
              sourceEntityId: '${course.id}:${session.id}',
              notes: 'Vui lòng vào phòng học nhóm đúng giờ.',
            ),
          );
        }
      }

      events.sort((a, b) => a.startTime.compareTo(b.startTime));
      return events;
    }, retry: (_, _) => null);

/// Aggregates today's SRS queue and (when SrsV2Repository is wired) upcoming forecast days.
final learnerCalendarSrsEventsProvider =
    FutureProvider.autoDispose<List<SakuraCalendarEvent>>((ref) async {
      final repo = ref.watch(dailyReviewRepositoryProvider);
      final queue = await repo
          .loadDailyQueue()
          .timeout(const Duration(seconds: 10));
      final now = DateTime.now();
      final events = <SakuraCalendarEvent>[];
      if (queue.totalDue > 0) {
        events.add(
          SakuraCalendarEvent(
            id: 'srs_${now.year}_${now.month}_${now.day}',
            title: '${queue.totalDue} thẻ cần ôn',
            startTime: DateTime(now.year, now.month, now.day),
            endTime: DateTime(now.year, now.month, now.day + 1),
            type: SakuraCalendarEventType.srsReview,
            statusLabel: 'Đến hạn hôm nay',
            isAllDay: true,
            sourceProvider: 'dailyReviewRepositoryProvider',
            navigationTarget: 'dailyReview',
          ),
        );
      }

      if (repo is SrsV2Repository) {
        try {
          final summary = await (repo as SrsV2Repository).loadSummary().timeout(
            const Duration(seconds: 8),
          );
          final todayKey =
              '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
          for (final f in summary.forecastNext7Days) {
            if (f.dueCount <= 0 || f.date == todayKey) continue;
            final parsed = DateTime.tryParse(f.date);
            if (parsed == null) continue;
            events.add(
              SakuraCalendarEvent(
                id: 'srs_forecast_${f.date}',
                title: 'Dự kiến ${f.dueCount} thẻ SRS',
                startTime: DateTime(parsed.year, parsed.month, parsed.day),
                endTime: DateTime(parsed.year, parsed.month, parsed.day + 1),
                type: SakuraCalendarEventType.srsReview,
                statusLabel: 'Dự kiến đến hạn',
                isAllDay: true,
                sourceProvider: 'srsV2Summary',
                navigationTarget: 'dailyReview',
              ),
            );
          }
        } catch (_) {}
      }
      return events;
    }, retry: (_, _) => null);

/// Aggregates homework deadlines across cohorts for the signed-in Learner.
final learnerCalendarHomeworkEventsProvider =
    FutureProvider.autoDispose<List<SakuraCalendarEvent>>((ref) async {
      CohortWorkspaceV2Repository? v2Repo;
      try {
        v2Repo = ref.watch(cohortWorkspaceV2RepositoryProvider);
      } catch (_) {
        return const <SakuraCalendarEvent>[];
      }
      if (v2Repo == null) return const <SakuraCalendarEvent>[];

      final list = await v2Repo.fetchAllHomework().timeout(
        const Duration(seconds: 10),
      );
      final events = <SakuraCalendarEvent>[];
      for (final hw in list) {
        final due = hw.dueAt?.toLocal();
        if (due == null) continue;
        final start = due.subtract(const Duration(minutes: 30));
        events.add(
          SakuraCalendarEvent(
            id: 'homework_due_${hw.id}',
            title: 'Hạn BTVN: ${hw.title}',
            subtitle: hw.cohortName,
            startTime: start,
            endTime: due,
            type: SakuraCalendarEventType.homeworkDeadline,
            statusLabel: hw.status == 'Graded'
                ? 'Đã chấm'
                : (hw.status == 'Submitted' ? 'Đã nộp' : 'Cần nộp'),
            sourceProvider: 'cohortWorkspaceV2RepositoryProvider',
            sourceEntityId: '${hw.cohortId ?? 0}:${hw.id}',
            navigationTarget: 'homework',
          ),
        );
      }
      return events;
    }, retry: (_, _) => null);

/// Aggregates the Learner's target JLPT exam date from profile settings.
final learnerCalendarExamEventsProvider =
    FutureProvider.autoDispose<List<SakuraCalendarEvent>>((ref) async {
      UserProfile? profile;
      try {
        profile = await ref.watch(userProfileRepositoryProvider).loadProfile();
      } catch (_) {
        return const <SakuraCalendarEvent>[];
      }
      final exam = profile.targetExamDate?.toLocal();
      if (exam == null) return const <SakuraCalendarEvent>[];
      final level = profile.targetJlptLevelName ?? 'JLPT';
      return <SakuraCalendarEvent>[
        SakuraCalendarEvent(
          id: 'jlpt_exam_${exam.year}_${exam.month}_${exam.day}',
          title: 'Kỳ thi mục tiêu $level',
          startTime: DateTime(exam.year, exam.month, exam.day),
          endTime: DateTime(exam.year, exam.month, exam.day + 1),
          type: SakuraCalendarEventType.examDate,
          statusLabel: 'Ngày thi JLPT',
          jlptLevel: level,
          isAllDay: true,
          sourceProvider: 'userProfileRepositoryProvider',
          navigationTarget: 'jlptGoal',
        ),
      ];
    }, retry: (_, _) => null);

/// Lộ trình hiện không có ngày học dự kiến; chỉ hiển thị mốc hoàn thành thật.
final learnerCalendarLearningEventsProvider =
    FutureProvider.autoDispose<List<SakuraCalendarEvent>>((ref) async {
      final path = await ref
          .watch(learningPathControllerProvider.future)
          .timeout(const Duration(seconds: 10));
      if (path == null) return const [];
      return [
        for (final day in path.dailySchedules)
          if (day.completedAt != null)
            SakuraCalendarEvent(
              id: 'learning_${path.pathId ?? path.userId}_${day.day}',
              title: 'Đã học: ${day.title}',
              subtitle: day.focus,
              startTime: day.completedAt!.toLocal(),
              endTime: day.completedAt!.toLocal().add(
                const Duration(minutes: 1),
              ),
              type: SakuraCalendarEventType.learningPlan,
              statusLabel: 'Đã hoàn thành',
              sourceProvider: 'learningPathControllerProvider',
              sourceEntityId: '${path.pathId ?? path.userId}:${day.day}',
              navigationTarget: 'learnRoadmap',
            ),
      ];
    }, retry: (_, _) => null);
