import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_payment_status_card.dart';

class LearnerMyCoursesScreen extends ConsumerStatefulWidget {
  const LearnerMyCoursesScreen({super.key});

  @override
  ConsumerState<LearnerMyCoursesScreen> createState() =>
      _LearnerMyCoursesScreenState();
}

class _LearnerMyCoursesScreenState
    extends ConsumerState<LearnerMyCoursesScreen> {
  String _statusFilter = 'all';

  static String _courseStatusLabel(String status) => switch (status) {
    'Active' || 'Ready' => 'Đang học',
    'Pending' || 'PendingPayment' => 'Chờ thanh toán',
    'Completed' => 'Đã hoàn thành',
    'Cancelled' => 'Đã hủy',
    'PaymentFailed' => 'Thanh toán thất bại',
    'PaymentExpired' => 'Hết hạn giữ chỗ',
    'PaymentReview' => 'Đang xem xét thanh toán',
    'Transferred' => 'Đã chuyển lớp',
    _ => status,
  };

  List<LearnerStudyCourseDetail> _filterCourses(
    List<LearnerStudyCourseDetail> courses,
  ) {
    return switch (_statusFilter) {
      'active' =>
        courses
            .where((c) => c.status == 'Active' || c.status == 'Ready')
            .toList(growable: false),
      'pending' =>
        courses
            .where(
              (c) =>
                  c.isAwaitingPayment ||
                  c.status == 'Pending' ||
                  c.status == 'PendingPayment',
            )
            .toList(growable: false),
      'completed' =>
        courses.where((c) => c.status == 'Completed').toList(growable: false),
      _ => courses,
    };
  }

  CourseSessionItem? _nextSessionFor(LearnerStudyCourseDetail course) {
    final now = DateTime.now();
    final upcoming = course.sessions
        .where(
          (s) =>
              (s.status == 'Scheduled' || s.status == 'InProgress') &&
              !s.scheduledAt
                  .add(
                    Duration(
                      minutes:
                          course.sessionMinutes > 0 ? course.sessionMinutes : 90,
                    ),
                  )
                  .isBefore(now),
        )
        .toList();
    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return upcoming.first;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learnerMyCoursesProvider);

    return Scaffold(
      key: const Key('learner_my_courses_screen'),
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => popOrGo(context, AppRoutes.teacherLearning),
        ),
        title: const Text('Lớp của tôi'),
        actions: [
          IconButton(
            key: const ValueKey<String>('my_courses_homework_button'),
            tooltip: 'Bài tập về nhà',
            icon: const Icon(Icons.assignment_outlined),
            onPressed: () => context.push(AppRoutes.homework),
          ),
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.learnerCohorts),
            icon: const Icon(Icons.explore_outlined, size: 18),
            label: const Text('Tìm lớp'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: switch (state) {
          AsyncLoading() => const RikiSectionSkeleton(
            key: Key('learner_my_courses_loading'),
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
              onAction: ref.read(learnerMyCoursesProvider.notifier).refresh,
              compact: true,
            ),
          ),
          AsyncData(:final value) =>
            value.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const RikiEmptyState(
                            icon: Icons.school_outlined,
                            title: 'Bạn chưa tham gia lớp học nào',
                            message:
                                'Khám phá các lớp ôn JLPT theo nhóm cố định đang mở ghi danh.',
                          ),
                          const SizedBox(height: 16),
                          RikiPrimaryButton(
                            label: 'Khám phá lớp học',
                            onPressed: () =>
                                context.push(AppRoutes.learnerCohorts),
                          ),
                        ],
                      ),
                    ),
                  )
                : Builder(
                    builder: (context) {
                      final filtered = _filterCourses(value);
                      final activeCount = value
                          .where(
                            (c) => c.status == 'Active' || c.status == 'Ready',
                          )
                          .length;
                      final pendingCount = value
                          .where(
                            (c) =>
                                c.isAwaitingPayment ||
                                c.status == 'Pending' ||
                                c.status == 'PendingPayment',
                          )
                          .length;
                      final completedCount = value
                          .where((c) => c.status == 'Completed')
                          .length;

                      return RefreshIndicator(
                        onRefresh:
                            ref.read(learnerMyCoursesProvider.notifier).refresh,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(
                            AppSpacing.screenHorizontal,
                          ),
                          children: [
                            RikiFilterDropdown<String>(
                              key: const ValueKey<String>(
                                'my_courses_status_filter',
                              ),
                              label: 'Trạng thái lớp',
                              value: _statusFilter,
                              isActive: _statusFilter != 'all',
                              options: <(String, String)>[
                                ('all', 'Tất cả (${value.length})'),
                                ('active', 'Đang học ($activeCount)'),
                                ('pending', 'Chờ TT ($pendingCount)'),
                                ('completed', 'Hoàn thành ($completedCount)'),
                              ]
                                  .map(
                                    (entry) => RikiFilterOption<String>(
                                      key: ValueKey<String>(
                                        'my_courses_filter_${entry.$1}',
                                      ),
                                      value: entry.$1,
                                      label: entry.$2,
                                    ),
                                  )
                                  .toList(growable: false),
                              onChanged: (next) =>
                                  setState(() => _statusFilter = next),
                            ),
                            const SizedBox(height: AppSpacing.space3),
                            if (filtered.isEmpty)
                              const RikiEmptyState(
                                icon: Icons.filter_list_off_outlined,
                                title: 'Không có lớp ở trạng thái này',
                                message:
                                    'Chọn bộ lọc khác hoặc khám phá thêm lớp mới.',
                              )
                            else
                              for (final course in filtered) ...[
                                Builder(
                                  builder: (context) {
                                    final completedSessions = course.sessions
                                        .where((s) => s.status == 'Completed')
                                        .length;
                                    final nextSession =
                                        (course.status == 'Active' ||
                                                course.status == 'Ready') &&
                                            !course.isAwaitingPayment
                                        ? _nextSessionFor(course)
                                        : null;

                                    return RikiCard(
                                      key: ValueKey(
                                        'my_course_card_${course.id}',
                                      ),
                                      backgroundColor: AppColors.cardWarmWhite,
                                      borderColor: AppColors.cardBorderMuted,
                                      padding: const EdgeInsets.all(
                                        AppSpacing.space4,
                                      ),
                                      onTap: () => context.push(
                                        AppRoutes.learnerCohortDetail(
                                          course.id,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            children: [
                                              RikiStatusBadge(
                                                label:
                                                    '${course.level} · ${course.sessionType}',
                                                color: AppColors.brandPrimary,
                                              ),
                                              RikiStatusBadge(
                                                label: _courseStatusLabel(
                                                  course.status,
                                                ),
                                                color:
                                                    course.status == 'Active'
                                                        ? AppColors.success
                                                        : AppColors
                                                              .textSecondary,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            course.name,
                                            style: AppTypography.cardTitle,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Giáo viên: ${course.mentorName.isEmpty ? "Đang cập nhật" : course.mentorName}',
                                            style: AppTypography.bodySmall,
                                          ),
                                          Text(
                                            'Tiến trình: $completedSessions/${course.totalSessions} buổi · BTVN đạt: ${course.eligibility.passedOnTimeHomework}/${course.eligibility.requiredHomework}',
                                            style: AppTypography.metadata
                                                .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                          ),
                                          if (nextSession != null)
                                            Text(
                                              'Buổi tiếp theo (Buổi ${nextSession.number}): ${DateFormat('dd/MM/yyyy HH:mm').format(nextSession.scheduledAt)}',
                                              style: AppTypography.metadata
                                                  .copyWith(
                                                    color:
                                                        AppColors.brandPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            )
                                          else if (course.startsAt != null)
                                            Text(
                                              'Khai giảng: ${DateFormat('dd/MM/yyyy HH:mm').format(course.startsAt!)}',
                                              style: AppTypography.metadata
                                                  .copyWith(
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                            ),
                                          if (course.paymentState.isNotEmpty &&
                                              course.paymentState !=
                                                  'Confirmed') ...[
                                            const SizedBox(height: 10),
                                            CohortPaymentStatusCard(
                                              course: course,
                                            ),
                                          ],
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: AppSpacing.space3),
                              ],
                          ],
                        ),
                      );
                    },
                  ),
        },
      ),
    );
  }
}
