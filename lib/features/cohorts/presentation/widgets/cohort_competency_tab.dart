import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_workspace_v2.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_quizzes_section.dart';

class CohortCompetencyTab extends ConsumerWidget {
  const CohortCompetencyTab({
    required this.courseId,
    required this.isLocked,
    required this.onLockTriggered,
    super.key,
  });

  final int courseId;
  final bool isLocked;
  final VoidCallback onLockTriggered;

  static String _finalAvailabilityLabel(String availability) => switch (availability) {
    'Available' => 'Sẵn sàng làm bài',
    'InProgress' => 'Đang làm dở',
    'PendingSubmission' => 'Chờ chấm / nộp',
    'Completed' => 'Đã hoàn thành',
    'NotEligible' => 'Chưa đủ điều kiện',
    _ => 'Chưa mở (chờ hoàn thành lớp)',
  };

  Future<void> _startFinal(BuildContext context, WidgetRef ref) async {
    final v2 = ref.read(cohortWorkspaceV2RepositoryProvider);
    if (v2 == null) return;
    try {
      final snapshot = await runWithAppLoadingOverlay<CohortAssessmentAttemptSnapshot>(
        context,
        title: 'Đang mở bài đánh giá cuối khóa...',
        action: () => v2.startFinalAssessment(courseId),
      );
      if (!context.mounted) return;
      final submitted = await showCohortAttemptRunnerSheet(
        context,
        ref,
        title: 'Đánh giá năng lực cuối khóa',
        snapshot: snapshot,
        repository: v2,
        onLockTriggered: onLockTriggered,
      );
      if (submitted) {
        ref.invalidate(learnerFinalAssessmentProvider(courseId));
        ref.invalidate(learnerCourseCompetencyProvider(courseId));
      }
    } on ConflictError {
      onLockTriggered();
    } catch (error) {
      if (!context.mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: 'Chưa thể mở đánh giá cuối khóa',
            description: appErrorMessage(error, context.l10n),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v2 = ref.watch(cohortWorkspaceV2RepositoryProvider);
    if (v2 == null) {
      return const RikiEmptyState(
        icon: Icons.insights_outlined,
        title: 'Hồ sơ năng lực lớp học',
        message: 'Kết nối máy chủ để xem hồ sơ năng lực và đánh giá cuối khóa.',
      );
    }

    final competencyAsync = ref.watch(learnerCourseCompetencyProvider(courseId));
    final finalAsync = ref.watch(learnerFinalAssessmentProvider(courseId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        switch (competencyAsync) {
          AsyncLoading() => const LinearProgressIndicator(),
          AsyncError(:final error) => RikiErrorBanner(
            message: appErrorMessage(error, context.l10n),
          ),
          AsyncData(:final value) when value != null => _CompetencyCard(
            profile: value,
          ),
          _ => const SizedBox.shrink(),
        },
        const SizedBox(height: AppSpacing.space4),
        switch (finalAsync) {
          AsyncLoading() => const LinearProgressIndicator(),
          AsyncError(:final error) => RikiErrorBanner(
            message: appErrorMessage(error, context.l10n),
          ),
          AsyncData(:final value) when value != null => RikiCard(
            key: const ValueKey<String>('cohort_final_assessment_card'),
            backgroundColor: AppColors.cardWarmWhite,
            borderColor: AppColors.borderSubtlePink,
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    RikiStatusBadge(
                      label: _finalAvailabilityLabel(value.availability),
                      color: value.availability == 'Completed'
                          ? AppColors.success
                          : (value.canStart
                                ? AppColors.brandPrimary
                                : AppColors.textSecondary),
                    ),
                    if (value.levelCode != null)
                      RikiStatusBadge(
                        label: 'JLPT ${value.levelCode!}',
                        color: AppColors.brandPrimary,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Đánh giá năng lực cuối khóa',
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  'Số lượt: ${value.attemptsUsed}/${value.attemptLimit} · ${value.plannedQuestionCount} câu · ${value.timeLimitMinutes} phút',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (value.cannotStartReason != null &&
                    value.cannotStartReason!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    value.cannotStartReason!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (value.completedAtUtc != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Hoàn thành: ${DateFormat('dd/MM/yyyy HH:mm').format(value.completedAtUtc!.toLocal())}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (value.canStart && !isLocked) ...[
                  const SizedBox(height: 12),
                  RikiPrimaryButton(
                    key: const ValueKey<String>(
                      'cohort_final_assessment_start_btn',
                    ),
                    label: value.activeAttemptId != null
                        ? 'Tiếp tục đánh giá cuối khóa'
                        : 'Bắt đầu đánh giá cuối khóa',
                    onPressed: () => _startFinal(context, ref),
                  ),
                ],
              ],
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }
}

class _CompetencyCard extends StatelessWidget {
  const _CompetencyCard({required this.profile});

  final CohortCompetencyProfile profile;

  @override
  Widget build(BuildContext context) {
    final finalSummary = profile.finalAssessmentSummary;
    return RikiCard(
      key: const ValueKey<String>('cohort_competency_profile_card'),
      backgroundColor: Colors.white,
      borderColor: AppColors.cardBorderMuted,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hồ sơ năng lực trong lớp',
            style: AppTypography.sectionTitle,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (profile.assessedJlptLevel != null)
                RikiStatusBadge(
                  label: 'Đầu vào: ${profile.assessedJlptLevel!}',
                  color: AppColors.info,
                ),
              if (profile.targetJlptLevel != null)
                RikiStatusBadge(
                  label: 'Mục tiêu: ${profile.targetJlptLevel!}',
                  color: AppColors.brandPrimary,
                ),
              if (profile.attendanceRatePercent != null)
                RikiStatusBadge(
                  label:
                      'Chuyên cần: ${profile.attendanceRatePercent!.toStringAsFixed(0)}%',
                  color: AppColors.success,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'BTVN: ${profile.submittedHomeworkCount}/${profile.assignedHomeworkCount} đã nộp · ${profile.passedHomeworkCount} đạt${profile.averageHomeworkScore10 != null ? ' · TB ${profile.averageHomeworkScore10!.toStringAsFixed(1)}/10' : ''}',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (profile.currentOverallPercent != null) ...[
            const SizedBox(height: 6),
            Text(
              'Tổng hợp hiện tại: ${profile.currentOverallPercent!.toStringAsFixed(1)}%${profile.overallDeltaPercent != null ? ' (${profile.overallDeltaPercent! >= 0 ? "+" : ""}${profile.overallDeltaPercent!.toStringAsFixed(1)}%)' : ''}',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.brandPrimary,
              ),
            ),
          ],
          if (profile.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final skill in profile.skills) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      skill.skillLabel.isEmpty ? skill.skillCode : skill.skillLabel,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    skill.averageScorePercent != null
                        ? '${skill.averageScorePercent!.toStringAsFixed(0)}%'
                        : '—',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: ((skill.averageScorePercent ?? 0) / 100).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.surfaceContainer,
                color: AppColors.brandPrimary,
              ),
              const SizedBox(height: 8),
            ],
          ],
          if (finalSummary != null && finalSummary.overallScorePercent != null) ...[
            const Divider(height: 16),
            Text(
              'Kết quả đánh giá cuối khóa: ${finalSummary.overallScorePercent!.toStringAsFixed(1)}% · ${finalSummary.passed == true ? "Đạt chuẩn" : "Cần củng cố"}',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: finalSummary.passed == true
                    ? AppColors.success
                    : AppColors.warningText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
