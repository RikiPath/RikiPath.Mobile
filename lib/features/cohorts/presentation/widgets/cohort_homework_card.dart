import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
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
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';

class CohortHomeworkCard extends ConsumerStatefulWidget {
  const CohortHomeworkCard({
    required this.assignment,
    required this.isLocked,
    required this.pickDocument,
    required this.onPreviewBinary,
    required this.onLockTriggered,
    this.cohortIdFallback,
    this.showCohortBadge = false,
    super.key,
  });

  final CohortHomeworkAssignment assignment;
  final int? cohortIdFallback;
  final bool isLocked;
  final bool showCohortBadge;
  final Future<({Uint8List bytes, String name, String mime})?> Function()
  pickDocument;
  final Future<void> Function({
    required String title,
    required Future<({Uint8List bytes, String contentType})> Function() loader,
  })
  onPreviewBinary;
  final VoidCallback onLockTriggered;

  @override
  ConsumerState<CohortHomeworkCard> createState() => _CohortHomeworkCardState();
}

class _CohortHomeworkCardState extends ConsumerState<CohortHomeworkCard> {
  static const int _maxAudioBytes = 5 * 1024 * 1024;
  static const int _maxFileBytes = 10 * 1024 * 1024;

  late final TextEditingController _textController = TextEditingController(
    text: widget.assignment.submission?.textContent ?? '',
  );

  ({Uint8List bytes, String name, String mime})? _singleScan;
  final List<({Uint8List bytes, String fileName, String contentType})>
  _queuedFiles = [];
  late final Set<String> _keepKeys = widget.assignment.submission?.files
          .map((f) => f.key)
          .toSet() ??
      <String>{};

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  static String _statusLabel(String status) => switch (status) {
    'Assigned' => 'Đã giao',
    'Submitted' => 'Đã nộp',
    'Graded' => 'Đã chấm điểm',
    'Overdue' => 'Quá hạn',
    _ => status,
  };

