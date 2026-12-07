import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/learning/application/lesson_practice_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/lesson_practice.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

class RoadmapModeSwitcherCard extends StatelessWidget {
  const RoadmapModeSwitcherCard({
    required this.activeMode,
    required this.isBusy,
    required this.onSelectMode,
    this.onShowAiHistory,
    super.key,
  });

  final LearningMode activeMode;
  final bool isBusy;
  final ValueChanged<LearningMode> onSelectMode;
  final VoidCallback? onShowAiHistory;

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      key: const ValueKey<String>('roadmap_mode_switcher_card'),
      padding: const EdgeInsets.all(AppSpacing.space3),
      borderColor: AppColors.brandBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space1,
            children: [
              Text(
                'Chế độ lộ trình',
                style: AppTypography.cardTitle,
              ),
              if (onShowAiHistory != null)
                TextButton.icon(
                  key: const ValueKey<String>('ai_roadmap_history_button'),
                  onPressed: onShowAiHistory,
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Lịch sử lộ trình'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              ChoiceChip(
                key: const ValueKey<String>('roadmap_mode_standard_chip'),
                label: const Text('Hệ thống đề xuất'),
                selected: activeMode == LearningMode.standard,
                onSelected: isBusy
                    ? null
                    : (_) => onSelectMode(LearningMode.standard),
              ),
              ChoiceChip(
                key: const ValueKey<String>('roadmap_mode_ai_chip'),
                label: const Text('Lộ trình AI'),
                selected: activeMode == LearningMode.aiPersonalized,
                onSelected: isBusy
                    ? null
                    : (_) => onSelectMode(LearningMode.aiPersonalized),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Removes authored `"N4 Chặng 1:"` prefix so card headers stay concise.
String stripStageTitlePrefix(String title) {
  final stripped = title
      .replaceFirst(RegExp(r'^(N[1-5]\s+)?Chặng\s*\d+\s*[:\-–—]\s*', caseSensitive: false), '')
      .trim();
  return stripped.isEmpty ? title.trim() : stripped;
}

class RoadmapNextStepCard extends StatelessWidget {
  const RoadmapNextStepCard({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onPressed,
    this.reason,
    this.requiresPlan = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final String? reason;
  final bool requiresPlan;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      key: const ValueKey<String>('roadmap_next_step_card'),
      backgroundColor: AppColors.brandTint,
      borderColor: AppColors.brandSelectedBorder,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.explore_rounded,
                size: 20,
                color: AppColors.brandStrong,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  'Hôm nay nên học gì?',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.brandStrong,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (requiresPlan)
                const RikiStatusBadge(
                  label: 'Cần gói tự học',
                  tone: RikiStatusTone.warning,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(title, style: AppTypography.cardTitle),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (reason != null && reason!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(
              reason!,
              style: AppTypography.metadata.copyWith(
                color: AppColors.brandStrong,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space3),
          RikiPrimaryButton(
            key: const ValueKey<String>('roadmap_next_step_button'),
            label: ctaLabel,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

class PersonalizedAnalysisCard extends StatelessWidget {
  const PersonalizedAnalysisCard({required this.path, super.key});

  final RecommendedLearningPath path;

  @override
  Widget build(BuildContext context) {
    final hasAny =
        path.strengths.isNotEmpty ||
        path.weaknesses.isNotEmpty ||
        path.sectionAssessments.isNotEmpty ||
        path.studyTimeAdvice.trim().isNotEmpty ||
        path.estimationNote.trim().isNotEmpty;
    if (!hasAny) return const SizedBox.shrink();

    return RikiCard(
      key: const ValueKey<String>('personalized_analysis_card'),
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Phân tích kết quả học tập',
            style: AppTypography.cardTitle,
          ),
          if (path.studyTimeAdvice.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              path.studyTimeAdvice,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (path.sectionAssessments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sec in path.sectionAssessments)
                  RikiStatusBadge(
                    label: sec.hasData && sec.scorePercent != null
                        ? '${sec.sectionTitle.isNotEmpty ? sec.sectionTitle : sec.skill}: ${sec.scorePercent!.round()}%'
                        : '${sec.sectionTitle.isNotEmpty ? sec.sectionTitle : sec.skill}: Chưa đủ dữ liệu',
                    tone: !sec.hasData || sec.scorePercent == null
                        ? RikiStatusTone.neutral
                        : sec.scorePercent! >= 75
                            ? RikiStatusTone.success
                            : sec.scorePercent! >= 50
                                ? RikiStatusTone.warning
                                : RikiStatusTone.danger,
                  ),
              ],
            ),
          ],
          if (path.strengths.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              'Điểm mạnh: ${path.strengths.join(' · ')}',
              style: AppTypography.bodySmall.copyWith(color: AppColors.success),
            ),
          ],
          if (path.weaknesses.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(
              'Cần củng cố: ${path.weaknesses.join(' · ')}',
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
          if (path.estimationNote.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              path.estimationNote,
              style: AppTypography.metadata.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RoadmapLessonTile extends StatelessWidget {
  const RoadmapLessonTile({
    required this.lesson,
    required this.onTap,
    this.requiresPlan = false,
    this.isCurrent = false,
    super.key,
  });

  final StandardRoadmapLesson lesson;
  final VoidCallback? onTap;
  final bool requiresPlan;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = lesson.isCompleted;
    final bool isLocked = lesson.isLocked;
    final String statusLabel = isLocked
        ? 'Chờ hoàn thành bài trước'
        : requiresPlan
            ? 'Cần gói tự học'
            : isCompleted
                ? 'Đã hoàn thành'
                : (lesson.isStudied || lesson.progressPercent > 0)
                    ? 'Đang học'
                    : 'Chưa học';
    final RikiStatusTone statusTone = isLocked
        ? RikiStatusTone.neutral
        : requiresPlan
            ? RikiStatusTone.warning
            : isCompleted
                ? RikiStatusTone.success
                : (lesson.isStudied || lesson.progressPercent > 0)
                    ? RikiStatusTone.brand
                    : RikiStatusTone.neutral;

    return RikiCard(
      key: ValueKey<String>('standard_lesson_${lesson.lessonId}'),
      backgroundColor: isCurrent ? AppColors.brandTint : Colors.white,
      borderColor: isCurrent
          ? AppColors.brandSelectedBorder
          : isCompleted
              ? AppColors.successBorder
              : AppColors.border,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space3,
      ),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : isLocked
                      ? Icons.lock_outline_rounded
                      : Icons.play_circle_outline_rounded,
              color: isCompleted
                  ? AppColors.success
                  : isLocked
                      ? AppColors.textMuted
                      : AppColors.brandPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: (isCurrent || lesson.isRecommendedNext)
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: isLocked
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RikiStatusBadge(label: statusLabel, tone: statusTone),
                    if (lesson.needsReview)
                      const RikiStatusBadge(
                        label: 'Cần ôn lại',
                        tone: RikiStatusTone.warning,
                      ),
                    if (lesson.languageSkillName != null &&
                        lesson.languageSkillName!.isNotEmpty)
                      Text(
                        lesson.languageSkillName!,
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    Text(
                      '~${lesson.estimatedMinutes} phút',
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                if (lesson.recommendationReason != null &&
                    lesson.recommendationReason!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    lesson.recommendationReason!,
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.brandStrong,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          Icon(
            Icons.chevron_right_rounded,
            color: isLocked ? AppColors.textDisabled : AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

class CheckpointActionCard extends StatelessWidget {
  const CheckpointActionCard({
    required this.checkpoint,
    required this.onTap,
    super.key,
  });

  final RoadmapCheckpoint checkpoint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDone = checkpoint.isCompleted || checkpoint.isPassed;
    final tone = checkpoint.needsReview
        ? RikiStatusTone.warning
        : isDone
            ? RikiStatusTone.success
            : checkpoint.isUnlocked
                ? RikiStatusTone.brand
                : RikiStatusTone.neutral;
    final String badgeText = checkpoint.needsReview
        ? 'Cần ôn lại'
        : isDone
            ? 'Đã hoàn thành'
            : checkpoint.isUnlocked
                ? 'Sẵn sàng làm bài'
                : 'Chưa mở';

    return OutlinedButton.icon(
      key: ValueKey<String>('roadmap_checkpoint_${checkpoint.exerciseId}'),
      onPressed: checkpoint.isUnlocked ? onTap : null,
      icon: Icon(
        isDone
            ? Icons.verified_rounded
            : checkpoint.isUnlocked
                ? Icons.quiz_outlined
                : Icons.lock_outline_rounded,
        size: 18,
      ),
      label: Row(
        children: [
          Expanded(
            child: Text(
              checkpoint.title,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          RikiStatusBadge(label: badgeText, tone: tone),
        ],
      ),
    );
  }
}

class AdaptiveInsightsSection extends StatelessWidget {
  const AdaptiveInsightsSection({required this.roadmap, super.key});

  final StandardRoadmap roadmap;

  @override
  Widget build(BuildContext context) {
    final hasHeaderInfo =
        roadmap.adaptiveNotice != null ||
        roadmap.workloadAdvice != null ||
        roadmap.nextRecommendationReason != null ||
        roadmap.srsDueTodayCount > 0;
    if (!hasHeaderInfo && roadmap.skillProfile.isEmpty) {
      return const SizedBox.shrink();
    }

    return RikiCard(
      key: const ValueKey<String>('adaptive_insights_card'),
      borderColor: AppColors.brandBorder,
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                size: 20,
                color: AppColors.brandStrong,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  'Phân tích thích ứng theo năng lực',
                  style: AppTypography.cardTitle,
                ),
              ),
              if (roadmap.srsDueTodayCount > 0)
                RikiStatusBadge(
                  label: '${roadmap.srsDueTodayCount} thẻ SRS hôm nay',
                  tone: RikiStatusTone.warning,
                ),
            ],
          ),
          if (roadmap.adaptiveNotice != null) ...[
            const SizedBox(height: AppSpacing.space2),
            Text(
              roadmap.adaptiveNotice!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
          if (roadmap.workloadAdvice != null) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(
              roadmap.workloadAdvice!,
              style: AppTypography.metadata.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (roadmap.nextRecommendationReason != null) ...[
            const SizedBox(height: AppSpacing.space2),
            Container(
              padding: const EdgeInsets.all(AppSpacing.space2),
              decoration: BoxDecoration(
                color: AppColors.brandTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                roadmap.nextRecommendationReason!,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.brandStrong,
                ),
              ),
            ),
          ],
          if (roadmap.skillProfile.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (final skill in roadmap.skillProfile)
                  _SkillProfileBadgeChip(item: skill),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SkillProfileBadgeChip extends StatelessWidget {
  const _SkillProfileBadgeChip({required this.item});

  final AdaptiveSkillProfileItem item;

  @override
  Widget build(BuildContext context) {
    final notAssessed = item.isNotYetAssessed;
    final upper = item.proficiencyStatus.toUpperCase();
    final RikiStatusTone tone;
    final String valueText;
    if (notAssessed) {
      tone = RikiStatusTone.neutral;
      valueText = 'Chưa đủ dữ liệu';
    } else if (upper == 'WEAK' || upper == 'NEEDS_REVIEW') {
      tone = RikiStatusTone.danger;
      valueText = '${item.proficiencyPercent!.round()}% · Cần củng cố';
    } else if (upper == 'STRONG') {
      tone = RikiStatusTone.success;
      valueText = '${item.proficiencyPercent!.round()}% · Ổn định';
    } else {
      tone = RikiStatusTone.warning;
      valueText = '${item.proficiencyPercent!.round()}%';
    }

    return RikiStatusBadge(
      key: ValueKey<String>('skill_profile_${item.skillCode}'),
      label: '${item.skillLabel}: $valueText',
      tone: tone,
    );
  }
}

class AdaptiveStagesSection extends StatelessWidget {
  const AdaptiveStagesSection({
    required this.stages,
    required this.onOpenLesson,
    required this.onOpenCheckpoint,
    this.onOpenStageDetail,
    this.nextLessonId,
    this.hasSelfStudyPlan,
    super.key,
  });

  final List<StandardRoadmapStage> stages;
  final ValueChanged<String> onOpenLesson;
  final ValueChanged<RoadmapCheckpoint> onOpenCheckpoint;
  final ValueChanged<StandardRoadmapStage>? onOpenStageDetail;
  final int? nextLessonId;
  final bool? hasSelfStudyPlan;

  @override
  Widget build(BuildContext context) {
    if (stages.isEmpty) return const SizedBox.shrink();

    final currentStageId = _resolveCurrentStageId(stages, nextLessonId);

    return Column(
      key: const ValueKey<String>('adaptive_stages_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final stage in stages) ...[
          _StageVerticalCard(
            stage: stage,
            isCurrent: stage.stageId == currentStageId,
            nextLessonId: nextLessonId,
            hasSelfStudyPlan: hasSelfStudyPlan,
            onOpenLesson: onOpenLesson,
            onOpenCheckpoint: onOpenCheckpoint,
            onOpenStageDetail: onOpenStageDetail,
          ),
          const SizedBox(height: AppSpacing.space3),
        ],
      ],
    );
  }

  static int? _resolveCurrentStageId(
    List<StandardRoadmapStage> stages,
    int? nextLessonId,
  ) {
    if (nextLessonId != null) {
      for (final stage in stages) {
        if (stage.lessons.any((l) => l.lessonId == nextLessonId)) {
          return stage.stageId;
        }
      }
    }
    for (final stage in stages) {
      final isDone =
          stage.status == 'Completed' || stage.status == 'Mastered';
      if (!isDone) return stage.stageId;
    }
    return stages.lastOrNull?.stageId;
  }
}

class _StageVerticalCard extends StatelessWidget {
  const _StageVerticalCard({
    required this.stage,
    required this.isCurrent,
    required this.nextLessonId,
    required this.hasSelfStudyPlan,
    required this.onOpenLesson,
    required this.onOpenCheckpoint,
    this.onOpenStageDetail,
  });

  final StandardRoadmapStage stage;
  final bool isCurrent;
  final int? nextLessonId;
  final bool? hasSelfStudyPlan;
  final ValueChanged<String> onOpenLesson;
  final ValueChanged<RoadmapCheckpoint> onOpenCheckpoint;
  final ValueChanged<StandardRoadmapStage>? onOpenStageDetail;

  @override
  Widget build(BuildContext context) {
    final isStageCompleted =
        stage.status == 'Completed' ||
        stage.status == 'Mastered' ||
        (stage.totalLessons > 0 && stage.completedLessons >= stage.totalLessons);
    final fraction = stage.totalLessons == 0
        ? 0.0
        : (stage.completedLessons / stage.totalLessons).clamp(0.0, 1.0);
    final requiresPlan = hasSelfStudyPlan == false;

    return RikiCard(
      key: ValueKey<String>('roadmap_stage_${stage.stageId}'),
      backgroundColor: isCurrent ? AppColors.cardWarmWhite : Colors.white,
      borderColor: isCurrent
          ? AppColors.brandSelectedBorder
          : isStageCompleted
              ? AppColors.successBorder
              : AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RikiStatusBadge(
                label: 'Chặng ${stage.sortOrder}',
                tone: isCurrent ? RikiStatusTone.brand : RikiStatusTone.neutral,
              ),
              if (stage.levelCode.isNotEmpty)
                RikiStatusBadge(
                  label: stage.levelCode,
                  tone: RikiStatusTone.info,
                ),
              if (isCurrent)
                const RikiStatusBadge(
                  label: 'Bạn đang ở đây',
                  tone: RikiStatusTone.brand,
                )
              else if (isStageCompleted)
                const RikiStatusBadge(
                  label: 'Đã hoàn thành',
                  tone: RikiStatusTone.success,
                ),
              if (stage.needsReview)
                const RikiStatusBadge(
                  label: 'Cần ôn lại',
                  tone: RikiStatusTone.warning,
                ),
              if (stage.isBridgeStage)
                const RikiStatusBadge(
                  label: 'Bổ trợ nền tảng',
                  tone: RikiStatusTone.warning,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Row(
            children: [
              Expanded(
                child: Text(
                  stripStageTitlePrefix(stage.title),
                  style: AppTypography.cardTitle,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                '${stage.completedLessons}/${stage.totalLessons} bài',
                style: AppTypography.metadata.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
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
          const SizedBox(height: AppSpacing.space2),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              if (stage.estimatedMinutesTotal > 0)
                Text(
                  '~${stage.estimatedMinutesTotal} phút',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              if (stage.groupQuiz != null || stage.stageAssessment != null)
                Text(
                  'Có kiểm tra cuối chặng',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.brandStrong,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: AppColors.surfaceMutedStrong,
              valueColor: AlwaysStoppedAnimation<Color>(
                isStageCompleted ? AppColors.success : AppColors.brandPrimary,
              ),
            ),
          ),
          if (stage.lessons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space3),
            for (final lesson in stage.lessons) ...[
              RoadmapLessonTile(
                lesson: lesson,
                requiresPlan: requiresPlan,
                isCurrent: lesson.lessonId == nextLessonId,
                onTap: lesson.isLocked
                    ? null
                    : () => onOpenLesson('${lesson.lessonId}'),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
          ],
          if (stage.groupQuiz case final quiz?) ...[
            const SizedBox(height: AppSpacing.space1),
            CheckpointActionCard(
              checkpoint: quiz,
              onTap: () => onOpenCheckpoint(quiz),
            ),
          ],
          if (stage.stageAssessment case final assessment?) ...[
            const SizedBox(height: AppSpacing.space2),
            CheckpointActionCard(
              checkpoint: assessment,
              onTap: () => onOpenCheckpoint(assessment),
            ),
          ],
          if (onOpenStageDetail != null && stage.stageId > 0) ...[
            const SizedBox(height: AppSpacing.space2),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: ValueKey<String>('stage_detail_btn_${stage.stageId}'),
                onPressed: () => onOpenStageDetail!(stage),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Xem chi tiết chặng'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RoadmapCheckpointSheet extends ConsumerStatefulWidget {
  const RoadmapCheckpointSheet({
    required this.checkpoint,
    required this.onCompleted,
    super.key,
  });

  final RoadmapCheckpoint checkpoint;
  final VoidCallback onCompleted;

  @override
  ConsumerState<RoadmapCheckpointSheet> createState() =>
      _RoadmapCheckpointSheetState();
}

class _RoadmapCheckpointSheetState
    extends ConsumerState<RoadmapCheckpointSheet> {
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  LessonPracticeAttempt? _attempt;
  LessonPracticeResult? _result;
  final Map<int, int> _answers = <int, int>{};

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(lessonPracticeRepositoryProvider);
      if (repo is! CheckpointPracticeRepository) {
        throw StateError('Checkpoint endpoint unavailable.');
      }
      final attempt = await (repo as CheckpointPracticeRepository)
          .startCheckpoint(widget.checkpoint.exerciseId);
      if (!mounted) return;
      setState(() {
        _attempt = attempt;
        _answers.addAll(attempt.savedOptionIds);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể bắt đầu bài kiểm tra chặng.',
        );
      });
    }
  }

  Future<void> _submit() async {
    final attempt = _attempt;
    if (attempt == null || _submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final repo =
          ref.read(lessonPracticeRepositoryProvider)
              as CheckpointPracticeRepository;
      final res = await repo.submitCheckpoint(
        attemptId: attempt.attemptId,
        selectedOptionIds: _answers,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _result = res;
      });
      widget.onCompleted();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Chưa nộp được bài kiểm tra.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _result != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.checkpoint.title, style: AppTypography.pageTitle),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    'Điểm số: ${_result!.scorePercent.round()}% (${_result!.correctCount}/${_result!.totalQuestions})',
                    style: AppTypography.sectionTitle.copyWith(
                      color: AppColors.brandStrong,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  RikiPrimaryButton(
                    label: 'Hoàn tất',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              )
            : _attempt == null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error ?? 'Không tải được bài kiểm tra.'),
                  const SizedBox(height: AppSpacing.space3),
                  RikiPrimaryButton(label: context.l10n.retry, onPressed: _start),
                ],
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.checkpoint.title,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    for (final q in _attempt!.questions) ...[
                      Text(q.text, style: AppTypography.cardTitle),
                      RadioGroup<int>(
                        groupValue: _answers[q.id],
                        onChanged: (val) {
                          if (!_submitting && val != null) {
                            setState(() => _answers[q.id] = val);
                          }
                        },
                        child: Column(
                          children: [
                            for (final opt in q.options)
                              RadioListTile<int>(
                                dense: true,
                                value: opt.id,
                                enabled: !_submitting,
                                title: Text(opt.text),
                              ),
                          ],
                        ),
                      ),
                      const Divider(),
                    ],
                    if (_error != null)
                      Text(_error!, style: TextStyle(color: AppColors.error)),
                    const SizedBox(height: AppSpacing.space3),
                    RikiPrimaryButton(
                      key: const ValueKey<String>(
                        'checkpoint_submit_button',
                      ),
                      label: _submitting ? 'Đang nộp...' : 'Nộp bài',
                      isLoading: _submitting,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class AiRoadmapHistorySheet extends StatefulWidget {
  const AiRoadmapHistorySheet({required this.repository, super.key});

  final LearningPathVersionRepository repository;

  @override
  State<AiRoadmapHistorySheet> createState() => _AiRoadmapHistorySheetState();
}

class _AiRoadmapHistorySheetState extends State<AiRoadmapHistorySheet> {
  late Future<List<RecommendedLearningPath>> _future = widget.repository
      .loadHistory();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: FutureBuilder<List<RecommendedLearningPath>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Không tải được lịch sử lộ trình.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _future = widget.repository.loadHistory();
                    }),
                    child: Text(context.l10n.retry),
                  ),
                ],
              );
            }
            final items = snapshot.data ?? const <RecommendedLearningPath>[];
            if (items.isEmpty) {
              return const Text('Chưa có lịch sử lộ trình cá nhân hóa.');
            }
            return ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space2),
              itemBuilder: (context, index) {
                final item = items[index];
                final statusLabel = switch (item.status) {
                  LearningPathStatus.active => 'Đang dùng',
                  LearningPathStatus.draft => 'Đề xuất mới',
                  LearningPathStatus.superseded => 'Trước đây',
                  LearningPathStatus.cancelled => 'Đã hủy',
                  null => 'Lộ trình',
                };
                final tone = switch (item.status) {
                  LearningPathStatus.active => RikiStatusTone.success,
                  LearningPathStatus.draft => RikiStatusTone.warning,
                  _ => RikiStatusTone.neutral,
                };
                return RikiCard(
                  padding: const EdgeInsets.all(AppSpacing.space3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Lộ trình #${item.version ?? index + 1}',
                            style: AppTypography.cardTitle,
                          ),
                          const Spacer(),
                          RikiStatusBadge(label: statusLabel, tone: tone),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(item.summary, style: AppTypography.bodySmall),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
