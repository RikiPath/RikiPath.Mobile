import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';

/// Semantic badge tones aligned with Web `STATUS_COLOR_MATRIX.md`.
enum RikiStatusTone {
  brand,
  success,
  warning,
  orange,
  danger,
  info,
  neutral,
}

/// Class lifecycle presentation derived from Backend flags (never device clock).
enum RikiClassLifecycleStatus {
  recruiting,
  full,
  open,
  completed;

  static RikiClassLifecycleStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'completed' => completed,
      'open' || 'active' || 'inprogress' => open,
      'full' => full,
      _ => recruiting,
    };
  }
}

/// Group class session lifecycle (`InProgress` = Đang mở, never inferred from clock).
enum RikiSessionLifecycleStatus {
  notStarted,
  live,
  completed,
  cancelled,
  rescheduled;

  static RikiSessionLifecycleStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'inprogress' || 'live' || 'open' => live,
      'completed' || 'finished' => completed,
      'cancelled' || 'canceled' => cancelled,
      'rescheduled' => rescheduled,
      _ => notStarted,
    };
  }
}

/// Per-learner homework state derived strictly from Backend fields.
enum RikiHomeworkStatus {
  notSubmitted,
  submitted,
  graded,
  overdue,
}

/// Per-learner in-class quiz state derived strictly from Backend fields.
enum RikiClassQuizStatus {
  notStarted,
  inProgress,
  completed,
  overdue;

  static RikiClassQuizStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'inprogress' || 'started' => inProgress,
      'completed' || 'submitted' || 'graded' => completed,
      'overdue' || 'expired' => overdue,
      _ => notStarted,
    };
  }
}

/// Enrollment state for Learner study courses.
enum RikiEnrollmentStatus {
  enrolled,
  pendingPayment,
  cancelled,
}

/// Payment status aligned with Web `STATUS_COLOR_MATRIX.md` §2.4.
enum RikiPaymentStatus {
  paid,
  pending,
  paidUnderReview,
  failed,
  expired,
  refunded;

  static RikiPaymentStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'paid' || 'completed' || 'success' => paid,
      'paidunderreview' => paidUnderReview,
      'failed' => failed,
      'expired' => expired,
      'refunded' => refunded,
      _ => pending,
    };
  }
}

/// Attendance status aligned with Web `STATUS_COLOR_MATRIX.md` §2.4.1.
enum RikiAttendanceStatus {
  present,
  absent,
  unmarked,
  awaitingSupplement,
  excusedAbsent,
  late;

  static RikiAttendanceStatus? fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'present' => present,
      'absent' => absent,
      'unmarked' || 'scheduled' => unmarked,
      'awaitingsupplement' => awaitingSupplement,
      'excusedabsent' => excusedAbsent,
      'late' => late,
      _ => null,
    };
  }
}

/// Roadmap / lesson completion status.
enum RikiRoadmapStepStatus {
  completed,
  current,
  needsReview,
  locked;

  static RikiRoadmapStepStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'completed' || 'done' => completed,
      'current' || 'inprogress' => current,
      'needsreview' || 'review' => needsReview,
      _ => locked,
    };
  }
}

/// Cohort private feedback status.
enum RikiFeedbackStatus {
  awaitingResponse,
  responded;

  static RikiFeedbackStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'responded' => responded,
      _ => awaitingResponse,
    };
  }
}

/// Cohort complaint status aligned with Web `STATUS_COLOR_MATRIX.md`.
enum RikiComplaintStatus {
  open,
  underReview,
  needsInformation,
  resolved,
  rejected,
  withdrawn;

  static RikiComplaintStatus fromCode(String? code) {
    return switch ((code ?? '').trim().toLowerCase()) {
      'underreview' => underReview,
      'needsinformation' => needsInformation,
      'resolved' => resolved,
      'rejected' => rejected,
      'withdrawn' => withdrawn,
      _ => open,
    };
  }
}

/// Retake eligibility criterion & request status.
enum RikiRetakeCriterionStatus { met, notMet, indeterminate }

enum RikiRetakeRequestStatus { pending, approved, rejected }

/// Shared status pill badge aligned with Web `Badge` and `STATUS_COLOR_MATRIX.md`.
class RikiStatusBadge extends StatelessWidget {
  const RikiStatusBadge({
    required this.label,
    this.tone = RikiStatusTone.neutral,
    this.color,
    this.backgroundColor,
    this.borderColor,
    this.icon,
    this.showDot = false,
    super.key,
  });