  Future<void> _pickMultiFiles() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (files.isEmpty) return;
    final added = <({Uint8List bytes, String fileName, String contentType})>[];
    for (final file in files.take(5 - _queuedFiles.length)) {
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > _maxFileBytes) {
        if (mounted) {
          ref.read(rikiToastServiceProvider.notifier).error(
            title: 'Tệp quá lớn',
            description: '${file.name} vượt quá giới hạn 10 MB.',
          );
        }
        continue;
      }
      final ext = file.name.contains('.')
          ? file.name.split('.').last.toLowerCase()
          : '';
      final mime = switch (ext) {
        'pdf' => 'application/pdf',
        'png' => 'image/png',
        _ => 'image/jpeg',
      };
      added.add((bytes: bytes, fileName: file.name, contentType: mime));
    }
    if (added.isNotEmpty && mounted) {
      setState(() => _queuedFiles.addAll(added));
    }
  }

  Future<void> _pickAndUploadAudio() async {
    final cohortId = widget.assignment.cohortId ?? widget.cohortIdFallback;
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const <String>['mp3', 'm4a', 'wav', 'aac', 'ogg', 'webm'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > _maxAudioBytes) {
      if (mounted) {
        ref.read(rikiToastServiceProvider.notifier).error(
          title: 'Tệp âm thanh quá lớn',
          description: 'Audio bài tập tối đa 5 MB.',
        );
      }
      return;
    }
    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : '';
    final mime = switch (ext) {
      'm4a' => 'audio/mp4',
      'wav' => 'audio/wav',
      'ogg' => 'audio/ogg',
      'webm' => 'audio/webm',
      _ => 'audio/mpeg',
    };
    if (!mounted) return;
    try {
      await runWithAppLoadingOverlay<void>(
        context,
        title: 'Đang tải audio bài làm...',
        action: () => ref
            .read(learnerMyCoursesProvider.notifier)
            .submitHomeworkAudio(
              cohortId: cohortId,
              assignmentId: widget.assignment.id,
              bytes: bytes,
              fileName: file.name,
              contentType: mime,
            ),
      );
      if (!mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã nộp tệp ghi âm bài tập.');
    } on ConflictError {
      widget.onLockTriggered();
    } catch (error) {
      if (!mounted) return;
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Nộp audio thất bại',
        description: appErrorMessage(error, context.l10n),
      );
    }
  }

  Future<void> _submit() async {
    final hw = widget.assignment;
    final cohortId = hw.cohortId ?? widget.cohortIdFallback ?? 0;
    final text = _textController.text.trim();
    final scan = _singleScan;
    final v2 = ref.read(cohortWorkspaceV2RepositoryProvider);

    if (text.isEmpty &&
        scan == null &&
        _queuedFiles.isEmpty &&
        _keepKeys.isEmpty) {
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Thiếu nội dung bài nộp',
        description: 'Vui lòng nhập nội dung hoặc đính kèm ảnh/PDF bài làm.',
      );
      return;
    }

    try {
      await runWithAppLoadingOverlay<void>(
        context,
        title: 'Đang nộp bài tập...',
        action: () {
          if (v2 != null && _queuedFiles.isNotEmpty) {
            return ref
                .read(learnerMyCoursesProvider.notifier)
                .submitHomeworkFiles(
                  cohortId: cohortId,
                  assignmentId: hw.id,
                  textContent: text,
                  files: _queuedFiles,
                  keepFileKeys: _keepKeys.toList(growable: false),
                );
          }
          if (scan != null) {
            return ref
                .read(learnerMyCoursesProvider.notifier)
                .submitHomeworkScan(
                  cohortId: cohortId,
                  assignmentId: hw.id,
                  textContent: text,
                  bytes: scan.bytes,
                  fileName: scan.name,
                  contentType: scan.mime,
                );
          }
          return ref
              .read(learnerMyCoursesProvider.notifier)
              .submitHomeworkText(
                cohortId: cohortId,
                assignmentId: hw.id,
                textContent: text,
              );
        },
      );
      if (!mounted) return;
      setState(() {
        _singleScan = null;
        _queuedFiles.clear();
      });
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã lưu bài nộp thành công.');
    } on ConflictError {
      widget.onLockTriggered();
    } catch (error) {
      if (!mounted) return;
      ref.read(rikiToastServiceProvider.notifier).error(
        title: 'Nộp bài chưa thành công',
        description: appErrorMessage(error, context.l10n),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hw = widget.assignment;
    final v2 = ref.watch(cohortWorkspaceV2RepositoryProvider);
    final isReadOnly = widget.isLocked || hw.classCompleted || hw.status == 'Graded';

    return RikiCard(
      key: ValueKey<String>('cohort_hw_card_${hw.id}'),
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
              if (widget.showCohortBadge && (hw.cohortName ?? '').isNotEmpty)
                RikiStatusBadge(
                  label: hw.cohortName!,
                  color: AppColors.info,
                ),
              RikiStatusBadge(
                label: hw.isCommon ? 'Giao chung cả lớp' : 'Bài riêng cá nhân',
                color: AppColors.brandPrimary,
              ),
              RikiStatusBadge(
                label: _statusLabel(hw.status),
                color: hw.status == 'Graded'
                    ? AppColors.success
                    : (hw.status == 'Overdue' ? AppColors.error : AppColors.info),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(hw.title, style: AppTypography.cardTitle),
          if (hw.dueAt != null)
            Text(
              'Hạn nộp: ${DateFormat('dd/MM/yyyy HH:mm').format(hw.dueAt!)}',
              style: AppTypography.metadata.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          if (hw.instructions != null && hw.instructions!.trim().isNotEmpty)
            Text(hw.instructions!, style: AppTypography.bodySmall),
          if (hw.submission != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Đã nộp lần ${hw.submission!.revisionCount}'
                    '${hw.submission!.hasScan ? " · Có tệp scan" : ""}'
                    '${hw.submission!.hasAudio ? " · Có audio" : ""}'
                    '${hw.submission!.files.isNotEmpty ? " · ${hw.submission!.files.length} tệp" : ""}',
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.brandPrimary,
                    ),
                  ),
                ),
                if (hw.submission!.hasScan)
                  TextButton.icon(
                    onPressed: () => widget.onPreviewBinary(
                      title: hw.title,
                      loader: () => ref
                          .read(learnerMyCoursesProvider.notifier)
                          .downloadHomeworkScan(hw.id),
                    ),
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: const Text('Xem tệp đã nộp'),
                  ),
              ],
            ),
            if (hw.submission!.files.isNotEmpty && v2 != null)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: hw.submission!.files
                    .map(
                      (f) => InputChip(
                        label: Text(
                          f.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: _keepKeys.contains(f.key),
                        onPressed: () => widget.onPreviewBinary(
                          title: f.fileName,
                          loader: () => v2.downloadHomeworkSubmissionFile(
                            assignmentId: hw.id,
                            fileKey: f.key,
                          ),
                        ),
                        onDeleted: isReadOnly
                            ? null
                            : () => setState(() => _keepKeys.remove(f.key)),
                      ),
                    )
                    .toList(growable: false),
              ),
          ],
          if (hw.publishedGrade != null)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.successBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Nhận xét Giáo viên (${hw.publishedGrade!.passed == true ? "Đạt" : "Chưa đạt"}${hw.publishedGrade!.score != null ? " · ${hw.publishedGrade!.score}/100" : ""}): ${hw.publishedGrade!.feedback}',
                style: AppTypography.bodySmall,
              ),
            ),
          if (!isReadOnly) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _textController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Nội dung bài làm',
                border: OutlineInputBorder(),
              ),
            ),
            if (_queuedFiles.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: _queuedFiles
                    .map(
                      (f) => Chip(
                        label: Text(
                          f.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onDeleted: () =>
                            setState(() => _queuedFiles.remove(f)),
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () async {
                      final picked = await widget.pickDocument();
                      if (picked != null && mounted) {
                        setState(() => _singleScan = picked);
                      }
                    },
                    icon: const Icon(Icons.attach_file),
                    label: Text(
                      _singleScan?.name ?? 'Đính kèm ảnh/PDF',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: _submit,
                    child: Text(
                      hw.submission == null ? 'Nộp bài' : 'Cập nhật bài',
                    ),
                  ),
                ),
              ],
            ),
            if (v2 != null) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  TextButton.icon(
                    key: ValueKey<String>('hw_multi_files_btn_${hw.id}'),
                    onPressed: _pickMultiFiles,
                    icon: const Icon(Icons.collections_bookmark_outlined, size: 18),
                    label: const Text('Nhiều tệp (tối đa 5)'),
                  ),
                  TextButton.icon(
                    key: ValueKey<String>('hw_audio_btn_${hw.id}'),
                    onPressed: _pickAndUploadAudio,
                    icon: const Icon(Icons.mic_none_rounded, size: 18),
                    label: const Text('Đính kèm Audio (≤5MB)'),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
