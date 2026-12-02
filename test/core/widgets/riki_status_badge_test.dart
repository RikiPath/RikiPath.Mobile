import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_status_badge.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: child)),
      );

  group('RikiStatusBadge domain contracts (STATUS_COLOR_MATRIX)', () {
    test('resolveColors aligns with Sakura V3.1 tokens.css', () {
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.brand).fg, AppColors.brandStrong);
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.success).fg, AppColors.success);
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.warning).fg, AppColors.warningText);
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.orange).fg, AppColors.orangeText);
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.danger).fg, AppColors.error);
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.info).fg, AppColors.info);
      expect(RikiStatusBadge.resolveColors(RikiStatusTone.neutral).fg, AppColors.textSecondary);
    });

    testWidgets('classLifecycle maps statuses and simplifies Learner Full -> Recruiting', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RikiStatusBadge.classLifecycle(RikiClassLifecycleStatus.recruiting),
              RikiStatusBadge.classLifecycle(RikiClassLifecycleStatus.full),
              RikiStatusBadge.classLifecycle(
                RikiClassLifecycleStatus.full,
                isLearnerCard: true,
              ),
              RikiStatusBadge.classLifecycle(RikiClassLifecycleStatus.open),
              RikiStatusBadge.classLifecycle(RikiClassLifecycleStatus.completed),
            ],
          ),
        ),
      );

      expect(find.text('Lớp đang tuyển sinh'), findsNWidgets(2));
      expect(find.text('Lớp đã đủ sĩ số'), findsOneWidget);
      expect(find.text('Lớp đang mở'), findsOneWidget);
      expect(find.text('Lớp đã hoàn thành'), findsOneWidget);
    });

    testWidgets('sessionLifecycle uses Backend InProgress -> Đang mở without clock inference', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RikiStatusBadge.sessionLifecycle(
                RikiSessionLifecycleStatus.fromCode('NotStarted'),
              ),
              RikiStatusBadge.sessionLifecycle(
                RikiSessionLifecycleStatus.fromCode('InProgress'),
              ),
              RikiStatusBadge.sessionLifecycle(
                RikiSessionLifecycleStatus.fromCode('Completed'),
              ),
              RikiStatusBadge.sessionLifecycle(
                RikiSessionLifecycleStatus.fromCode('Cancelled'),
              ),
              RikiStatusBadge.sessionLifecycle(
                RikiSessionLifecycleStatus.fromCode('Rescheduled'),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Chưa đến lịch'), findsOneWidget);
      expect(find.text('Đang mở'), findsOneWidget);
      expect(find.text('Đã hoàn thành'), findsOneWidget);
      expect(find.text('Đã hủy'), findsOneWidget);
      expect(find.text('Đã đổi lịch'), findsOneWidget);
    });

    testWidgets('homework, classQuiz, attendance, payment, feedback, complaint, retake, jlptLevel render expected labels', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              RikiStatusBadge.homework(RikiHomeworkStatus.notSubmitted),
              RikiStatusBadge.homework(RikiHomeworkStatus.submitted),
              RikiStatusBadge.homework(RikiHomeworkStatus.graded),
              RikiStatusBadge.homework(RikiHomeworkStatus.overdue),
              RikiStatusBadge.classQuiz(RikiClassQuizStatus.inProgress),
              RikiStatusBadge.attendance(RikiAttendanceStatus.awaitingSupplement),
              RikiStatusBadge.payment(RikiPaymentStatus.paidUnderReview),
              RikiStatusBadge.enrollment(RikiEnrollmentStatus.enrolled),
              RikiStatusBadge.feedback(RikiFeedbackStatus.awaitingResponse),
              RikiStatusBadge.complaint(RikiComplaintStatus.needsInformation),
              RikiStatusBadge.retakeCriterion(RikiRetakeCriterionStatus.indeterminate),
              RikiStatusBadge.retakeRequest(RikiRetakeRequestStatus.approved),
              RikiStatusBadge.jlptLevel('n2'),
            ],
          ),
        ),
      );

      expect(find.text('Chưa nộp'), findsOneWidget);
      expect(find.text('Đã nộp'), findsOneWidget);
      expect(find.text('Đã chấm'), findsOneWidget);
      expect(find.text('Quá hạn'), findsOneWidget);
      expect(find.text('Đang làm'), findsOneWidget);
      expect(find.text('Chờ Giáo viên bổ sung'), findsOneWidget);
      expect(find.text('Đang đối soát'), findsOneWidget);
      expect(find.text('Đã đăng ký'), findsOneWidget);
      expect(find.text('Chờ phản hồi'), findsOneWidget);
      expect(find.text('Cần bổ sung'), findsOneWidget);
      expect(find.text('Chưa xác định'), findsOneWidget);
      expect(find.text('Đã phê duyệt'), findsOneWidget);
      expect(find.text('N2'), findsOneWidget);
    });
  });

  group('RikiCountBadge contracts', () {
    testWidgets('hides when zero unless showZero is true, caps at maxDisplay+', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RikiCountBadge(count: 0),
              RikiCountBadge(count: 0, showZero: true),
              RikiCountBadge(count: 120),
            ],
          ),
        ),
      );

      expect(find.text('0'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      final badge99 = tester.widget<Container>(
        find.ancestor(of: find.text('99+'), matching: find.byType(Container)).first,
      );
      expect((badge99.decoration! as BoxDecoration).color, AppColors.countBadge);
    });
  });
}
