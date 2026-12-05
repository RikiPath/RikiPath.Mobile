import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_homework_card.dart';

class LearnerHomeworkHubScreen extends ConsumerStatefulWidget {
  const LearnerHomeworkHubScreen({super.key});

  @override
  ConsumerState<LearnerHomeworkHubScreen> createState() =>
      _LearnerHomeworkHubScreenState();
}

class _LearnerHomeworkHubScreenState
    extends ConsumerState<LearnerHomeworkHubScreen> {
  String _filter = 'all';
  String? _selectedCohortName;
  bool _readOnlyLocked = false;

  Future<({Uint8List bytes, String name, String mime})?> _pickDocument() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > 10 * 1024 * 1024) {
      if (mounted) {
        ref.read(rikiToastServiceProvider.notifier).error(
          title: 'Tệp quá lớn',
          description: 'Tệp đính kèm tối đa 10 MB (PDF/PNG/JPG).',
        );
      }
      return null;
    }
    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : '';
    final mime = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      _ => 'image/jpeg',
    };
    return (bytes: bytes, name: file.name, mime: mime);
  }

  Future<void> _previewBinary({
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
              ? InteractiveViewer(child: Image.memory(file.bytes))
              : Text(
                  'Tệp ${file.contentType} (${(file.bytes.lengthInBytes / 1024).toStringAsFixed(1)} KB) đã được tải.',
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

  List<CohortHomeworkAssignment> _applyFilter(
    List<CohortHomeworkAssignment> items,
  ) {
    return items.where((hw) {
      if (_selectedCohortName != null &&
          (hw.cohortName ?? '').trim() != _selectedCohortName) {
        return false;
      }
      if (_filter == 'all') return true;
      return hw.status.toLowerCase() == _filter.toLowerCase();
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final homeworkAsync = ref.watch(learnerAllHomeworkProvider);

    return PopScope(
      canPop:
          GoRouter.maybeOf(context)?.canPop() ?? Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) popOrGo(context, AppRoutes.teacherLearning);
      },
      child: Scaffold(
        key: const ValueKey<String>('learner_homework_hub_screen'),
        backgroundColor: AppColors.learnerBackground,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => popOrGo(context, AppRoutes.teacherLearning),
          ),
          title: const Text('Bài tập về nhà'),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(learnerAllHomeworkProvider),
            child: homeworkAsync.when(
              loading: () => const RikiSectionSkeleton(
                itemCount: 3,
                cardHeight: 120,
                showSearch: false,
                showFilters: false,
              ),
              error: (error, _) => ListView(
                children: [
                  RikiErrorState(
                    title: context.l10n.toastActionFailedTitle,
                    message: appErrorMessage(error, context.l10n),
                    actionLabel: context.l10n.retry,
                    onAction: () => ref.invalidate(learnerAllHomeworkProvider),
                  ),
                ],
              ),
              data: (allItems) {
                final cohortNames = allItems
                    .map((hw) => hw.cohortName?.trim() ?? '')
                    .where((name) => name.isNotEmpty)
                    .toSet()
                    .toList(growable: false)
                  ..sort();
                final effectiveCohortFilter =
                    _selectedCohortName != null &&
                        cohortNames.contains(_selectedCohortName)
                    ? _selectedCohortName
                    : null;
                final cohortScoped = effectiveCohortFilter == null
                    ? allItems
                    : allItems
                          .where(
                            (hw) =>
                                (hw.cohortName ?? '').trim() ==
                                effectiveCohortFilter,
                          )
                          .toList(growable: false);
                final assignedCount = cohortScoped
                    .where((hw) => hw.status.toLowerCase() == 'assigned')
                    .length;
                final submittedCount = cohortScoped
                    .where((hw) => hw.status.toLowerCase() == 'submitted')
                    .length;
                final gradedCount = cohortScoped
                    .where((hw) => hw.status.toLowerCase() == 'graded')
                    .length;
                final overdueCount = cohortScoped
                    .where((hw) => hw.status.toLowerCase() == 'overdue')
                    .length;

                final filtered = _applyFilter(allItems);
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  children: [
                    if (_readOnlyLocked) ...[
                      const RikiWarningBanner(
                        key: ValueKey<String>('homework_hub_readonly_banner'),
                        message:
                            'Lớp học đã hoàn thành nên hồ sơ bài tập được khóa ở chế độ chỉ đọc.',
                      ),
                      const SizedBox(height: AppSpacing.space3),
                    ],
                    RikiFilterGrid(
                      children: [
                        if (cohortNames.length > 1)
                          RikiFilterDropdown<String?>(
                            key: const ValueKey<String>(
                              'homework_hub_cohort_filter',
                            ),
                            label: 'Lớp học',
                            value: effectiveCohortFilter,
                            isActive: effectiveCohortFilter != null,
                            options: [
                              const RikiFilterOption<String?>(
                                value: null,
                                label: 'Tất cả lớp',
                              ),
                              for (final name in cohortNames)
                                RikiFilterOption<String?>(
                                  value: name,
                                  label: name,
                                ),
                            ],
                            onChanged: (next) =>
                                setState(() => _selectedCohortName = next),
                          ),
                        RikiFilterDropdown<String>(
                          key: const ValueKey<String>(
                            'homework_hub_status_filter',
                          ),
                          label: 'Trạng thái',
                          value: _filter,
                          isActive: _filter != 'all',
                          options: <(String, String)>[
                            ('all', 'Tất cả (${cohortScoped.length})'),
                            ('Assigned', 'Chưa nộp ($assignedCount)'),
                            ('Submitted', 'Đã nộp ($submittedCount)'),
                            ('Graded', 'Đã chấm ($gradedCount)'),
                            ('Overdue', 'Quá hạn ($overdueCount)'),
                          ]
                              .map(
                                (entry) => RikiFilterOption<String>(
                                  key: ValueKey<String>(
                                    'homework_hub_filter_${entry.$1}',
                                  ),
                                  value: entry.$1,
                                  label: entry.$2,
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (next) => setState(() => _filter = next),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    if (filtered.isEmpty)
                      const RikiEmptyState(
                        key: ValueKey<String>('homework_hub_empty'),
                        icon: Icons.assignment_turned_in_outlined,
                        title: 'Chưa có bài tập phù hợp',
                        message:
                            'Các bài tập mới do Giáo viên giao sẽ hiển thị tại đây.',
                      )
                    else
                      for (final hw in filtered) ...[
                        CohortHomeworkCard(
                          assignment: hw,
                          isLocked: _readOnlyLocked,
                          showCohortBadge: true,
                          pickDocument: _pickDocument,
                          onPreviewBinary: _previewBinary,
                          onLockTriggered: () {
                            if (mounted) {
                              setState(() => _readOnlyLocked = true);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.space3),
                      ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