  factory RikiStatusBadge.classLifecycle(
    RikiClassLifecycleStatus status, {
    bool isLearnerCard = false,
    Key? key,
  }) {
    final effective =
        (isLearnerCard && status == RikiClassLifecycleStatus.full)
            ? RikiClassLifecycleStatus.recruiting
            : status;
    return switch (effective) {
      RikiClassLifecycleStatus.recruiting => RikiStatusBadge(
        key: key,
        label: 'Lớp đang tuyển sinh',
        tone: RikiStatusTone.info,
      ),
      RikiClassLifecycleStatus.full => RikiStatusBadge(
        key: key,
        label: 'Lớp đã đủ sĩ số',
        tone: RikiStatusTone.warning,
      ),
      RikiClassLifecycleStatus.open => RikiStatusBadge(
        key: key,
        label: 'Lớp đang mở',
        tone: RikiStatusTone.brand,
      ),
      RikiClassLifecycleStatus.completed => RikiStatusBadge(
        key: key,
        label: 'Lớp đã hoàn thành',
        tone: RikiStatusTone.success,
        icon: Icons.check_circle_outline_rounded,
      ),
    };
  }

  factory RikiStatusBadge.sessionLifecycle(
    RikiSessionLifecycleStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiSessionLifecycleStatus.notStarted => RikiStatusBadge(
        key: key,
        label: 'Chưa đến lịch',
        tone: RikiStatusTone.neutral,
        showDot: true,
      ),
      RikiSessionLifecycleStatus.live => RikiStatusBadge(
        key: key,
        label: 'Đang mở',
        tone: RikiStatusTone.brand,
        showDot: true,
      ),
      RikiSessionLifecycleStatus.completed => RikiStatusBadge(
        key: key,
        label: 'Đã hoàn thành',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiSessionLifecycleStatus.cancelled => RikiStatusBadge(
        key: key,
        label: 'Đã hủy',
        tone: RikiStatusTone.danger,
        icon: Icons.close_rounded,
      ),
      RikiSessionLifecycleStatus.rescheduled => RikiStatusBadge(
        key: key,
        label: 'Đã đổi lịch',
        tone: RikiStatusTone.info,
        icon: Icons.schedule_rounded,
      ),
    };
  }

