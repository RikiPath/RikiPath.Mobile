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

class CohortQuizzesSection extends ConsumerWidget {
  const CohortQuizzesSection({
    required this.cohortId,
    required this.enrollmentId,
    required this.isLocked,
    required this.onLockTriggered,
    super.key,
  });

  final int cohortId;
  final int enrollmentId;
  final bool isLocked;
  final VoidCallback onLockTriggered;

  static String _statusLabel(String status) => switch (status) {
    'Completed' => 'Đã hoàn thành',
    'InProgress' => 'Đang làm',
    'Overdue' => 'Quá hạn',
    _ => 'Chưa làm',
  };

  Future<void> _startQuiz(
    BuildContext context,
    WidgetRef ref,
    LearnerQuizCard quiz,
  ) async {
    final v2 = ref.read(cohortWorkspaceV2RepositoryProvider);
    if (v2 == null) return;
    try {
      final snapshot = await runWithAppLoadingOverlay<CohortAssessmentAttemptSnapshot>(
        context,
        title: 'Đang mở bài kiểm tra...',
        action: () => v2.startClassQuiz(quiz.assignmentId),
      );
      if (!context.mounted) return;
      final submitted = await showCohortAttemptRunnerSheet(
        context,
        ref,
        title: quiz.title,
        snapshot: snapshot,
        repository: v2,
        onLockTriggered: onLockTriggered,
      );
      if (submitted) {
        ref.invalidate(learnerCohortQuizzesProvider(cohortId));
        ref.invalidate(learnerCourseCompetencyProvider(enrollmentId));
      }
    } on ConflictError {
      onLockTriggered();
    } catch (error) {
      if (!context.mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: 'Chưa thể mở bài kiểm tra',
            description: appErrorMessage(error, context.l10n),
          );
    }
  }

