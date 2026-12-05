import 'dart:typed_data';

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
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';

class CohortLearningFeedbackSection extends ConsumerStatefulWidget {
  const CohortLearningFeedbackSection({
    required this.course,
    required this.isLocked,
    required this.pickEvidence,
    required this.onLockTriggered,
    super.key,
  });

  final LearnerStudyCourseDetail course;
  final bool isLocked;
  final Future<({Uint8List bytes, String name, String mime})?> Function()
  pickEvidence;
  final VoidCallback onLockTriggered;

  @override
  ConsumerState<CohortLearningFeedbackSection> createState() =>
      _CohortLearningFeedbackSectionState();
}

class _CohortLearningFeedbackSectionState
    extends ConsumerState<CohortLearningFeedbackSection> {
  String _selectedTopic = CohortFeedbackTopic.method;
  int? _selectedSessionId;
  final TextEditingController _messageController = TextEditingController();
  ({Uint8List bytes, String name, String mime})? _evidence;
  bool _submitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final msg = _messageController.text.trim();
    if (_submitting || msg.isEmpty) {
      if (msg.isEmpty) {
        ref
            .read(rikiToastServiceProvider.notifier)
            .error(title: 'Vui lòng nhập nội dung góp ý.');
      }
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref
          .read(learnerMyCoursesProvider.notifier)
          .submitLearningFeedback(
            courseId: widget.course.id,
            cohortId: widget.course.cohortId,
            topic: _selectedTopic,
            message: msg,
            courseSessionId: _selectedSessionId,
            idempotencyKey: generateClientIdempotencyKey(),
            evidenceBytes: _evidence?.bytes,
            evidenceFileName: _evidence?.name,
            evidenceContentType: _evidence?.mime,
          );
      if (!mounted) return;
      _messageController.clear();
      setState(() {
        _evidence = null;
        _selectedSessionId = null;
      });
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã gửi góp ý buổi học thành công.');
    } on ConflictError {
      widget.onLockTriggered();
    } catch (error) {
      if (!mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: 'Chưa thể gửi góp ý',
            description: appErrorMessage(error, context.l10n),
          );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cohortId = widget.course.cohortId;
    final v2 = ref.watch(cohortWorkspaceV2RepositoryProvider);
    if (cohortId == null || v2 == null) return const SizedBox.shrink();

    final feedbackAsync = ref.watch(learnerCohortFeedbackProvider(cohortId));
    final canCreate =
        !widget.isLocked &&
        widget.course.status != 'Completed' &&
        widget.course.status != 'Cancelled';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.space4),
        Text(
          'Góp ý chất lượng & buổi học',
          style: AppTypography.sectionTitle,
        ),
        const SizedBox(height: AppSpacing.space2),
        if (canCreate)
          RikiCard(
            key: const ValueKey<String>('cohort_learning_feedback_form'),
            backgroundColor: Colors.white,
            borderColor: AppColors.cardBorderMuted,
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Chủ đề góp ý', style: AppTypography.cardTitle),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: CohortFeedbackTopic.all
                      .map(
                        (topic) => ChoiceChip(
                          key: ValueKey<String>('feedback_topic_$topic'),
                          label: Text(CohortFeedbackTopic.label(topic)),
                          selected: _selectedTopic == topic,
                          onSelected: (_) =>
                              setState(() => _selectedTopic = topic),
                        ),
                      )
                      .toList(growable: false),
                ),
                if (widget.course.sessions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    initialValue: _selectedSessionId,
                    decoration: const InputDecoration(
                      labelText: 'Buổi học liên quan (tùy chọn)',
                      border: OutlineInputBorder(),
                    ),
                    items: <DropdownMenuItem<int?>>[
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Chung cả lớp'),
                      ),
                      for (final s in widget.course.sessions)
                        DropdownMenuItem<int?>(
                          value: s.id,
                          child: Text(
                            'Buổi ${s.number} · ${DateFormat('dd/MM').format(s.scheduledAt)}',
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _selectedSessionId = v),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  key: const ValueKey<String>('cohort_feedback_message_field'),
                  controller: _messageController,
                  maxLines: 3,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    labelText: 'Nội dung góp ý cho Mentor',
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
                        final picked = await widget.pickEvidence();
                        if (picked != null && mounted) {
                          setState(() => _evidence = picked);
                        }
                      },
                      icon: const Icon(Icons.attach_file, size: 18),
                      label: Text(_evidence?.name ?? 'Đính kèm ảnh/PDF'),
                    ),
                    ElevatedButton(
                      key: const ValueKey<String>(
                        'cohort_feedback_submit_btn',
                      ),
                      onPressed: _submitting ? null : _submit,
                      child: Text(_submitting ? 'Đang gửi...' : 'Gửi góp ý'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.space3),
        switch (feedbackAsync) {
          AsyncLoading() => const LinearProgressIndicator(),
          AsyncError(:final error) => RikiErrorBanner(
            message: appErrorMessage(error, context.l10n),
          ),
          AsyncData(:final value) =>
            value.isEmpty
                ? const Text('Bạn chưa gửi góp ý nào cho lớp này.')
                : Column(
                    children: [
                      for (final item in value) ...[
                        RikiCard(
                          key: ValueKey<String>(
                            'cohort_feedback_item_${item.id}',
                          ),
                          backgroundColor: Colors.white,
                          borderColor: AppColors.cardBorderMuted,
                          padding: const EdgeInsets.all(AppSpacing.space4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                children: [
                                  RikiStatusBadge(
                                    label: CohortFeedbackTopic.label(
                                      item.topic,
                                    ),
                                    color: AppColors.brandPrimary,
                                  ),
                                  RikiStatusBadge(
                                    label: item.isResponded
                                        ? 'Mentor đã phản hồi'
                                        : 'Đang chờ phản hồi',
                                    color: item.isResponded
                                        ? AppColors.success
                                        : AppColors.info,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(item.message, style: AppTypography.body),
                              if (item.isResponded) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.successBackground,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Phản hồi Mentor: ${item.response!}',
                                    style: AppTypography.bodySmall,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                      ],
                    ],
                  ),
        },
      ],
    );
  }
}
