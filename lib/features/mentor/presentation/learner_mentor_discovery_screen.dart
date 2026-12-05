import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_operations.dart';
import 'package:rikipath_mobile/features/mentor/application/learner_mentor_controller.dart';
import 'package:rikipath_mobile/features/mentor/domain/learner_mentor_meeting.dart';

/// Màn hình tìm kiếm Giáo viên cho lớp học nhóm (theo chuẩn Neo-Japoniste Sakura).
class LearnerMentorDiscoveryScreen extends ConsumerStatefulWidget {
  const LearnerMentorDiscoveryScreen({
    this.planId = 0,
    this.initialDate,
    super.key,
  });

  final int planId;
  final DateTime? initialDate;

  @override
  ConsumerState<LearnerMentorDiscoveryScreen> createState() =>
      _LearnerMentorDiscoveryScreenState();
}

class _LearnerMentorDiscoveryScreenState
    extends ConsumerState<LearnerMentorDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'all';
  bool _onlyRecruiting = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(learnerMentorListControllerProvider);

    return Scaffold(
      key: const Key('learner_mentor_discovery_screen'),
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => popOrGo(context, AppRoutes.teacherLearning),
        ),
        title: const Text('Tìm Giáo viên'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.space3),
            child: RikiLanguageSwitcher(),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: switch (state) {
          AsyncLoading() => const RikiSectionSkeleton(
            key: Key('learner_mentor_discovery_loading'),
            itemCount: 3,
            cardHeight: 118,
            showSearch: false,
            showFilters: false,
          ),
          AsyncError() => Center(
            child: RikiErrorState(
              key: const Key('learner_mentor_discovery_error'),
              title: context.l10n.toastActionFailedTitle,
              message: 'Không thể tải danh sách Giáo viên lúc này.',
              actionLabel: context.l10n.retry,
              onAction: ref
                  .read(learnerMentorListControllerProvider.notifier)
                  .retry,
              compact: true,
            ),
          ),
          AsyncData(:final value) => _buildBody(value),
        },
      ),
    );
  }

  Widget _buildBody(List<BookableMentor> allMentors) {
    final query = _searchController.text.trim().toLowerCase();
    final hasRecruitingData = allMentors.any(
      (m) => m.recruitingCohortCount > 0 || m.openRecruitingCohortCount > 0,
    );
    final filtered = allMentors.where((mentor) {
      final matchesQuery =
          query.isEmpty ||
          mentor.name.toLowerCase().contains(query) ||
          (mentor.headline?.toLowerCase().contains(query) ?? false) ||
          mentor.jlptLevels.any((l) => l.toLowerCase().contains(query));
      if (!matchesQuery) return false;
      if (_onlyRecruiting &&
          mentor.recruitingCohortCount <= 0 &&
          mentor.openRecruitingCohortCount <= 0) {
        return false;
      }

      if (_selectedFilter == 'n5_n4') {
        return mentor.jlptLevels.any(
          (l) => l.contains('N5') || l.contains('N4'),
        );
      } else if (_selectedFilter == 'n3') {
        return mentor.jlptLevels.any((l) => l.contains('N3'));
      } else if (_selectedFilter == 'n2') {
        return mentor.jlptLevels.any((l) => l.contains('N2'));
      } else if (_selectedFilter == 'n1') {
        return mentor.jlptLevels.any((l) => l.contains('N1'));
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Thanh tìm kiếm và bộ lọc JLPT
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
            vertical: AppSpacing.space3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('learner_mentor_search_field'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Tìm theo tên hoặc chuyên môn Giáo viên...',
                  prefixIcon: const Icon(Icons.search, size: 22),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
              if (allMentors.any((mentor) => mentor.jlptLevels.isNotEmpty) ||
                  hasRecruitingData) ...[
                const SizedBox(height: AppSpacing.space3),
                RikiFilterGrid(
                  children: [
                    RikiFilterDropdown<String>(
                      key: const ValueKey<String>('mentor_filter_jlpt'),
                      label: 'Trình độ JLPT',
                      value: _selectedFilter,
                      isActive: _selectedFilter != 'all',
                      options: const <RikiFilterOption<String>>[
                        RikiFilterOption<String>(
                          key: ValueKey<String>('mentor_filter_level_all'),
                          value: 'all',
                          label: 'Tất cả',
                        ),
                        RikiFilterOption<String>(
                          key: ValueKey<String>('mentor_filter_level_n5_n4'),
                          value: 'n5_n4',
                          label: 'JLPT N5–N4',
                        ),
                        RikiFilterOption<String>(
                          key: ValueKey<String>('mentor_filter_level_n3'),
                          value: 'n3',
                          label: 'JLPT N3',
                        ),
                        RikiFilterOption<String>(
                          key: ValueKey<String>('mentor_filter_level_n2'),
                          value: 'n2',
                          label: 'JLPT N2',
                        ),
                        RikiFilterOption<String>(
                          key: ValueKey<String>('mentor_filter_level_n1'),
                          value: 'n1',
                          label: 'JLPT N1',
                        ),
                      ],
                      onChanged: (next) =>
                          setState(() => _selectedFilter = next),
                    ),
                    if (hasRecruitingData)
                      RikiFilterDropdown<bool>(
                        key: const ValueKey<String>(
                          'mentor_filter_only_recruiting',
                        ),
                        label: 'Lớp học',
                        value: _onlyRecruiting,
                        isActive: _onlyRecruiting,
                        options: const <RikiFilterOption<bool>>[
                          RikiFilterOption<bool>(
                            value: false,
                            label: 'Tất cả giáo viên',
                          ),
                          RikiFilterOption<bool>(
                            value: true,
                            label: 'Có lớp đang mở',
                          ),
                        ],
                        onChanged: (next) =>
                            setState(() => _onlyRecruiting = next),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Danh sách Giáo viên
        Expanded(
          child: RefreshIndicator(
            onRefresh: ref
                .read(learnerMentorListControllerProvider.notifier)
                .retry,
            child: filtered.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                    children: [
                      RikiEmptyState(
                        key: const Key('learner_mentor_discovery_empty'),
                        icon: Icons.person_search_outlined,
                        title: 'Chưa tìm thấy Giáo viên phù hợp',
                        message:
                            'Hãy thử tìm kiếm với từ khóa khác hoặc bỏ chọn bộ lọc.',
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.space4),
                    itemBuilder: (context, index) {
                      final mentor = filtered[index];
                      return _MentorDiscoveryCard(
                        mentor: mentor,
                        onViewProfile: () => context.push(
                          AppRoutes.learnerMentorPublicProfile(mentor.id),
                          extra: widget.initialDate,
                        ),
                        onSelectCohorts: () {
                          ref
                              .read(learnerCohortFilterProvider.notifier)
                              .setFilter(
                                CohortDiscoveryFilter(mentorId: mentor.id),
                              );
                          context.push(AppRoutes.learnerCohorts);
                        },
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _MentorDiscoveryCard extends StatelessWidget {
  const _MentorDiscoveryCard({
    required this.mentor,
    required this.onViewProfile,
    required this.onSelectCohorts,
  });

  final BookableMentor mentor;
  final VoidCallback onViewProfile;
  final VoidCallback onSelectCohorts;

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      boxShadow: AppShadows.cardSoft,
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar container
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.brandTint,
                    foregroundImage: mentor.avatarUrl != null
                        ? NetworkImage(mentor.avatarUrl!)
                        : null,
                    child: Text(
                      mentor.name.isNotEmpty
                          ? mentor.name.substring(0, 1).toUpperCase()
                          : 'M',
                      style: AppTypography.sectionTitle.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            mentor.name,
                            style: AppTypography.cardTitle.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandTint,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'Giáo viên',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    if (mentor.headline?.isNotEmpty == true) ...[
                      Text(
                        mentor.headline!,
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space2),
                    ],
                    if (mentor.averageRating != null ||
                        mentor.yearsOfExperience != null ||
                        mentor.recruitingCohortCount > 0 ||
                        mentor.openRecruitingCohortCount > 0) ...[
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (mentor.averageRating != null &&
                              mentor.reviewCount > 0)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: AppColors.warning,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${mentor.averageRating!.toStringAsFixed(1)} (${mentor.reviewCount})',
                                  style: AppTypography.metadata.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          if (mentor.yearsOfExperience != null &&
                              mentor.yearsOfExperience! > 0)
                            Text(
                              '${mentor.yearsOfExperience} năm kinh nghiệm',
                              style: AppTypography.metadata.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          if (mentor.openRecruitingCohortCount > 0)
                            RikiStatusBadge(
                              label:
                                  '${mentor.openRecruitingCohortCount} lớp đang mở',
                              tone: RikiStatusTone.success,
                            )
                          else if (mentor.recruitingCohortCount > 0)
                            RikiStatusBadge(
                              label:
                                  '${mentor.recruitingCohortCount} lớp tuyển sinh',
                              tone: RikiStatusTone.info,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space2),
                    ],
                    if (mentor.jlptLevels.isNotEmpty)
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space1,
                        children: [
                          for (final level in mentor.jlptLevels)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.space2,
                                vertical: 2,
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
          const SizedBox(height: AppSpacing.space4),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewProfile,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                    ),
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                  child: const Text(
                    'Xem hồ sơ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSelectCohorts,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space2,
                    ),
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                  child: const Text(
                    'Xem lớp học',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
