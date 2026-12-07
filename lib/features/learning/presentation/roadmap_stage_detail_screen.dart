import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/adaptive_roadmap_sections.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/learning_header.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/learning_state_views.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';

/// Dedicated mobile Stage Detail screen matching Web `RoadmapStageDetail.jsx`.
class RoadmapStageDetailScreen extends ConsumerStatefulWidget {
  const RoadmapStageDetailScreen({
    this.stageId,
    this.phaseIndex,
    super.key,
  }) : assert(stageId != null || phaseIndex != null);

  final int? stageId;
  final int? phaseIndex;

  @override
  ConsumerState<RoadmapStageDetailScreen> createState() =>
      _RoadmapStageDetailScreenState();
}

class _RoadmapStageDetailScreenState
    extends ConsumerState<RoadmapStageDetailScreen> {
  int? _updatingDay;
  String? _dayError;

  @override
  Widget build(BuildContext context) {
    final accessState = ref.watch(studyAccessProvider);
    final hasSelfStudyPlan = accessState.hasValue
        ? resolveFeatureAccess(
            accessState.requireValue,
            'LESSONS_CONTENT',
          ).allowed
        : null;

    if (widget.phaseIndex != null) {
      return _buildPersonalizedPhase(context, hasSelfStudyPlan);
    }

    final roadmapState = ref.watch(standardRoadmapProvider);
    return Scaffold(
      backgroundColor: AppColors.learnerBackground,
      appBar: LearningHeader.detail(
        title: 'Chi tiết chặng học',
        subtitle: roadmapState.value == null
            ? null
            : 'Mục tiêu JLPT ${roadmapState.value!.targetJlptLevelName ?? roadmapState.value!.currentStudyLevelName}',
        onBack: () => _goBack(context),
      ),
      body: SafeArea(
        top: false,
        child: roadmapState.when(
          loading: () => const LearningLoadingView(),
          error: (_, _) => LearningErrorView(
            onRetry: () => ref.invalidate(standardRoadmapProvider),
          ),
          data: (roadmap) {
            final stages = roadmap.stages;
            final currentIndex = stages.indexWhere(
              (s) => s.stageId == widget.stageId,
            );
            if (currentIndex < 0) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space5),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Không tìm thấy thông tin chặng học này.'),
                      const SizedBox(height: AppSpacing.space3),
                      RikiPrimaryButton(
                        label: 'Quay lại lộ trình',
                        onPressed: () => context.go(AppRoutes.learnRoadmap),
                      ),
                    ],
                  ),
                ),
              );
            }
            final stage = stages[currentIndex];
            final prevStage = currentIndex > 0 ? stages[currentIndex - 1] : null;
            final nextStage = currentIndex + 1 < stages.length
                ? stages[currentIndex + 1]
                : null;
            final stageProgress = stage.totalLessons == 0
                ? 0.0
                : (stage.completedLessons / stage.totalLessons).clamp(0.0, 1.0);
            final nextLesson = stage.lessons
                .where((l) => !l.isCompleted && !l.isLocked)
                .firstOrNull;
            final checkpointNext =
                stage.groupQuiz?.isUnlocked == true &&
                        stage.groupQuiz?.isCompleted != true
                    ? stage.groupQuiz
                    : stage.stageAssessment?.isUnlocked == true &&
                            stage.stageAssessment?.isCompleted != true
                        ? stage.stageAssessment
                        : null;

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(standardRoadmapProvider);
                ref.invalidate(studyAccessProvider);
                await ref.read(standardRoadmapProvider.future);
              },
              child: ListView(
                key: ValueKey<String>('stage_detail_view_${stage.stageId}'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space3,
                  AppSpacing.space4,
                  AppSpacing.space10,
                ),
                children: [
                  RikiCard(
                    backgroundColor: AppColors.cardWarmWhite,
                    borderColor: AppColors.brandBorder,
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            RikiStatusBadge(
                              label: 'Chặng ${stage.sortOrder}/${stages.length}',
                              tone: RikiStatusTone.brand,
                            ),
                            RikiStatusBadge(
                              label: 'JLPT ${stage.levelCode}',
                              tone: RikiStatusTone.info,
                            ),
                            if (stage.isBridgeStage)
                              const RikiStatusBadge(
                                label: 'Chặng bổ trợ nền tảng',
                                tone: RikiStatusTone.warning,
                              ),
                            if (stage.needsReview)
                              const RikiStatusBadge(
                                label: 'Cần ôn lại',
                                tone: RikiStatusTone.warning,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          stripStageTitlePrefix(stage.title),
                          style: AppTypography.sectionTitle,
                        ),
                        if (stage.description != null &&
                            stage.description!.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            stage.description!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        if (stage.learningObjectives != null &&
                            stage.learningObjectives!.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.space2),
                          Text(
                            'Mục tiêu: ${stage.learningObjectives!}',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.brandStrong,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.space3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${stage.completedLessons}/${stage.totalLessons} bài học · ~${stage.estimatedMinutesTotal} phút',
                              style: AppTypography.metadata.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${(stageProgress * 100).round()}%',
                              style: AppTypography.metadata.copyWith(
                                color: AppColors.brandStrong,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: stageProgress,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceMutedStrong,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.brandPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasSelfStudyPlan == false) ...[
                    const SizedBox(height: AppSpacing.space3),
                    FeatureLockedView(
                      key: const ValueKey<String>('stage_detail_plan_banner'),
                      compact: true,
                      title: 'Cần gói tự học để mở nội dung bài học',
                      reason:
                          'Bạn có thể xem lộ trình từng chặng và nâng cấp gói tự học để mở bài và làm bài luyện tập.',
                      onViewPlans: () =>
                          context.push(AppRoutes.profileSubscriptions),
                    ),
                  ],
                  if (nextLesson != null || checkpointNext != null) ...[
                    const SizedBox(height: AppSpacing.space3),
                    RikiCard(
                      key: const ValueKey<String>('stage_detail_next_step'),
                      backgroundColor: AppColors.brandTint,
                      borderColor: AppColors.brandSelectedBorder,
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Bước tiếp theo', style: AppTypography.cardTitle),
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            nextLesson != null
                                ? nextLesson.title
                                : checkpointNext!.title,
                            style: AppTypography.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space3),
                          RikiPrimaryButton(
                            label: hasSelfStudyPlan == false
                                ? 'Xem gói tự học'
                                : nextLesson != null
                                    ? 'Học bài tiếp theo'
                                    : 'Làm bài kiểm tra chặng',
                            onPressed: hasSelfStudyPlan == false
                                ? () => context.push(
                                    AppRoutes.profileSubscriptions,
                                  )
                                : nextLesson != null
                                    ? () => context.push(
                                        AppRoutes.lesson(
                                          '${nextLesson.lessonId}',
                                          from: 'roadmap',
                                          stageId: stage.stageId,
                                        ),
                                      )
                                    : () => _openCheckpoint(checkpointNext!),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.space3),
                  Text('Lộ trình bài học', style: AppTypography.sectionTitle),
                  const SizedBox(height: AppSpacing.space2),
                  for (final lesson in stage.lessons) ...[
                    RoadmapLessonTile(
                      lesson: lesson,
                      requiresPlan: hasSelfStudyPlan == false,
                      onTap: lesson.isLocked
                          ? null
                          : hasSelfStudyPlan == false
                              ? () => context.push(
                                  AppRoutes.profileSubscriptions,
                                )
                              : () => context.push(
                                  AppRoutes.lesson(
                                    '${lesson.lessonId}',
                                    from: 'roadmap',
                                    stageId: stage.stageId,
                                  ),
                                ),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                  ],
                  if (stage.groupQuiz != null ||
                      stage.stageAssessment != null) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Text('Kiểm tra chặng', style: AppTypography.sectionTitle),
                    const SizedBox(height: AppSpacing.space2),
                    if (stage.groupQuiz case final quiz?)
                      CheckpointActionCard(
                        checkpoint: quiz,
                        onTap: () => _openCheckpoint(quiz),
                      ),
                    if (stage.stageAssessment case final assessment?) ...[
                      const SizedBox(height: AppSpacing.space2),
                      CheckpointActionCard(
                        checkpoint: assessment,
                        onTap: () => _openCheckpoint(assessment),
                      ),
                    ],
                  ],
                  if (prevStage != null || nextStage != null) ...[
                    const SizedBox(height: AppSpacing.space4),
                    Row(
                      children: [
                        if (prevStage != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => context.pushReplacement(
                                AppRoutes.learnRoadmapStage(prevStage.stageId),
                              ),
                              icon: const Icon(Icons.chevron_left_rounded),
                              label: Text('Chặng ${prevStage.sortOrder}'),
                            ),
                          ),
                        if (prevStage != null && nextStage != null)
                          const SizedBox(width: AppSpacing.space2),
                        if (nextStage != null)
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () => context.pushReplacement(
                                AppRoutes.learnRoadmapStage(nextStage.stageId),
                              ),
                              icon: const Icon(Icons.chevron_right_rounded),
                              label: Text('Chặng ${nextStage.sortOrder}'),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPersonalizedPhase(
    BuildContext context,
    bool? hasSelfStudyPlan,
  ) {
    final activeState = ref.watch(activeLearningPathProvider);
    final latestState = ref.watch(learningPathControllerProvider);
    final path = activeState.asData?.value ?? latestState.asData?.value;
    final idx = widget.phaseIndex!;

    return Scaffold(
      backgroundColor: AppColors.learnerBackground,
      appBar: LearningHeader.detail(
        title: 'Chi tiết chặng học',
        subtitle: 'Lộ trình cá nhân hóa',
        onBack: () => _goBack(context),
      ),
      body: SafeArea(
        top: false,
        child: path == null
            ? Center(
                child: RikiPrimaryButton(
                  label: 'Quay lại lộ trình',
                  onPressed: () => context.go(AppRoutes.learnRoadmap),
                ),
              )
            : _PersonalizedPhaseBody(
                path: path,
                phaseIndex: idx,
                hasSelfStudyPlan: hasSelfStudyPlan,
                updatingDay: _updatingDay,
                dayError: _dayError,
                onUpdateDay: _updatePersonalizedDay,
                onOpenLesson: (id) => context.push(
                  AppRoutes.lesson('$id', from: 'ai'),
                ),
              ),
      ),
    );
  }

  Future<void> _updatePersonalizedDay(int day, {required bool complete}) async {
    if (_updatingDay != null) return;
    setState(() {
      _updatingDay = day;
      _dayError = null;
    });
    try {
      final repo = ref.read(learningPathRepositoryProvider);
      if (repo is! LearningPathDayRepository) return;
      final updated = complete
          ? await (repo as LearningPathDayRepository).completeDay(day)
          : await (repo as LearningPathDayRepository).startDay(day);
      ref.read(learningPathControllerProvider.notifier).showServerPath(updated);
      ref.invalidate(activeLearningPathProvider);
    } catch (e) {
      if (!mounted) return;
      setState(() => _dayError = e.toString());
    } finally {
      if (mounted) setState(() => _updatingDay = null);
    }
  }

  Future<void> _openCheckpoint(RoadmapCheckpoint checkpoint) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RoadmapCheckpointSheet(
        checkpoint: checkpoint,
        onCompleted: () {
          ref.invalidate(standardRoadmapProvider);
          ref.invalidate(activeLearningPathProvider);
        },
      ),
    );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.learnRoadmap);
    }
  }
}

class _PersonalizedPhaseBody extends StatelessWidget {
  const _PersonalizedPhaseBody({
    required this.path,
    required this.phaseIndex,
    required this.hasSelfStudyPlan,
    required this.updatingDay,
    required this.dayError,
    required this.onUpdateDay,
    required this.onOpenLesson,
  });

  final RecommendedLearningPath path;
  final int phaseIndex;
  final bool? hasSelfStudyPlan;
  final int? updatingDay;
  final String? dayError;
  final Future<void> Function(int day, {required bool complete}) onUpdateDay;
  final ValueChanged<int> onOpenLesson;

  @override
  Widget build(BuildContext context) {
    final phases = path.phases;
    final hasPhases = phaseIndex >= 0 && phaseIndex < phases.length;
    final phase = hasPhases ? phases[phaseIndex] : null;
    final days = phase == null
        ? path.dailySchedules
        : path.dailySchedules
            .where((d) => d.day >= phase.startDay && d.day <= phase.endDay)
            .toList(growable: false);
    final fmt = DateFormat('dd/MM/yyyy');

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space3,
        AppSpacing.space4,
        AppSpacing.space10,
      ),
      children: [
        RikiCard(
          backgroundColor: AppColors.cardWarmWhite,
          borderColor: AppColors.brandBorder,
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RikiStatusBadge(
                label: 'Chặng ${phaseIndex + 1}',
                tone: RikiStatusTone.brand,
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                phase?.title ?? path.summary,
                style: AppTypography.sectionTitle,
              ),
              if (phase != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(phase.focus, style: AppTypography.bodySmall),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  phase.startDate != null && phase.endDate != null
                      ? 'Ngày ${phase.startDay}–${phase.endDay} · ${fmt.format(phase.startDate!)} - ${fmt.format(phase.endDate!)}'
                      : 'Ngày ${phase.startDay}–${phase.endDay}',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (hasSelfStudyPlan == false) ...[
          const SizedBox(height: AppSpacing.space3),
          FeatureLockedView(
            compact: true,
            title: 'Cần gói tự học để mở nội dung bài học',
            reason: 'Nâng cấp gói tự học để mở bài và lưu tiến độ học tập.',
            onViewPlans: () => context.push(AppRoutes.profileSubscriptions),
          ),
        ],
        if (dayError != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            dayError!,
            style: AppTypography.bodySmall.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: AppSpacing.space3),
        for (final day in days) ...[
          RikiCard(
            borderColor: day.isCompleted == true
                ? AppColors.successBorder
                : day.isStarted == true
                    ? AppColors.brandSelectedBorder
                    : AppColors.border,
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ngày ${day.day}: ${day.title}',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    RikiStatusBadge(
                      label: day.isCompleted == true
                          ? 'Đã hoàn thành'
                          : day.isStarted == true
                              ? 'Đang học'
                              : day.canStart == true
                                  ? 'Sẵn sàng'
                                  : 'Chưa mở',
                      tone: day.isCompleted == true
                          ? RikiStatusTone.success
                          : day.isStarted == true
                              ? RikiStatusTone.brand
                              : RikiStatusTone.neutral,
                    ),
                  ],
                ),
                if (day.focus.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    day.focus,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (day.coreStudyMinutes > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Thời lượng đề xuất: ~${day.coreStudyMinutes} phút',
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.space2),
                for (final lesson in day.lessons)
                  ListTile(
                    key: ValueKey<String>(
                      'phase_day_${day.day}_lesson_${lesson.lessonId}',
                    ),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.menu_book_outlined,
                      color: AppColors.brandPrimary,
                    ),
                    title: Text(lesson.title),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: (day.isStarted == true || day.isCompleted == true)
                        ? hasSelfStudyPlan == false
                            ? () => context.push(
                                AppRoutes.profileSubscriptions,
                              )
                            : () => onOpenLesson(lesson.lessonId)
                        : null,
                  ),
                if (day.canStart == true && day.isStarted != true)
                  OutlinedButton(
                    onPressed: updatingDay == null
                        ? () => onUpdateDay(day.day, complete: false)
                        : null,
                    child: const Text('Bắt đầu ngày học'),
                  ),
                if (day.canStart == true &&
                    day.isStarted == true &&
                    day.isCompleted != true)
                  FilledButton(
                    onPressed: updatingDay == null
                        ? () => onUpdateDay(day.day, complete: true)
                        : null,
                    child: const Text('Hoàn thành ngày học'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
      ],
    );
  }
}