  factory RikiStatusBadge.homework(
    RikiHomeworkStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiHomeworkStatus.notSubmitted => RikiStatusBadge(
        key: key,
        label: 'Chưa nộp',
        tone: RikiStatusTone.neutral,
      ),
      RikiHomeworkStatus.submitted => RikiStatusBadge(
        key: key,
        label: 'Đã nộp',
        tone: RikiStatusTone.warning,
        icon: Icons.upload_file_rounded,
      ),
      RikiHomeworkStatus.graded => RikiStatusBadge(
        key: key,
        label: 'Đã chấm',
        tone: RikiStatusTone.success,
        icon: Icons.check_circle_outline_rounded,
      ),
      RikiHomeworkStatus.overdue => RikiStatusBadge(
        key: key,
        label: 'Quá hạn',
        tone: RikiStatusTone.danger,
        icon: Icons.error_outline_rounded,
      ),
    };
  }

  factory RikiStatusBadge.classQuiz(
    RikiClassQuizStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiClassQuizStatus.notStarted => RikiStatusBadge(
        key: key,
        label: 'Chưa làm',
        tone: RikiStatusTone.neutral,
      ),
      RikiClassQuizStatus.inProgress => RikiStatusBadge(
        key: key,
        label: 'Đang làm',
        tone: RikiStatusTone.brand,
      ),
      RikiClassQuizStatus.completed => RikiStatusBadge(
        key: key,
        label: 'Đã hoàn thành',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiClassQuizStatus.overdue => RikiStatusBadge(
        key: key,
        label: 'Quá hạn',
        tone: RikiStatusTone.danger,
      ),
    };
  }

  factory RikiStatusBadge.enrollment(
    RikiEnrollmentStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiEnrollmentStatus.enrolled => RikiStatusBadge(
        key: key,
        label: 'Đã đăng ký',
        tone: RikiStatusTone.success,
        icon: Icons.check_circle_outline_rounded,
      ),
      RikiEnrollmentStatus.pendingPayment => RikiStatusBadge(
        key: key,
        label: 'Chờ thanh toán',
        tone: RikiStatusTone.warning,
        icon: Icons.schedule_rounded,
      ),
      RikiEnrollmentStatus.cancelled => RikiStatusBadge(
        key: key,
        label: 'Đã hủy',
        tone: RikiStatusTone.neutral,
      ),
    };
  }

  factory RikiStatusBadge.payment(
    RikiPaymentStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiPaymentStatus.paid => RikiStatusBadge(
        key: key,
        label: 'Đã thanh toán',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiPaymentStatus.pending => RikiStatusBadge(
        key: key,
        label: 'Chờ thanh toán',
        tone: RikiStatusTone.warning,
        icon: Icons.schedule_rounded,
      ),
      RikiPaymentStatus.paidUnderReview => RikiStatusBadge(
        key: key,
        label: 'Đang đối soát',
        tone: RikiStatusTone.warning,
      ),
      RikiPaymentStatus.failed => RikiStatusBadge(
        key: key,
        label: 'Thất bại',
        tone: RikiStatusTone.danger,
        icon: Icons.close_rounded,
      ),
      RikiPaymentStatus.expired => RikiStatusBadge(
        key: key,
        label: 'Hết hạn',
        tone: RikiStatusTone.neutral,
      ),
      RikiPaymentStatus.refunded => RikiStatusBadge(
        key: key,
        label: 'Đã hoàn tiền',
        tone: RikiStatusTone.info,
      ),
    };
  }

  factory RikiStatusBadge.attendance(
    RikiAttendanceStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiAttendanceStatus.present => RikiStatusBadge(
        key: key,
        label: 'Có mặt',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiAttendanceStatus.absent => RikiStatusBadge(
        key: key,
        label: 'Vắng mặt',
        tone: RikiStatusTone.danger,
        icon: Icons.close_rounded,
      ),
      RikiAttendanceStatus.unmarked => RikiStatusBadge(
        key: key,
        label: 'Chưa điểm danh',
        tone: RikiStatusTone.neutral,
      ),
      RikiAttendanceStatus.awaitingSupplement => RikiStatusBadge(
        key: key,
        label: 'Chờ Giáo viên bổ sung',
        tone: RikiStatusTone.neutral,
      ),
      RikiAttendanceStatus.excusedAbsent => RikiStatusBadge(
        key: key,
        label: 'Vắng có phép',
        tone: RikiStatusTone.warning,
      ),
      RikiAttendanceStatus.late => RikiStatusBadge(
        key: key,
        label: 'Đi muộn',
        tone: RikiStatusTone.warning,
      ),
    };
  }

  factory RikiStatusBadge.roadmapStep(
    RikiRoadmapStepStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiRoadmapStepStatus.completed => RikiStatusBadge(
        key: key,
        label: 'Hoàn thành',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiRoadmapStepStatus.current => RikiStatusBadge(
        key: key,
        label: 'Đang học',
        tone: RikiStatusTone.brand,
        showDot: true,
      ),
      RikiRoadmapStepStatus.needsReview => RikiStatusBadge(
        key: key,
        label: 'Cần ôn tập',
        tone: RikiStatusTone.warning,
        icon: Icons.refresh_rounded,
      ),
      RikiRoadmapStepStatus.locked => RikiStatusBadge(
        key: key,
        label: 'Chưa mở khóa',
        tone: RikiStatusTone.neutral,
        icon: Icons.lock_outline_rounded,
      ),
    };
  }

  factory RikiStatusBadge.feedback(
    RikiFeedbackStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiFeedbackStatus.awaitingResponse => RikiStatusBadge(
        key: key,
        label: 'Chờ phản hồi',
        tone: RikiStatusTone.warning,
      ),
      RikiFeedbackStatus.responded => RikiStatusBadge(
        key: key,
        label: 'Đã phản hồi',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
    };
  }

  factory RikiStatusBadge.complaint(
    RikiComplaintStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiComplaintStatus.open => RikiStatusBadge(
        key: key,
        label: 'Mới tạo',
        tone: RikiStatusTone.warning,
      ),
      RikiComplaintStatus.underReview => RikiStatusBadge(
        key: key,
        label: 'Đang xem xét',
        tone: RikiStatusTone.info,
      ),
      RikiComplaintStatus.needsInformation => RikiStatusBadge(
        key: key,
        label: 'Cần bổ sung',
        tone: RikiStatusTone.orange,
      ),
      RikiComplaintStatus.resolved => RikiStatusBadge(
        key: key,
        label: 'Đã xử lý',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiComplaintStatus.rejected => RikiStatusBadge(
        key: key,
        label: 'Từ chối',
        tone: RikiStatusTone.danger,
        icon: Icons.close_rounded,
      ),
      RikiComplaintStatus.withdrawn => RikiStatusBadge(
        key: key,
        label: 'Đã rút',
        tone: RikiStatusTone.neutral,
      ),
    };
  }

  factory RikiStatusBadge.retakeCriterion(
    RikiRetakeCriterionStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiRetakeCriterionStatus.met => RikiStatusBadge(
        key: key,
        label: 'Đạt',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiRetakeCriterionStatus.notMet => RikiStatusBadge(
        key: key,
        label: 'Chưa đạt',
        tone: RikiStatusTone.danger,
        icon: Icons.close_rounded,
      ),
      RikiRetakeCriterionStatus.indeterminate => RikiStatusBadge(
        key: key,
        label: 'Chưa xác định',
        tone: RikiStatusTone.neutral,
      ),
    };
  }

  factory RikiStatusBadge.retakeRequest(
    RikiRetakeRequestStatus status, {
    Key? key,
  }) {
    return switch (status) {
      RikiRetakeRequestStatus.pending => RikiStatusBadge(
        key: key,
        label: 'Chờ xét duyệt',
        tone: RikiStatusTone.warning,
      ),
      RikiRetakeRequestStatus.approved => RikiStatusBadge(
        key: key,
        label: 'Đã phê duyệt',
        tone: RikiStatusTone.success,
        icon: Icons.check_rounded,
      ),
      RikiRetakeRequestStatus.rejected => RikiStatusBadge(
        key: key,
        label: 'Từ chối',
        tone: RikiStatusTone.danger,
        icon: Icons.close_rounded,
      ),
    };
  }

  factory RikiStatusBadge.jlptLevel(String code, {Key? key}) {
    return RikiStatusBadge(
      key: key,
      label: code.trim().toUpperCase(),
      tone: RikiStatusTone.brand,
    );
  }

  final String label;
  final RikiStatusTone tone;
  final Color? color;
  final Color? backgroundColor;
  final Color? borderColor;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveColors(tone);
    final fg = color ?? resolved.fg;
    final bg = backgroundColor ??
        (color != null ? color!.withValues(alpha: 0.12) : resolved.bg);
    final border = borderColor ??
        (color != null ? color!.withValues(alpha: 0.28) : resolved.border);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: resolved.dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ] else if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static ({Color fg, Color bg, Color border, Color dot}) resolveColors(
    RikiStatusTone tone,
  ) {
    return switch (tone) {
      RikiStatusTone.brand => (
        fg: AppColors.brandStrong,
        bg: AppColors.brandTint,
        border: AppColors.brandBorder,
        dot: AppColors.brandPrimary,
      ),
      RikiStatusTone.success => (
        fg: AppColors.success,
        bg: AppColors.successBackground,
        border: AppColors.successBorder,
        dot: const Color(0xFF16A34A),
      ),
      RikiStatusTone.warning => (
        fg: AppColors.warningText,
        bg: AppColors.warningBackground,
        border: AppColors.warningBorder,
        dot: AppColors.warningAccent,
      ),
      RikiStatusTone.orange => (
        fg: AppColors.orangeText,
        bg: AppColors.orangeBackground,
        border: AppColors.orangeBorder,
        dot: const Color(0xFFEA580C),
      ),
      RikiStatusTone.danger => (
        fg: AppColors.error,
        bg: AppColors.errorBackground,
        border: AppColors.errorBorder,
        dot: const Color(0xFFDC2626),
      ),
      RikiStatusTone.info => (
        fg: AppColors.info,
        bg: AppColors.infoBackground,
        border: AppColors.infoBorder,
        dot: AppColors.info,
      ),
      RikiStatusTone.neutral => (
        fg: AppColors.textSecondary,
        bg: AppColors.surfaceMuted,
        border: AppColors.border,
        dot: AppColors.textMuted,
      ),
    };
  }
}

/// Solid unread/pending counter pill aligned with Web `CountBadge` (`#D63F30`).
/// Automatically hides when [count] <= 0 unless [showZero] is true (which renders neutral pill).
class RikiCountBadge extends StatelessWidget {
  const RikiCountBadge({
    required this.count,
    this.maxDisplay = 99,
    this.inverted = false,
    this.showZero = false,
    super.key,
  });

  final int count;
  final int maxDisplay;
  final bool inverted;
  final bool showZero;

  @override
  Widget build(BuildContext context) {
    if (count <= 0 && !showZero) return const SizedBox.shrink();
    final label = count > maxDisplay ? '$maxDisplay+' : '$count';
    final isNeutralZero = count <= 0 && showZero;
    final bg = isNeutralZero
        ? AppColors.surfaceMutedStrong
        : (inverted ? AppColors.surfacePrimary : AppColors.countBadge);
    final fg = isNeutralZero
        ? AppColors.textSecondary
        : (inverted ? AppColors.countBadge : Colors.white);
    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ).copyWith(color: fg),
        ),
      ),
    );
  }
}
