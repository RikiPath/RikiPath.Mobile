import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_operations.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_competency_tab.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_complaint_section.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_completion_summary_card.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_homework_card.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_learning_feedback_section.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_mentor_review_section.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_payment_status_card.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_quizzes_section.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_transfer_section.dart';

class LearnerCohortDetailScreen extends ConsumerStatefulWidget {
  const LearnerCohortDetailScreen({required this.courseId, super.key});

  final int courseId;

  @override
  ConsumerState<LearnerCohortDetailScreen> createState() =>
      _LearnerCohortDetailScreenState();
}

class _LearnerCohortDetailScreenState
    extends ConsumerState<LearnerCohortDetailScreen>
    with WidgetsBindingObserver {
  static const List<String> _tabLabels = <String>[
    'Tổng quan',
    'Lịch học',
    'Bài tập',
    'Điểm danh',
    'Năng lực',
    'Đánh giá',
    'Hỗ trợ',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final courses = ref.read(learnerMyCoursesProvider).value;
    final awaiting =
        courses?.any((c) => c.id == widget.courseId && c.isAwaitingPayment) ??
        false;
    if (awaiting) ref.invalidate(learnerMyCoursesProvider);
  }

  final TextEditingController _retakeReasonController = TextEditingController();
  DateTime _examDate = DateTime.now().subtract(const Duration(days: 14));
  DateTime _resultPublishedDate =
      DateTime.now().subtract(const Duration(days: 3));
  ({Uint8List bytes, String name, String mime})? _retakeEvidence;

  static const int _maxUploadBytes = 10 * 1024 * 1024;
  bool _cancellingEnrollment = false;
  bool _conflictLocked = false;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _retakeReasonController.dispose();
    super.dispose();
  }

  void _triggerConflictLock() {
    if (!mounted) return;
    setState(() => _conflictLocked = true);
    ref.read(rikiToastServiceProvider.notifier).warning(
      title: 'Hồ sơ lớp đã khóa chỉnh sửa',
      description: 'Lớp học đã hoàn thành nên chuyển sang chế độ chỉ đọc.',
    );
  }

  static String _courseStatusLabel(String status) => switch (status) {
    'Active' || 'Ready' => 'Đang học',
    'PendingPayment' => 'Chờ thanh toán',
    'Completed' => 'Đã hoàn thành',
    'Cancelled' => 'Đã hủy',
    'PaymentFailed' => 'Thanh toán thất bại',
    'PaymentExpired' => 'Hết hạn giữ chỗ',
    'PaymentReview' => 'Đang xem xét thanh toán',
    'Transferred' => 'Đã chuyển lớp',
    _ => status,
  };

  static String _sessionStatusLabel(String status) => switch (status) {
    'Scheduled' || 'Upcoming' => 'Sắp diễn ra',
    'InProgress' => 'Đang diễn ra',
    'Completed' => 'Đã học',
    'Present' => 'Có mặt',
    'Absent' => 'Vắng',
    'Late' => 'Đi muộn',
    'Excused' || 'ExcusedAbsent' => 'Vắng có phép',
    'Cancelled' || 'CancelledByMentor' => 'Đã hủy',
    _ => status,
  };

  static String _retakeStatusLabel(String status) => switch (status) {
    'Pending' => 'Đang chờ duyệt',
    'Approved' => 'Đã duyệt',
    'Rejected' => 'Bị từ chối',
    _ => status,
  };

  Future<({Uint8List bytes, String name, String mime})?> _pickDocument() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > _maxUploadBytes) {
      if (mounted) {
        ref.read(rikiToastServiceProvider.notifier).error(
          title: 'Tệp quá lớn',
          description: 'Tệp đính kèm tối đa 10MB (PDF/PNG/JPG).',
        );
      }
      return null;
    }
    final name = file.name;
    final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      _ => 'image/jpeg',
    };
    return (bytes: bytes, name: name, mime: mime);
  }

  Future<void> _previewBinaryAttachment({
    required String title,
    required Future<({Uint8List bytes, String contentType})> Function() loader,
  }) async {
    try {
      final file = await runWithAppLoadingOverlay(
        context,
        title: 'Đang tải tệp đính kèm...',
        action: loader,
      );
      if (!mounted) return;
      final isImage = file.contentType.startsWith('image/');
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: isImage
              ? InteractiveViewer(
                  child: Image.memory(
                    file.bytes,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Text(
                      'Không thể hiển thị ảnh xem trước.',
                    ),
                  ),
                )
              : Text(
                  'Tệp ${file.contentType} (${(file.bytes.lengthInBytes / 1024).toStringAsFixed(1)} KB) đã được tải an toàn từ máy chủ.',
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Không thể tải tệp',
        description: appErrorMessage(error, context.l10n),
      );
    }
  }

  Future<void> _submitRetake(LearnerStudyCourseDetail course) async {
    final reason = _retakeReasonController.text.trim();
    if (reason.isEmpty) {
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Thiếu tường trình',
        description: 'Vui lòng nhập lý do/tường trình kết quả thi JLPT chính thức.',
      );
      return;
    }

    try {
      await runWithAppLoadingOverlay<void>(
        context,
        title: 'Đang gửi yêu cầu ôn lại JLPT...',
        action: () => ref
            .read(learnerMyCoursesProvider.notifier)
            .requestJlptRetake(
              courseId: course.id,
              examDate: _examDate,
              resultPublishedAt: _resultPublishedDate,
              reason: reason,
              evidenceBytes: _retakeEvidence?.bytes,
              evidenceFileName: _retakeEvidence?.name,
              evidenceContentType: _retakeEvidence?.mime,
            ),
      );
      if (!mounted) return;
      _retakeReasonController.clear();
      setState(() => _retakeEvidence = null);
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã gửi yêu cầu hỗ trợ thi JLPT.');
    } on ConflictError {
      _triggerConflictLock();
    } catch (error) {
      if (!mounted) return;
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Không thể gửi yêu cầu',
        description: appErrorMessage(error, context.l10n),
      );
    }
  }

  Future<void> _cancelEnrollment(LearnerStudyCourseDetail course) async {
    if (_cancellingEnrollment) return;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy ghi danh cá nhân'),
        content: TextField(
          controller: controller,
          maxLength: 500,
          decoration: const InputDecoration(hintText: 'Lý do hủy (tùy chọn)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Đóng'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Xác nhận hủy'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || !mounted || _cancellingEnrollment) return;

    _cancellingEnrollment = true;
    try {
      await runWithAppLoadingOverlay<void>(
        context,
        title: 'Đang hủy ghi danh cá nhân...',
        action: () => ref
            .read(learnerMyCoursesProvider.notifier)
            .cancelCohortEnrollment(courseId: course.id, reason: reason),
      );
      if (!mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã hủy ghi danh cá nhân.');
    } on ConflictError {
      _triggerConflictLock();
    } catch (error) {
      if (!mounted) return;
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Chưa thể hủy ghi danh',
        description: appErrorMessage(error, context.l10n),
      );
    } finally {
      _cancellingEnrollment = false;
    }
  }

  static const Set<String> _deliveredStatuses = {
    'Present',
    'Absent',
    'Late',
    'Excused',
    'Completed',
    'InProgress',
  };

  bool _courseHasStarted(LearnerStudyCourseDetail course) {
    final now = DateTime.now();
    final startsAt = course.startsAt;
    if (startsAt != null && !startsAt.isAfter(now)) return true;
    return course.sessions.any(
      (s) =>
          _deliveredStatuses.contains(s.status) || !s.scheduledAt.isAfter(now),
    );
  }

  List<({int id, String name})> _complaintMentors(
    LearnerStudyCourseDetail course,
    CohortCompletionSummary? summary,
  ) {
    final byId = <int, String>{
      if (course.mentorId != null && course.mentorName.isNotEmpty)
        course.mentorId!: course.mentorName,
      for (final m in summary?.mentors ?? const <CompletionMentorItem>[])
        if (m.mentorId > 0) m.mentorId: m.mentorName,
    };
    return [for (final e in byId.entries) (id: e.key, name: e.value)];
  }

  bool _isLocked(LearnerStudyCourseDetail course) =>
      _conflictLocked ||
      course.status == 'Completed' ||
      course.status == 'Cancelled';

  Widget _buildHeaderCard(LearnerStudyCourseDetail course) {
    return RikiCard(
      backgroundColor: AppColors.cardWarmWhite,
      borderColor: AppColors.cardBorderMuted,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              RikiStatusBadge(
                label: '${course.level} · ${course.sessionType}',
                color: AppColors.brandPrimary,
              ),
              RikiStatusBadge(
                label: _courseStatusLabel(course.status),
                color: course.status == 'Active'
                    ? AppColors.success
                    : (course.status == 'Cancelled' ||
                              course.status == 'PaymentFailed' ||
                              course.status == 'PaymentExpired'
                          ? AppColors.error
                          : AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(course.name, style: AppTypography.sectionTitle),
          Text(
            'Giáo viên: ${course.mentorName}',
            style: AppTypography.bodySmall,
          ),
          Text(
            'BTVN đạt đúng hạn: ${course.eligibility.passedOnTimeHomework}/${course.eligibility.requiredHomework} · Vắng: ${course.eligibility.absentSessions}/${course.eligibility.countedSessions}',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (course.cohortId != null &&
              course.status == 'Active' &&
              !_courseHasStarted(course)) ...[
            const SizedBox(height: 12),
            RikiSecondaryButton(
              label: 'Hủy ghi danh cá nhân',
              onPressed: () => _cancelEnrollment(course),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildSessionsSection(LearnerStudyCourseDetail course) {
    return [
      Text('Lịch buổi học & Phòng học chung', style: AppTypography.sectionTitle),
      const SizedBox(height: AppSpacing.space2),
      if (course.sessions.isEmpty)
        const Text('Chưa có lịch buổi học được tạo.')
      else
        for (final s in course.sessions) ...[
          RikiCard(
            backgroundColor: Colors.white,
            borderColor: AppColors.cardBorderMuted,
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Buổi ${s.number} · ${DateFormat('dd/MM/yyyy HH:mm').format(s.scheduledAt)}',
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _sessionStatusLabel(s.status),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (s.roomId != null)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () => context.push(
                      AppRoutes.meetingRoom(s.roomId!),
                    ),
                    child: const Text('Vào phòng'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
    ];
  }

  List<Widget> _buildHomeworkSection(
    LearnerStudyCourseDetail course, {
    required bool includeQuizzes,
  }) {
    final cohortId = course.cohortId;
    if (cohortId == null) return const <Widget>[];
    final cohortHwState = ref.watch(learnerCohortHomeworkProvider(cohortId));
    final locked = _isLocked(course);

    return [
      Text('Bài tập nhóm (chung & cá nhân)', style: AppTypography.sectionTitle),
      const SizedBox(height: AppSpacing.space2),
      switch (cohortHwState) {
        AsyncLoading() => const LinearProgressIndicator(),
        AsyncError(:final error) => Row(
          children: [
            Expanded(
              child: Text(
                appErrorMessage(error, context.l10n),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.invalidate(learnerCohortHomeworkProvider(cohortId)),
              child: const Text('Thử lại'),
            ),
          ],
        ),
        AsyncData(value: final hwList) => hwList.isEmpty
            ? const Text('Chưa có bài tập nhóm nào được giao.')
            : Column(
                children: [
                  for (final hw in hwList) ...[
                    CohortHomeworkCard(
                      assignment: hw,
                      cohortIdFallback: cohortId,
                      isLocked: locked,
                      pickDocument: _pickDocument,
                      onPreviewBinary: _previewBinaryAttachment,
                      onLockTriggered: _triggerConflictLock,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                  ],
                ],
              ),
      },
      if (includeQuizzes)
        CohortQuizzesSection(
          cohortId: cohortId,
          enrollmentId: course.id,
          isLocked: locked,
          onLockTriggered: _triggerConflictLock,
        ),
    ];
  }

  List<Widget> _buildAttendanceTab(LearnerStudyCourseDetail course) {
    final present = course.sessions
        .where((s) => s.status == 'Present' || s.status == 'Completed')
        .length;
    final absent = course.sessions
        .where(
          (s) =>
              s.status == 'Absent' ||
              s.status == 'Excused' ||
              s.status == 'ExcusedAbsent',
        )
        .length;
    final lateCount = course.sessions.where((s) => s.status == 'Late').length;

    return [
      RikiCard(
        key: const ValueKey<String>('cohort_attendance_summary_card'),
        backgroundColor: AppColors.cardWarmWhite,
        borderColor: AppColors.cardBorderMuted,
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng quan điểm danh', style: AppTypography.sectionTitle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                RikiStatusBadge(
                  label: 'Có mặt: $present',
                  color: AppColors.success,
                ),
                RikiStatusBadge(
                  label: 'Đi muộn: $lateCount',
                  color: AppColors.warningText,
                ),
                RikiStatusBadge(
                  label: 'Vắng: $absent/${course.eligibility.countedSessions}',
                  color: AppColors.error,
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.space3),
      for (final s in course.sessions) ...[
        RikiCard(
          backgroundColor: Colors.white,
          borderColor: AppColors.cardBorderMuted,
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buổi ${s.number}',
                      style: AppTypography.cardTitle,
                    ),
                    Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(s.scheduledAt),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              RikiStatusBadge(
                label: _sessionStatusLabel(s.status),
                color: s.status == 'Present' || s.status == 'Completed'
                    ? AppColors.success
                    : (s.status == 'Absent'
                          ? AppColors.error
                          : AppColors.info),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
      ],
    ];
  }

  List<Widget> _buildRetakeSection(LearnerStudyCourseDetail course) {
    return [
      Text('Hỗ trợ ôn lại JLPT chính thức', style: AppTypography.sectionTitle),
      const SizedBox(height: AppSpacing.space2),
      RikiCard(
        backgroundColor: Colors.white,
        borderColor: AppColors.cardBorderMuted,
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (course.eligibility.reasons.isNotEmpty)
              Text(
                course.eligibility.reasons.join(' '),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            if (course.status == 'Completed' &&
                !course.requests.any((r) => r.status == 'Pending')) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _examDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() => _examDate = picked);
                      }
                    },
                    icon: const Icon(Icons.event, size: 18),
                    label: Text(
                      'Thi: ${DateFormat('dd/MM/yyyy').format(_examDate)}',
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _resultPublishedDate,
                        firstDate: _examDate,
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() => _resultPublishedDate = picked);
                      }
                    },
                    icon: const Icon(Icons.campaign_outlined, size: 18),
                    label: Text(
                      'Công bố: ${DateFormat('dd/MM/yyyy').format(_resultPublishedDate)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _retakeReasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Lý do / Tường trình kết quả thi JLPT (bắt buộc)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () async {
                      final picked = await _pickDocument();
                      if (picked != null && mounted) {
                        setState(() => _retakeEvidence = picked);
                      }
                    },
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                      _retakeEvidence?.name ??
                          'Chọn minh chứng JLPT (PDF/PNG/JPG)',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _submitRetake(course),
                    child: const Text('Gửi xét duyệt'),
                  ),
                ],
              ),
            ],
            for (final r in course.requests) ...[
              const Divider(height: 20),
              Text(
                'Yêu cầu #${r.id} · ${_retakeStatusLabel(r.status)}',
                style: AppTypography.cardTitle,
              ),
              if (r.reason.isNotEmpty) Text('Tường trình: ${r.reason}'),
              if (r.response != null) Text('Phản hồi xét duyệt: ${r.response!}'),
              if (r.mentorSupportPlan != null)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.brandTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Lộ trình hỗ trợ từ Mentor: ${r.mentorSupportPlan!}',
                  ),
                ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildCourseRecordSections(
    LearnerStudyCourseDetail course, {
    required bool includeFeedback,
    required bool includeComplaints,
  }) {
    final summaryState = ref.watch(learnerCompletionSummaryProvider(course.id));
    final summary = summaryState.value;
    final locked = _isLocked(course);

    return [
      const SizedBox(height: AppSpacing.space4),
      Text('Tổng kết & phản hồi', style: AppTypography.sectionTitle),
      const SizedBox(height: AppSpacing.space2),
      switch (summaryState) {
        AsyncData(:final value) => CohortCompletionSummaryCard(summary: value),
        AsyncError(:final error) => Row(
          children: [
            Expanded(
              child: Text(
                appErrorMessage(
                  error,
                  context.l10n,
                  fallback: 'Chưa thể tải tổng kết khóa học.',
                ),
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.invalidate(learnerCompletionSummaryProvider(course.id)),
              child: const Text('Thử lại'),
            ),
          ],
        ),
        _ => const LinearProgressIndicator(),
      },
      if (summary != null) ...[
        const SizedBox(height: AppSpacing.space3),
        CohortMentorReviewSection(
          courseId: course.id,
          mentors: summary.reviewableMentors,
        ),
      ],
      if (includeFeedback)
        CohortLearningFeedbackSection(
          course: course,
          isLocked: locked,
          pickEvidence: _pickDocument,
          onLockTriggered: _triggerConflictLock,
        ),
      if (includeComplaints) ...[
        const SizedBox(height: AppSpacing.space3),
        CohortComplaintSection(
          course: course,
          mentors: _complaintMentors(course, summary),
          pickEvidence: _pickDocument,
        ),
      ],
    ];
  }

  List<Widget> _buildTabChildren(
    LearnerStudyCourseDetail course,
    int tabIndex,
  ) {
    final locked = _isLocked(course);
    final lockBanner = <Widget>[
      if (locked) ...[
        const RikiWarningBanner(
          key: ValueKey<String>('cohort_readonly_lock_banner'),
          message:
              'Lớp học đã kết thúc hoặc bị khóa chỉnh sửa. Dữ liệu được giữ ở chế độ chỉ đọc.',
        ),
        const SizedBox(height: AppSpacing.space3),
      ],
    ];

    return switch (tabIndex) {
      1 => [
        ...lockBanner,
        ..._buildSessionsSection(course),
      ],
      2 => [
        ...lockBanner,
        ..._buildHomeworkSection(course, includeQuizzes: true),
      ],
      3 => [
        ...lockBanner,
        ..._buildAttendanceTab(course),
      ],
      4 => [
        ...lockBanner,
        CohortCompetencyTab(
          courseId: course.id,
          isLocked: locked,
          onLockTriggered: _triggerConflictLock,
        ),
      ],
      5 => [
        ...lockBanner,
        if (course.cohortId != null)
          ..._buildCourseRecordSections(
            course,
            includeFeedback: true,
            includeComplaints: false,
          ),
      ],
      6 => [
        ...lockBanner,
        if (course.cohortId != null) ...[
          CohortTransferSection(course: course, pickEvidence: _pickDocument),
          const SizedBox(height: AppSpacing.space4),
        ],
        ..._buildRetakeSection(course),
        if (course.cohortId != null) ...[
          const SizedBox(height: AppSpacing.space3),
          CohortComplaintSection(
            course: course,
            mentors: _complaintMentors(
              course,
              ref.watch(learnerCompletionSummaryProvider(course.id)).value,
            ),
            pickEvidence: _pickDocument,
          ),
        ],
      ],
      // Tab 0 ('Tổng quan') keeps all primary overview + legacy workflow sections
      // accessible cleanly without hiding sessions, homework, transfer, or retake.
      _ => [
        ...lockBanner,
        _buildHeaderCard(course),
        if (course.paymentState.isNotEmpty &&
            course.paymentState != 'Confirmed') ...[
          const SizedBox(height: AppSpacing.space4),
          CohortPaymentStatusCard(course: course),
        ],
        if (course.cohortId != null) ...[
          const SizedBox(height: AppSpacing.space4),
          CohortTransferSection(course: course, pickEvidence: _pickDocument),
        ],
        const SizedBox(height: AppSpacing.space4),
        ..._buildSessionsSection(course),
        if (course.cohortId != null) ...[
          const SizedBox(height: AppSpacing.space3),
          ..._buildHomeworkSection(course, includeQuizzes: false),
        ],
        const SizedBox(height: AppSpacing.space4),
        ..._buildRetakeSection(course),
        if (course.cohortId != null)
          ..._buildCourseRecordSections(
            course,
            includeFeedback: false,
            includeComplaints: true,
          ),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final coursesState = ref.watch(learnerMyCoursesProvider);

    return DefaultTabController(
      length: _tabLabels.length,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          return Scaffold(
            key: const Key('learner_cohort_detail_screen'),
            backgroundColor: AppColors.learnerBackground,
            appBar: AppBar(
              title: const Text('Chi tiết lớp học'),
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  for (int i = 0; i < _tabLabels.length; i++)
                    Tab(
                      key: ValueKey<String>('cohort_tab_$i'),
                      text: _tabLabels[i],
                    ),
                ],
              ),
            ),
            body: SafeArea(
              top: false,
              child: switch (coursesState) {
                AsyncLoading() => const RikiSectionSkeleton(
                  itemCount: 3,
                  cardHeight: 118,
                  showSearch: false,
                  showFilters: false,
                ),
                AsyncError(:final error) => Center(
                  child: RikiErrorState(
                    title: context.l10n.toastActionFailedTitle,
                    message: appErrorMessage(error, context.l10n),
                    actionLabel: context.l10n.retry,
                    onAction:
                        ref.read(learnerMyCoursesProvider.notifier).refresh,
                    compact: true,
                  ),
                ),
                AsyncData(:final value) => Builder(
                  builder: (context) {
                    final course = value
                        .where((c) => c.id == widget.courseId)
                        .firstOrNull;
                    if (course == null) {
                      return const RikiEmptyState(
                        icon: Icons.school_outlined,
                        title: 'Không tìm thấy lớp học',
                        message: 'Lớp học này không còn khả dụng.',
                      );
                    }

                    return AnimatedBuilder(
                      animation: tabController,
                      builder: (context, _) {
                        return ListView(
                          key: ValueKey<String>(
                            'cohort_tab_body_${tabController.index}',
                          ),
                          padding: const EdgeInsets.all(
                            AppSpacing.screenHorizontal,
                          ),
                          children: _buildTabChildren(
                            course,
                            tabController.index,
                          ),
                        );
                      },
                    );
                  },
                ),
              },
            ),
          );
        },
      ),
    );
  }
}
