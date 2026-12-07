import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/adaptive_roadmap_sections.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

class StandardRoadmapView extends StatelessWidget {
  const StandardRoadmapView({
    required this.roadmap,
    required this.onOpenLesson,
    required this.onRefresh,
    required this.canGenerateAiPath,
    required this.hasCompletedPlacement,
    required this.isGeneratingAiPath,
    required this.aiPathError,
    required this.aiPath,
    required this.onGenerateAiPath,
    this.showStandard = true,
    this.hasPendingPreview = false,
    this.onUpdateAiDay,
    this.updatingAiDay,
    this.aiDayError,
    this.selectedMode,
    this.isSwitchingMode = false,
    this.onSwitchMode,
    this.onOpenCheckpoint,
    this.onOpenStageDetail,
    this.onOpenPersonalizedPhase,
    this.onShowAiHistory,
    this.hasSelfStudyPlan,
    this.generationStatus,
    this.showAiSection = true,
    super.key,
  });

  final StandardRoadmap roadmap;
  final ValueChanged<String> onOpenLesson;
  final Future<void> Function() onRefresh;
  final bool canGenerateAiPath;
  final bool hasCompletedPlacement;
  final bool isGeneratingAiPath;
  final String? aiPathError;
  final RecommendedLearningPath? aiPath;
  final VoidCallback onGenerateAiPath;
  final bool showStandard;
  final bool hasPendingPreview;
  final Future<void> Function(int day, {required bool complete})? onUpdateAiDay;
  final int? updatingAiDay;
  final String? aiDayError;
  final LearningMode? selectedMode;
  final bool isSwitchingMode;
  final ValueChanged<LearningMode>? onSwitchMode;
  final ValueChanged<RoadmapCheckpoint>? onOpenCheckpoint;
  final ValueChanged<StandardRoadmapStage>? onOpenStageDetail;
  final ValueChanged<int>? onOpenPersonalizedPhase;
  final VoidCallback? onShowAiHistory;
  final bool? hasSelfStudyPlan;
  final LearningPathGenerationStatus? generationStatus;
  final bool showAiSection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progressFraction = roadmap.totalLessons == 0
        ? 0.0
        : (roadmap.completedLessons / roadmap.totalLessons).clamp(0.0, 1.0);
    final progressPercent = (progressFraction * 100).round();
    final effectiveStages = roadmap.stages.isNotEmpty
        ? roadmap.stages
        : roadmap.lessons.isEmpty
            ? const <StandardRoadmapStage>[]
            : <StandardRoadmapStage>[
                StandardRoadmapStage(
                  stageId: 0,
                  title: 'Chặng 1 — JLPT ${roadmap.currentStudyLevelName}',
                  levelCode: roadmap.currentStudyLevelName,
                  sortOrder: 1,
                  status: roadmap.completedLessons >= roadmap.totalLessons
                      ? 'Completed'
                      : 'InProgress',
                  totalLessons: roadmap.totalLessons,
                  completedLessons: roadmap.completedLessons,
                  lessons: roadmap.lessons,
                ),
              ];
    final nextLesson = roadmap.nextLessonId == null
        ? roadmap.lessons.where((l) => !l.isCompleted && !l.isLocked).firstOrNull
        : roadmap.lessons
              .where((l) => l.lessonId == roadmap.nextLessonId)
              .firstOrNull;
    RoadmapCheckpoint? nextCheckpoint;
    if (roadmap.nextCheckpointExerciseId != null) {
      for (final stage in effectiveStages) {
        if (stage.groupQuiz?.exerciseId == roadmap.nextCheckpointExerciseId) {
          nextCheckpoint = stage.groupQuiz;
          break;
        }
        if (stage.stageAssessment?.exerciseId ==
            roadmap.nextCheckpointExerciseId) {
          nextCheckpoint = stage.stageAssessment;
          break;
        }
      }
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        key: const ValueKey<String>('standard_roadmap_success_view'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          0,
          AppSpacing.space4,
          AppSpacing.space12,
        ),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
          if (onSwitchMode != null) ...[
            RoadmapModeSwitcherCard(
              activeMode: selectedMode ?? roadmap.learningMode,
              isBusy: isSwitchingMode,
              onSelectMode: onSwitchMode!,
              onShowAiHistory: onShowAiHistory,
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
          if (showStandard && hasSelfStudyPlan == false) ...[
            FeatureLockedView(
              key: const ValueKey<String>('roadmap_self_study_plan_banner'),
              compact: true,
              title: 'Cần gói tự học để mở bài học',
              reason:
                  'Bạn vẫn có thể xem toàn bộ chặng học và nâng cấp gói tự học để bắt đầu học và làm bài luyện tập.',
              onViewPlans: () => context.push(AppRoutes.profileSubscriptions),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
          if (showStandard &&
              (roadmap.skillProfile.isNotEmpty ||
                  roadmap.adaptiveNotice != null ||
                  roadmap.workloadAdvice != null ||
                  roadmap.srsDueTodayCount > 0)) ...[
            AdaptiveInsightsSection(roadmap: roadmap),
            const SizedBox(height: AppSpacing.space2),
          ],
          // 1. Goal & Progress Summary Card
          if (showStandard)
            RikiCard(
              key: const ValueKey<String>('standard_roadmap_summary'),
              backgroundColor: AppColors.cardWarmWhite,
              borderColor: AppColors.brandBorder,
              boxShadow: AppShadows.sakuraSubtle,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Lộ trình hệ thống đề xuất',
                          style: AppTypography.sectionTitle.copyWith(
                            fontSize: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Text(
                        '$progressPercent%',
                        style: AppTypography.pageTitle.copyWith(
                          color: AppColors.brandPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandPrimary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Hiện tại: JLPT ${roadmap.currentStudyLevelName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (roadmap.targetJlptLevelName case final target?)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandSoft,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            '${l10n.onboardingTargetJlptTitle}: $target',
                            style: const TextStyle(
                              color: AppColors.brandStrong,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      RikiStatusBadge(
                        label: '${roadmap.dailyStudyMinutes} phút/ngày',
                        tone: RikiStatusTone.info,
                      ),
                      if (effectiveStages.isNotEmpty)
                        RikiStatusBadge(
                          label: '${effectiveStages.length} chặng',
                          tone: RikiStatusTone.neutral,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.standardRoadmapProgress(
                            roadmap.completedLessons,
                            roadmap.totalLessons,
                          ),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.learnerTextPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Text(
                        '${roadmap.completedLessons}/${roadmap.totalLessons}',
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: progressFraction,
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceMutedStrong,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.brandPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: const ValueKey<String>(
                        'roadmap_header_change_goal_btn',
                      ),
                      onPressed: () =>
                          context.push('${AppRoutes.onboarding}?from=roadmap'),
                      icon: const Icon(Icons.flag_outlined, size: 16),
                      label: const Text('Đổi mục tiêu'),
                    ),
                  ),
                ],
              ),
            ),
          if (showStandard) const SizedBox(height: AppSpacing.space2),

          if (showStandard &&
              (nextLesson != null || nextCheckpoint != null)) ...[
            RoadmapNextStepCard(
              title: nextCheckpoint != null
                  ? nextCheckpoint.title
                  : nextLesson!.title,
              subtitle: nextCheckpoint != null
                  ? 'Bài kiểm tra tổng kết chặng'
                  : 'Thời lượng dự kiến ~${nextLesson!.estimatedMinutes} phút',
              reason: roadmap.nextRecommendationReason,
              requiresPlan: hasSelfStudyPlan == false,
              ctaLabel: hasSelfStudyPlan == false
                  ? 'Xem gói tự học'
                  : nextCheckpoint != null
                      ? 'Làm bài kiểm tra'
                      : 'Học bài tiếp theo',
              onPressed: hasSelfStudyPlan == false
                  ? () => context.push(AppRoutes.profileSubscriptions)
                  : nextCheckpoint != null
                      ? () => onOpenCheckpoint?.call(nextCheckpoint!)
                      : () => onOpenLesson('${nextLesson!.lessonId}'),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],

          // 2. Empty State or Vertical Stage Cards
          if (showStandard && roadmap.lessons.isEmpty && effectiveStages.isEmpty)
            RikiCard(
              key: const ValueKey<String>('standard_roadmap_empty'),
              padding: const EdgeInsets.all(AppSpacing.space6),
              child: Column(
                children: [
                  const Icon(
                    Icons.school_outlined,
                    size: 48,
                    color: AppColors.brandPrimary,
                  ),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    l10n.learningLessonsEmptyMessage,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  RikiPrimaryButton(
                    key: const ValueKey<String>(
                      'standard_roadmap_change_goal_button',
                    ),
                    label: 'Đổi mục tiêu JLPT',
                    leadingIcon: Icons.flag_outlined,
                    onPressed: () => context.push(AppRoutes.profileJlptGoal),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  RikiSecondaryButton(
                    key: const ValueKey<String>(
                      'standard_roadmap_placement_test_button',
                    ),
                    label: 'Đánh giá đầu vào',
                    leadingIcon: Icons.quiz_outlined,
                    onPressed: () => context.push(AppRoutes.placementTest),
                  ),
                ],
              ),
            )
          else if (showStandard)
            AdaptiveStagesSection(
              stages: effectiveStages,
              nextLessonId: roadmap.nextLessonId,
              hasSelfStudyPlan: hasSelfStudyPlan,
              onOpenLesson: onOpenLesson,
              onOpenCheckpoint: onOpenCheckpoint ?? (_) {},
              onOpenStageDetail: onOpenStageDetail,
            ),
          if (showStandard && showAiSection)
            const SizedBox(height: AppSpacing.space2),

          // 3. Personalized Roadmap Section
          if (showAiSection)
            _AiPathSection(
              canGenerate: canGenerateAiPath,
              hasCompletedPlacement: hasCompletedPlacement,
              isLoading: isGeneratingAiPath,
              error: aiPathError,
              path: aiPath,
              hasPendingPreview: hasPendingPreview,
              generationStatus: generationStatus,
              onGenerate: onGenerateAiPath,
              onUpdateDay: onUpdateAiDay,
              onOpenLesson: onOpenLesson,
              onOpenPersonalizedPhase: onOpenPersonalizedPhase,
              updatingDay: updatingAiDay,
              dayError: aiDayError,
            ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AiPathSection extends StatelessWidget {
  const _AiPathSection({
    required this.canGenerate,
    required this.hasCompletedPlacement,
    required this.isLoading,
    required this.error,
    required this.path,
    required this.hasPendingPreview,
    required this.onGenerate,
    this.generationStatus,
    this.onUpdateDay,
    this.onOpenLesson,
    this.onOpenPersonalizedPhase,
    this.updatingDay,
    this.dayError,
  });

  final bool canGenerate;
  final bool hasCompletedPlacement;
  final bool isLoading;
  final String? error;
  final RecommendedLearningPath? path;
  final bool hasPendingPreview;
  final LearningPathGenerationStatus? generationStatus;
  final VoidCallback onGenerate;
  final Future<void> Function(int day, {required bool complete})? onUpdateDay;
  final ValueChanged<String>? onOpenLesson;
  final ValueChanged<int>? onOpenPersonalizedPhase;
  final int? updatingDay;
  final String? dayError;

  String _stageStatusLabel(String? stage) => switch (stage) {
    'preparing' => 'Đang chuẩn bị dữ liệu học tập...',
    'analyzing' => 'Đang phân tích kết quả đánh giá năng lực...',
    'designing' => 'Đang thiết kế các chặng học phù hợp...',
    'saving' => 'Đang lưu lộ trình cá nhân hóa...',
    _ => 'Đang tạo lộ trình cá nhân hóa...',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showRunning = isLoading || generationStatus?.isRunning == true;

    return RikiCard(
      key: const ValueKey<String>('ai_personalized_path_section'),
      borderColor: AppColors.brandBorder,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Lộ trình cá nhân hóa', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.space2),
          if (showRunning) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: AppSpacing.space2),
            Text(_stageStatusLabel(generationStatus?.stage)),
            if (generationStatus?.completedBatches != null &&
                generationStatus?.totalBatches != null)
              Text(
                'Tiến trình: ${generationStatus!.completedBatches}/${generationStatus!.totalBatches} phần',
                style: AppTypography.metadata.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
          ] else if (!canGenerate && path == null)
            Text(
              error ??
                  (hasCompletedPlacement
                      ? l10n.aiLearningGoalRequired
                      : l10n.aiPlacementRequired),
              style: AppTypography.bodySmall.copyWith(
                color: error == null
                    ? AppColors.textSecondary
                    : AppColors.error,
              ),
            )
          else ...[
            if (path case final value?) ...[
              Text(value.summary, style: AppTypography.bodySmall),
              const SizedBox(height: AppSpacing.space2),
              PersonalizedAnalysisCard(path: value),
              if (value.phases.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space3),
                Text('Các chặng học', style: AppTypography.cardTitle),
                const SizedBox(height: AppSpacing.space2),
                for (var idx = 0; idx < value.phases.length; idx++) ...[
                  RikiCard(
                    key: ValueKey<String>('personalized_phase_$idx'),
                    borderColor: AppColors.brandBorder,
                    padding: const EdgeInsets.all(AppSpacing.space3),
                    onTap: onOpenPersonalizedPhase == null
                        ? null
                        : () => onOpenPersonalizedPhase!(idx),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RikiStatusBadge(
                                label:
                                    'Chặng ${idx + 1} · Ngày ${value.phases[idx].startDay}–${value.phases[idx].endDay}',
                                tone: RikiStatusTone.brand,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                value.phases[idx].title,
                                style: AppTypography.cardTitle,
                              ),
                              if (value.phases[idx].focus.isNotEmpty)
                                Text(
                                  value.phases[idx].focus,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space2),
                ],
              ],
              if (value.focusTopics.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    for (final topic in value.focusTopics)
                      Chip(label: Text(topic)),
                  ],
                ),
              ],
              if (value.status != LearningPathStatus.draft &&
                  value.dailySchedules.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space3),
                for (final day in value.dailySchedules) ...[
                  const Divider(),
                  Text(
                    'Ngày ${day.day}: ${day.title}',
                    style: AppTypography.cardTitle,
                  ),
                  Text(day.focus, style: AppTypography.bodySmall),
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    day.isCompleted == true
                        ? 'Đã hoàn thành'
                        : day.isStarted == true
                        ? 'Đang học'
                        : day.canStart == true
                        ? 'Có thể bắt đầu'
                        : 'Chưa mở',
                    style: AppTypography.metadata,
                  ),
                  for (final lesson in day.lessons)
                    TextButton.icon(
                      key: ValueKey<String>(
                        'ai_day_${day.day}_lesson_${lesson.lessonId}',
                      ),
                      onPressed:
                          day.isStarted == true || day.isCompleted == true
                          ? () => onOpenLesson?.call(lesson.routeId)
                          : null,
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(lesson.title),
                    ),
                  if (day.canStart == true && day.isStarted != true)
                    OutlinedButton(
                      key: ValueKey<String>('ai_day_${day.day}_start'),
                      onPressed: updatingDay == null && onUpdateDay != null
                          ? () => onUpdateDay!(day.day, complete: false)
                          : null,
                      child: const Text('Bắt đầu ngày học'),
                    ),
                  if (day.canStart == true &&
                      day.isStarted == true &&
                      day.isCompleted != true)
                    OutlinedButton(
                      key: ValueKey<String>('ai_day_${day.day}_complete'),
                      onPressed: updatingDay == null && onUpdateDay != null
                          ? () => onUpdateDay!(day.day, complete: true)
                          : null,
                      child: const Text('Hoàn thành ngày học'),
                    ),
                  if (updatingDay == day.day) const LinearProgressIndicator(),
                ],
              ],
              if (dayError case final message?) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
              if (!canGenerate) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(
                  error ??
                      (hasCompletedPlacement
                          ? l10n.aiLearningGoalRequired
                          : l10n.aiPlacementRequired),
                  style: AppTypography.bodySmall.copyWith(
                    color: error == null
                        ? AppColors.textSecondary
                        : AppColors.error,
                  ),
                ),
              ],
            ] else
              Text(
                error ?? l10n.learningPathRequirements,
                style: AppTypography.bodySmall.copyWith(
                  color: error == null
                      ? AppColors.textSecondary
                      : AppColors.error,
                ),
              ),
            if (canGenerate) ...[
              const SizedBox(height: AppSpacing.space3),
              FilledButton.icon(
                key: const ValueKey<String>('ai_learning_path_generate_button'),
                onPressed: onGenerate,
                icon: const Icon(Icons.route_outlined),
                label: Text(
                  hasPendingPreview || path?.status == LearningPathStatus.draft
                      ? 'Xem đề xuất lộ trình mới'
                      : path == null
                      ? l10n.generateLearningPath
                      : l10n.regenerateLearningPath,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