  Future<void> _openResult(
    BuildContext context,
    WidgetRef ref,
    LearnerQuizCard quiz,
  ) async {
    final v2 = ref.read(cohortWorkspaceV2RepositoryProvider);
    if (v2 == null) return;
    try {
      final result = await runWithAppLoadingOverlay<LearnerQuizResult>(
        context,
        title: 'Đang tải kết quả...',
        action: () => v2.fetchClassQuizResult(quiz.assignmentId),
      );
      if (!context.mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _QuizResultSheet(result: result),
      );
    } catch (error) {
      if (!context.mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: 'Chưa tải được kết quả',
            description: appErrorMessage(error, context.l10n),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v2 = ref.watch(cohortWorkspaceV2RepositoryProvider);
    if (v2 == null) return const SizedBox.shrink();

    final quizzesAsync = ref.watch(learnerCohortQuizzesProvider(cohortId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.space4),
        Text(
          'Bài kiểm tra kỹ năng trên lớp',
          style: AppTypography.sectionTitle,
        ),
        const SizedBox(height: AppSpacing.space2),
        switch (quizzesAsync) {
          AsyncLoading() => const LinearProgressIndicator(),
          AsyncError(:final error) => RikiErrorBanner(
            message: appErrorMessage(error, context.l10n),
          ),
          AsyncData(:final value) =>
            value.isEmpty
                ? const Text('Chưa có bài kiểm tra nào trong lớp này.')
                : Column(
                    children: [
                      for (final quiz in value) ...[
                        RikiCard(
                          key: ValueKey<String>(
                            'cohort_quiz_card_${quiz.assignmentId}',
                          ),
                          backgroundColor: Colors.white,
                          borderColor: AppColors.cardBorderMuted,
                          padding: const EdgeInsets.all(AppSpacing.space4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  RikiStatusBadge(
                                    label: 'JLPT ${quiz.levelCode}',
                                    color: AppColors.brandPrimary,
                                  ),
                                  RikiStatusBadge(
                                    label: _statusLabel(quiz.status),
                                    color: quiz.isCompleted
                                        ? AppColors.success
                                        : (quiz.isOverdue
                                              ? AppColors.error
                                              : AppColors.info),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(quiz.title, style: AppTypography.cardTitle),
                              const SizedBox(height: 4),
                              Text(
                                '${quiz.questionCount} câu · ${quiz.timeLimitMinutes} phút · Hạn: ${DateFormat('dd/MM HH:mm').format(quiz.dueAtUtc.toLocal())}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (quiz.scorePercent != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Điểm: ${quiz.scorePercent!.toStringAsFixed(1)}%',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              if (quiz.isCompleted)
                                RikiSecondaryButton(
                                  key: ValueKey<String>(
                                    'cohort_quiz_result_${quiz.assignmentId}',
                                  ),
                                  label: 'Xem kết quả',
                                  onPressed: () =>
                                      _openResult(context, ref, quiz),
                                )
                              else if (!quiz.isOverdue &&
                                  !isLocked &&
                                  !quiz.classCompleted)
                                RikiPrimaryButton(
                                  key: ValueKey<String>(
                                    'cohort_quiz_start_${quiz.assignmentId}',
                                  ),
                                  label: quiz.attemptId != null
                                      ? 'Tiếp tục làm bài'
                                      : 'Bắt đầu làm bài',
                                  onPressed: () =>
                                      _startQuiz(context, ref, quiz),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space3),
                      ],
                    ],
                  ),
        },
      ],
    );
  }
}

class _QuizResultSheet extends StatelessWidget {
  const _QuizResultSheet({required this.result});

  final LearnerQuizResult result;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          AppSpacing.space5,
        ),
        child: ListView(
          children: [
            Text(result.quiz.title, style: AppTypography.sectionTitle),
            const SizedBox(height: 6),
            Text(
              'Kết quả: ${result.correctCount}/${result.totalCount} (${result.scorePercent.toStringAsFixed(1)}%)',
              style: AppTypography.cardTitle.copyWith(
                color: AppColors.brandPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (!result.answersReleased)
              const RikiInfoBanner(
                key: ValueKey<String>('quiz_answers_locked_banner'),
                message:
                    'Đáp án và giải thích sẽ được mở sau khi cả lớp hoàn thành hoặc hết thời hạn làm bài.',
              ),
            if (result.skills.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Theo kỹ năng', style: AppTypography.cardTitle),
              const SizedBox(height: 6),
              for (final s in result.skills)
                Text(
                  '• ${s.skillCode}: ${s.correctCount}/${s.totalCount} (${s.scorePercent.toStringAsFixed(0)}%)',
                  style: AppTypography.bodySmall,
                ),
            ],
            if (result.answersReleased && result.questions.isNotEmpty) ...[
              const SizedBox(height: 14),
              for (int i = 0; i < result.questions.length; i++) ...[
                RikiCard(
                  backgroundColor: Colors.white,
                  borderColor: result.questions[i].isCorrect == true
                      ? AppColors.successBorder
                      : AppColors.errorBorder,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Câu ${i + 1} (${result.questions[i].skillCode})',
                        style: AppTypography.badgeText,
                      ),
                      const SizedBox(height: 4),
                      Text(result.questions[i].content, style: AppTypography.body),
                      if (result.questions[i].explanation != null &&
                          result.questions[i].explanation!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Giải thích: ${result.questions[i].explanation!}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> showCohortAttemptRunnerSheet(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required CohortAssessmentAttemptSnapshot snapshot,
  required CohortWorkspaceV2Repository repository,
  required VoidCallback onLockTriggered,
}) async {
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => _CohortAttemptRunnerSheet(
      title: title,
      snapshot: snapshot,
      repository: repository,
      onLockTriggered: onLockTriggered,
    ),
  );
  return submitted == true;
}

class _CohortAttemptRunnerSheet extends StatefulWidget {
  const _CohortAttemptRunnerSheet({
    required this.title,
    required this.snapshot,
    required this.repository,
    required this.onLockTriggered,
  });

  final String title;
  final CohortAssessmentAttemptSnapshot snapshot;
  final CohortWorkspaceV2Repository repository;
  final VoidCallback onLockTriggered;

  @override
  State<_CohortAttemptRunnerSheet> createState() =>
      _CohortAttemptRunnerSheetState();
}

class _CohortAttemptRunnerSheetState extends State<_CohortAttemptRunnerSheet> {
  final Map<int, int> _answers = <int, int>{};
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final q in widget.snapshot.questions) {
      if (q.selectedOptionId != null) {
        _answers[q.questionId] = q.selectedOptionId!;
      }
    }
  }

  List<({int questionId, int selectedOptionId})> _buildPayload() => _answers
      .entries
      .map((e) => (questionId: e.key, selectedOptionId: e.value))
      .toList(growable: false);

  Future<void> _selectOption(int questionId, int optionId) async {
    setState(() {
      _answers[questionId] = optionId;
      _error = null;
    });
    try {
      await widget.repository.saveAssessmentAnswers(
        widget.snapshot.attemptId,
        <({int questionId, int selectedOptionId})>[
          (questionId: questionId, selectedOptionId: optionId),
        ],
      );
    } on ConflictError {
      widget.onLockTriggered();
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.repository.submitAssessmentAttempt(
        widget.snapshot.attemptId,
        _buildPayload(),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ConflictError {
      widget.onLockTriggered();
      if (!mounted) return;
      Navigator.of(context).pop(false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = 'Chưa nộp được bài. Vui lòng kiểm tra kết nối và thử lại.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.snapshot.questions;
    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(widget.title, style: AppTypography.sectionTitle),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            Text(
              '${_answers.length}/${questions.length} câu đã chọn · ${widget.snapshot.timeLimitMinutes} phút',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              RikiErrorBanner(message: _error!),
            ],
            const Divider(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: questions.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.space3),
                itemBuilder: (context, index) {
                  final q = questions[index];
                  return RikiCard(
                    child: RadioGroup<int>(
                      groupValue: _answers[q.questionId],
                      onChanged: (val) {
                        if (val != null) {
                          _selectOption(q.questionId, val);
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Câu ${index + 1} · ${q.sectionTitle}',
                            style: AppTypography.badgeText,
                          ),
                          const SizedBox(height: 4),
                          Text(q.content, style: AppTypography.body),
                          const SizedBox(height: 6),
                          for (final opt in q.options)
                            Material(
                              type: MaterialType.transparency,
                              child: RadioListTile<int>(
                                value: opt.optionId,
                                title: Text(opt.content),
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            RikiPrimaryButton(
              key: const ValueKey<String>('cohort_attempt_submit_btn'),
              label: _submitting ? 'Đang nộp bài...' : 'Nộp bài',
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
