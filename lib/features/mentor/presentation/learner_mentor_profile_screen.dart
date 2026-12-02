import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_operations.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_summary_facts.dart';
import 'package:rikipath_mobile/features/mentor/application/learner_mentor_controller.dart';
import 'package:rikipath_mobile/features/mentor/domain/learner_mentor_meeting.dart';

/// Màn hình thông tin chi tiết Mentor cho Lớp học nhóm (theo chuẩn Neo-Japoniste Sakura).
class LearnerMentorProfileScreen extends ConsumerWidget {
  const LearnerMentorProfileScreen({
    this.planId = 0,
    required this.mentorId,
    this.initialDate,
    super.key,
  });

  final int planId;
  final int mentorId;
  final DateTime? initialDate;

  void _openMentorCohorts(BuildContext context, WidgetRef ref) {
    ref
        .read(learnerCohortFilterProvider.notifier)
        .setFilter(CohortDiscoveryFilter(mentorId: mentorId));
    context.push(AppRoutes.learnerCohorts);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mentorsState = ref.watch(learnerMentorListControllerProvider);
    final listedMentor = mentorsState.value
        ?.where((m) => m.id == mentorId)
        .firstOrNull;
    final directState = listedMentor != null
        ? AsyncData<BookableMentor?>(listedMentor)
        : ref.watch(learnerMentorPublicProfileProvider(mentorId));

    return Scaffold(
      key: const Key('learner_mentor_profile_screen'),
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(
        title: const Text('Hồ sơ Giáo viên'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.space3),
            child: RikiLanguageSwitcher(),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: switch ((mentorsState, directState)) {
          (AsyncLoading(), AsyncLoading()) => const RikiSectionSkeleton(
            key: Key('learner_mentor_profile_loading'),
            itemCount: 3,
            cardHeight: 118,
            showSearch: false,
            showFilters: false,
          ),
          (_, AsyncData(value: final mentor?)) =>
            _buildProfile(context, ref, mentor),
          (AsyncError(), AsyncError()) || (_, AsyncError()) => Center(
            child: RikiErrorState(
              key: const Key('learner_mentor_profile_error'),
              title: context.l10n.toastActionFailedTitle,
              message: 'Không thể tải hồ sơ Giáo viên.',
              actionLabel: context.l10n.retry,
              onAction: () {
                ref.read(learnerMentorListControllerProvider.notifier).retry();
                ref.invalidate(learnerMentorPublicProfileProvider(mentorId));
              },
              compact: true,
            ),
          ),
          (AsyncError(), AsyncLoading()) => const RikiSectionSkeleton(
            key: Key('learner_mentor_profile_loading'),
            itemCount: 3,
            cardHeight: 118,
            showSearch: false,
            showFilters: false,
          ),
          (AsyncData(), AsyncLoading()) => const RikiSectionSkeleton(
            key: Key('learner_mentor_profile_loading'),
            itemCount: 3,
            cardHeight: 118,
            showSearch: false,
            showFilters: false,
          ),
          _ => const Center(child: Text('Không tìm thấy hồ sơ Giáo viên.')),
        },
      ),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    WidgetRef ref,
    BookableMentor mentor,
  ) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
            children: [
              // Hero Profile Card
              RikiCard(
                boxShadow: AppShadows.cardSoft,
                borderColor: AppColors.border,
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.brandTint,
                          foregroundImage: mentor.avatarUrl != null
                              ? NetworkImage(mentor.avatarUrl!)
                              : null,
                          child: Text(
                            mentor.name.isNotEmpty
                                ? mentor.name.substring(0, 1).toUpperCase()
                                : 'M',
                            style: AppTypography.pageTitle.copyWith(
                              color: AppColors.brandPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Text(
                      mentor.name,
                      style: AppTypography.sectionTitle.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      mentor.headline?.isNotEmpty == true
                          ? mentor.headline!
                          : 'Thông tin chuyên môn chưa được cập nhật.',
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Wrap(
                      spacing: AppSpacing.space2,
                      runSpacing: AppSpacing.space1,
                      alignment: WrapAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space3,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandTint,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Học nhóm JLPT',
                                style: AppTypography.metadata.copyWith(
                                  color: AppColors.brandPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space3,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'Phòng học trực tuyến',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space4),

              // Bento highlight row
              Row(
                children: [
                  Expanded(
                    child: _BentoMetricTile(
                      icon: Icons.timer_outlined,
                      title: '90 phút',
                      subtitle: 'Thời lượng buổi học',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: _BentoMetricTile(
                      icon: Icons.people_outline,
                      title: '1–4 học viên',
                      subtitle: 'Lớp học nhóm cố định',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: _BentoMetricTile(
                      icon: Icons.videocam_outlined,
                      title: 'Trực tuyến',
                      subtitle: 'Riki Classroom',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space4),

              // Giới thiệu bản thân
              RikiCard(
                borderColor: AppColors.border,
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.menu_book_outlined,
                          color: AppColors.brandPrimary,
                          size: 20,
                        ),
                        SizedBox(width: AppSpacing.space2),
                        Text(
                          'Giới thiệu bản thân',
                          style: AppTypography.cardTitle,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Text(
                      mentor.bio?.isNotEmpty == true
                          ? mentor.bio!
                          : 'Cố vấn chưa cập nhật phần giới thiệu.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space4),

              // Phương pháp hướng dẫn
              RikiCard(
                borderColor: AppColors.border,
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.psychology_outlined,
                          color: AppColors.brandPrimary,
                          size: 20,
                        ),
                        SizedBox(width: AppSpacing.space2),
                        Text(
                          'Phương pháp hướng dẫn',
                          style: AppTypography.cardTitle,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Text(
                      mentor.teachingMethod?.isNotEmpty == true
                          ? mentor.teachingMethod!
                          : 'Cố vấn chưa cập nhật phương pháp hỗ trợ.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
              _MentorPublishedCohortsSection(mentorId: mentorId),
              const SizedBox(height: AppSpacing.space4),

              // Cấp độ hỗ trợ
              RikiCard(
                borderColor: AppColors.border,
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cấp độ hỗ trợ', style: AppTypography.cardTitle),
                    const SizedBox(height: AppSpacing.space3),
                    Wrap(
                      spacing: AppSpacing.space2,
                      runSpacing: AppSpacing.space2,
                      children: [
                        if (mentor.jlptLevels.isEmpty)
                          const Text('Chưa có thông tin cấp độ hỗ trợ.')
                        else
                          for (final level in mentor.jlptLevels)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space3,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.jlptN5Background,
                                border: Border.all(
                                  color: AppColors.jlptBadgeBorder,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: Text(
                                level,
                                style: AppTypography.metadata.copyWith(
                                  color: AppColors.jlptN5Foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Sticky Bottom Bar
        Container(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: AppShadows.cardSoft,
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: RikiPrimaryButton(
            key: const Key('learner_mentor_view_cohorts_button'),
            label: 'Xem & đăng ký lớp nhóm',
            trailingIcon: Icons.groups_outlined,
            onPressed: () => _openMentorCohorts(context, ref),
          ),
        ),
      ],
    );
  }
}

class _BentoMetricTile extends StatelessWidget {
  const _BentoMetricTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.brandPrimary, size: 22),
          const SizedBox(height: AppSpacing.space1),
          Text(
            title,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.metadata.copyWith(
              color: AppColors.textMuted,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Lớp nhóm đang mở của Mentor — cùng thẻ hiển thị với màn Tìm lớp (cường độ hiển thị ngay).
class _MentorPublishedCohortsSection extends ConsumerWidget {
  const _MentorPublishedCohortsSection({required this.mentorId});

  final int mentorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cohorts = ref.watch(mentorPublishedCohortsProvider(mentorId));
    return RikiCard(
      key: const Key('mentor_profile_cohorts_section'),
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Lớp nhóm đang mở', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.space2),
          switch (cohorts) {
            AsyncData(:final value) when value.isEmpty => Text(
              'Mentor chưa có lớp nhóm đang mở đăng ký.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            AsyncData(:final value) => Column(
              children: [
                for (final cohort in value) ...[
                  RikiCard(
                    key: ValueKey('mentor_profile_cohort_${cohort.id}'),
                    backgroundColor: AppColors.cardWarmWhite,
                    borderColor: AppColors.cardBorderMuted,
                    padding: const EdgeInsets.all(AppSpacing.space3),
                    child: CohortSummaryFacts(cohort: cohort),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: RikiSecondaryButton(
                    label: 'Xem & đăng ký lớp',
                    onPressed: () {
                      ref
                          .read(learnerCohortFilterProvider.notifier)
                          .setFilter(CohortDiscoveryFilter(mentorId: mentorId));
                      context.push(AppRoutes.learnerCohorts);
                    },
                  ),
                ),
              ],
            ),
            AsyncError() => Row(
              children: [
                Expanded(
                  child: Text(
                    'Chưa tải được danh sách lớp. Vui lòng thử lại.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(mentorPublishedCohortsProvider(mentorId)),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
            _ => const LinearProgressIndicator(),
          },
        ],
      ),
    );
  }
}
