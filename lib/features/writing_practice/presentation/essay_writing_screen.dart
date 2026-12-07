import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:rikipath_mobile/features/text_scan/application/text_scan_controller.dart';
import 'package:rikipath_mobile/features/text_scan/data/gallery_text_scan_image_picker.dart';
import 'package:rikipath_mobile/features/text_scan/domain/text_scan.dart';
import 'package:rikipath_mobile/features/writing_practice/application/essay_writing_controller.dart';
import 'package:rikipath_mobile/features/writing_practice/data/learner_essay_draft_repository.dart';
import 'package:rikipath_mobile/features/writing_practice/domain/essay_writing.dart';

class EssayWritingScreen extends ConsumerStatefulWidget {
  const EssayWritingScreen({super.key});

  @override
  ConsumerState<EssayWritingScreen> createState() => _EssayWritingScreenState();
}

class _EssayWritingScreenState extends ConsumerState<EssayWritingScreen> {
  late final TextEditingController _controller;
  int? _activeDraftId;
  bool _submitting = false;
  bool _savingDraft = false;
  bool _scanning = false;
  String? _scanNotice;
  String? _error;
  bool _subscriptionRequired = false;
  EssayWritingResult? _result;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(essayWritingDraftProvider),
    );
    _controller.addListener(() {
      ref.read(essayWritingDraftProvider.notifier).state = _controller.text;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(int? levelId) async {
    if (_submitting || _controller.text.trim().isEmpty) return;
    setState(() {
      _submitting = true;
      _error = null;
      _subscriptionRequired = false;
    });
    try {
      final result = await ref
          .read(essayWritingRepositoryProvider)
          .submit(certificateLevelId: levelId, textContent: _controller.text);
      if (!mounted) return;
      ref.invalidate(learnerAnalyticsControllerProvider);
      ref.invalidate(learnerStudyHistoryProvider);
      ref.invalidate(studyAccessProvider);
      setState(() => _result = result);
      ref.read(essayWritingDraftProvider.notifier).state = '';
    } catch (error) {
      if (!mounted) return;
      final isGate = isSubscriptionOrAiGateError(error);
      if (isGate) {
        ref.invalidate(studyAccessProvider);
      }
      setState(() {
        _subscriptionRequired = isGate;
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: context.l10n.essayWritingSubmitUncertain,
        );
      });
      if (isGate) {
        _showAiUnlockModal(
          resolveFeatureAccess(
            ref.read(studyAccessProvider).value,
            'AI_WRITING',
            creditKey: 'writing',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _saveDraft() async {
    final text = _controller.text.trim();
    if (_savingDraft || text.isEmpty) return;
    setState(() {
      _savingDraft = true;
      _error = null;
    });
    try {
      final repo = ref.read(learnerEssayDraftRepositoryProvider);
      final saved = _activeDraftId == null
          ? await repo.createDraft(contentText: text)
          : await repo.updateDraftContent(_activeDraftId!, text);
      if (!mounted) return;
      ref.invalidate(learnerEssayDraftsProvider);
      setState(() => _activeDraftId = saved.id);
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã lưu bản nháp bài viết');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _subscriptionRequired = isSubscriptionOrAiGateError(error);
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể lưu bản nháp lúc này.',
        );
      });
    } finally {
      if (mounted) setState(() => _savingDraft = false);
    }
  }

  /// Same flow as Web "Quét từ ảnh": pick or shoot a photo, OCR it, and put the text in the editor.
  /// An opened draft is rescanned so its stored image follows the new text.
  Future<void> _scanFromImage() async {
    if (_scanning || _savingDraft || _submitting) return;
    final source = await showRikiMobileSheet<_ScanSource>(
      context: context,
      title: 'Quét chữ viết tay từ ảnh',
      builder: (sheetCtx) => const _ScanSourceSheet(),
    );
    if (source == null || !mounted) return;

    final TextScanImage? image;
    try {
      final picker = ref.read(textScanImagePickerProvider);
      image = switch (source) {
        _ScanSource.file => await _pickImageFile(),
        _ScanSource.camera when picker is CameraTextScanImagePicker =>
          await (picker as CameraTextScanImagePicker).pickFromCamera(),
        _ => await picker.pickFromGallery(),
      };
    } on TextScanImageTooLargeException {
      _showScanError('Ảnh vượt quá 10MB. Vui lòng chọn ảnh nhỏ hơn.');
      return;
    } on UnsupportedTextScanImageException {
      _showScanError('Chỉ hỗ trợ ảnh JPG, PNG hoặc WEBP.');
      return;
    } catch (_) {
      _showScanError('Không mở được ảnh. Vui lòng thử lại.');
      return;
    }
    if (image == null || !mounted) return;

    if (_controller.text.trim().isNotEmpty) {
      final replace = await showRikiConfirmationDialog(
        context: context,
        title: 'Thay nội dung bằng kết quả nhận dạng?',
        message: 'Nhận dạng ảnh sẽ thay thế nội dung đang nhập.',
        confirmLabel: 'Thay nội dung',
        cancelLabel: 'Hủy',
        icon: Icons.document_scanner_outlined,
      );
      if (!replace || !mounted) return;
    }

    setState(() {
      _scanning = true;
      _error = null;
      _scanNotice = null;
      _subscriptionRequired = false;
    });
    try {
      final draftId = _activeDraftId;
      final text = draftId == null
          ? (await ref.read(textScanRepositoryProvider).scan(image)).text.trim()
          : await ref
                .read(learnerEssayDraftRepositoryProvider)
                .rescanDraft(
                  draftId,
                  imageBytes: image.bytes,
                  fileName: image.fileName,
                  contentType: image.contentType,
                );
      if (!mounted) return;
      if (draftId != null) ref.invalidate(learnerEssayDraftsProvider);
      if (text.isEmpty) {
        setState(
          () => _error =
              'Không tìm thấy chữ trong ảnh. Hãy chụp rõ hơn rồi thử lại.',
        );
        return;
      }
      _controller.text = text;
      setState(() {
        _scanNotice = draftId == null
            ? 'Đã nhận dạng. Kiểm tra nội dung rồi bấm Lưu bản nháp hoặc Chấm bài.'
            : 'Đã quét lại ảnh và cập nhật bản nháp. Kiểm tra nội dung trước khi chấm.';
      });
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(title: 'Đã nhận dạng xong văn bản từ ảnh.');
    } catch (error) {
      if (!mounted) return;
      final isGate = isSubscriptionOrAiGateError(error);
      if (isGate) {
        ref.invalidate(studyAccessProvider);
      }
      setState(() {
        _subscriptionRequired = isGate;
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể nhận dạng văn bản.',
        );
      });
      if (isGate) {
        _showAiUnlockModal(
          resolveFeatureAccess(
            ref.read(studyAccessProvider).value,
            'AI_WRITING',
            creditKey: 'writing',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _showAiUnlockModal(ResolvedFeatureAccess access) {
    showFeatureUnlockDialog(
      context: context,
      featureLabel: context.l10n.essayWritingTitle,
      isCreditLock: !access.isDisabled,
      isDisabled: access.isDisabled,
      disabledMessage: access.lockReason,
      featureIcon: Icons.edit_note_outlined,
      onBuyPlan: () => context.push(AppRoutes.profileSubscriptions),
    );
  }

  /// File browser (Downloads, Drive, …): an image dropped onto the emulator lands in Download
  /// and shows up here at once, before the photo library indexes it.
  Future<TextScanImage?> _pickImageFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
    );
    if (picked == null) return null;
    return textScanImageFromBytes(
      bytes: await picked.readAsBytes(),
      fileName: picked.name,
    );
  }

  int _writingCost() {
    if (!_hasEssayApiClient(ref)) return 1;
    final cost = resolveFeatureAccess(
      ref.watch(studyAccessProvider).value,
      'AI_WRITING',
      creditKey: 'writing',
    ).creditCost;
    return cost > 0 ? cost : 1;
  }

  void _showScanError(String message) {
    if (mounted) setState(() => _error = message);
  }

  void _openDraftsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.learnerBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => _EssayDraftsSheet(
        onOpenDraft: (detail) {
          Navigator.of(sheetCtx).pop();
          setState(() {
            _activeDraftId = detail.id;
            _result = null;
            _scanNotice = null;
            _error = null;
            _controller.text = detail.contentText;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasClient = _hasEssayApiClient(ref);
    final accessAsync = hasClient ? ref.watch(studyAccessProvider) : null;
    final writingAccess = accessAsync?.whenOrNull(
      data: (access) =>
          resolveFeatureAccess(access, 'AI_WRITING', creditKey: 'writing'),
    );
    final writingLocked =
        writingAccess != null &&
        !writingAccess.isUnknown &&
        !writingAccess.allowed;
    final profile = ref.watch(userProfileControllerProvider).value?.profile;
    final preferredId =
        profile?.targetJlptLevelId ?? profile?.currentStudyLevelId;
    final int? levelId =
        preferredId != null && preferredId > 0 ? preferredId : null;
    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: AppColors.learnerBackground,
          appBar: AppBar(
            title: Text(context.l10n.essayWritingTitle),
            actions: [
              IconButton(
                key: const ValueKey<String>('essay_drafts_button'),
                tooltip: 'Bản nháp bài viết',
                icon: const Icon(Icons.folder_open_rounded),
                onPressed: writingLocked ? null : _openDraftsSheet,
              ),
            ],
          ),
          body: writingLocked
              ? FeatureLockedView(
                  title: writingAccess.isDisabled
                      ? 'Tính năng luyện viết đang tạm ngừng cung cấp'
                      : 'Mở khóa ${context.l10n.essayWritingTitle}',
                  reason:
                      writingAccess.lockReason ??
                      'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
                  featureBadge: writingAccess.isDisabled
                      ? 'Tạm ngừng'
                      : 'Yêu cầu lượt AI',
                  actionLabel: 'Mua gói ngay',
                  isDisabled: writingAccess.isDisabled,
                  onViewPlans: () =>
                      context.push(AppRoutes.profileSubscriptions),
                  onSecondaryAction: () => Navigator.of(context).maybePop(),
                  secondaryLabel: 'Quay lại',
                )
              : ListView(
                  key: const ValueKey<String>('essay_writing_detail'),
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: [
                    Text(
                      context.l10n.essayWritingDescription,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(context.l10n.essayWritingIntro),
                    const SizedBox(height: AppSpacing.space3),
                    const _EssayQuotaBanner(),
                    const SizedBox(height: AppSpacing.space3),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Nội dung bài viết',
                            style: AppTypography.cardTitle,
                          ),
                        ),
                        OutlinedButton.icon(
                          key: const ValueKey<String>(
                            'essay_scan_image_button',
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 40),
                          ),
                          onPressed:
                              _scanning ||
                                  _savingDraft ||
                                  _submitting ||
                                  _result != null
                              ? null
                              : _scanFromImage,
                          icon: const Icon(
                            Icons.document_scanner_outlined,
                            size: 18,
                          ),
                          label: Text(
                            _activeDraftId == null
                                ? 'Quét từ ảnh'
                                : 'Quét lại ảnh',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    TextField(
                      key: const ValueKey<String>('essay_writing_input'),
                    controller: _controller,
                    maxLines: 8,
                    maxLength: 4000,
                    enabled: !_submitting && !_scanning && _result == null,
                    decoration: InputDecoration(
                      hintText: context.l10n.essayWritingInputHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (_scanNotice case final notice? when _result == null) ...[
                    const SizedBox(height: AppSpacing.space2),
                    RikiInfoBanner(message: notice),
                  ],
                  if (_error case final error?) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Text(error, style: TextStyle(color: AppColors.error)),
                    if (_subscriptionRequired) ...[
                      const SizedBox(height: AppSpacing.space2),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          key: const ValueKey<String>('essay_upgrade_button'),
                          onPressed: () =>
                              context.push(AppRoutes.profileSubscriptions),
                          icon: const Icon(Icons.workspace_premium_outlined),
                          label: const Text('Xem gói luyện tập'),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.space3),
                  FilledButton(
                    key: const ValueKey<String>('essay_writing_submit'),
                    onPressed:
                        _submitting ||
                            _result != null ||
                            _controller.text.trim().isEmpty
                        ? null
                        : () => _submit(levelId),
                    child: Text(
                      _submitting
                          ? context.l10n.essayWritingSubmitting
                          : '${context.l10n.essayWritingSubmit} · ${_writingCost()} lượt AI',
                    ),
                  ),
                  if (_result == null) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Wrap(
                      spacing: AppSpacing.space2,
                      runSpacing: AppSpacing.space2,
                      children: [
                        OutlinedButton.icon(
                          key: const ValueKey<String>(
                            'essay_save_draft_button',
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                          ),
                          onPressed:
                              _submitting ||
                                  _savingDraft ||
                                  _controller.text.trim().isEmpty
                              ? null
                              : _saveDraft,
                          icon: const Icon(Icons.save_outlined, size: 18),
                          label: Text(
                            _activeDraftId == null
                                ? 'Lưu bản nháp'
                                : 'Cập nhật bản nháp',
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_result case final result?) ...[
                    const SizedBox(height: AppSpacing.space4),
                    Text(
                      context.l10n.essayWritingSaved(result.submissionId),
                      style: AppTypography.cardTitle,
                    ),
                    if (result.gradingNote case final note?) Text(note),
                    if (result.grading case final grading?)
                      _GradingView(grading: grading),
                    TextButton(
                      onPressed: () {
                        _controller.clear();
                        setState(() {
                          _result = null;
                          _activeDraftId = null;
                          _scanNotice = null;
                        });
                      },
                      child: Text(context.l10n.essayWritingNew),
                    ),
                  ],
                ],
              ),
        ),
        AppLoadingOverlay(
          visible: _submitting,
          title: context.l10n.loadingOverlaySubmittingTitle,
          subtitle: context.l10n.loadingOverlayCompletingSubtitle,
        ),
        AppLoadingOverlay(
          visible: _scanning,
          title: 'Đang nhận dạng chữ viết từ ảnh…',
          subtitle: 'Quá trình này có thể mất vài giây.',
        ),
      ],
    );
  }
}

enum _ScanSource { camera, gallery, file }

class _ScanSourceSheet extends StatelessWidget {
  const _ScanSourceSheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Tải ảnh bài viết tiếng Nhật (JPG, PNG, WEBP, tối đa 10MB) để trích xuất văn bản vào khung soạn thảo.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        ListTile(
          key: const ValueKey<String>('essay_scan_camera'),
          leading: const Icon(Icons.photo_camera_outlined),
          title: const Text('Chụp ảnh bài viết'),
          onTap: () => Navigator.of(context).pop(_ScanSource.camera),
        ),
        ListTile(
          key: const ValueKey<String>('essay_scan_gallery'),
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Chọn ảnh từ thư viện'),
          onTap: () => Navigator.of(context).pop(_ScanSource.gallery),
        ),
        ListTile(
          key: const ValueKey<String>('essay_scan_file'),
          leading: const Icon(Icons.folder_open_outlined),
          title: const Text('Chọn tệp ảnh'),
          subtitle: const Text('Tìm ảnh trong Tải xuống, Drive…'),
          onTap: () => Navigator.of(context).pop(_ScanSource.file),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          'Chụp rõ chữ, đủ ánh sáng và giữ trang giấy ngay ngắn.',
          style: AppTypography.caption.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _GradingView extends StatelessWidget {
  const _GradingView({required this.grading});

  final EssayGrading grading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.space2),
        Text(
          context.l10n.essayWritingScore(
            grading.overallScore.toStringAsFixed(0),
          ),
          style: AppTypography.sectionTitle,
        ),
        for (final criterion in grading.criteria)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${criterion.name}: ${criterion.score.toStringAsFixed(1)}/10',
            ),
            subtitle: Text(criterion.comment),
          ),
        if (grading.strengths.isNotEmpty) ...[
          Text(
            context.l10n.essayWritingStrengths,
            style: AppTypography.cardTitle,
          ),
          for (final item in grading.strengths) Text('• $item'),
        ],
        if (grading.improvements.isNotEmpty) ...[
          Text(
            context.l10n.essayWritingImprovements,
            style: AppTypography.cardTitle,
          ),
          for (final item in grading.improvements) Text('• $item'),
        ],
        if (grading.corrections.isNotEmpty) ...[
          Text(
            context.l10n.essayWritingCorrections,
            style: AppTypography.cardTitle,
          ),
          for (final item in grading.corrections)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${item.original} → ${item.suggestion}'),
              subtitle: Text(item.reason),
            ),
        ],
      ],
    );
  }
}

class _EssayDraftsSheet extends ConsumerWidget {
  const _EssayDraftsSheet({required this.onOpenDraft});

  final ValueChanged<LearnerEssayDetail> onOpenDraft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draftsAsync = ref.watch(learnerEssayDraftsProvider);
    final df = DateFormat('dd/MM HH:mm');

    return FractionallySizedBox(
      heightFactor: 0.78,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space3,
          AppSpacing.space4,
          AppSpacing.space4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Bản nháp bài viết',
                    style: AppTypography.sectionTitle,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.space3),
            Expanded(
              child: draftsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => RikiErrorState(
                  title: 'Không tải được bản nháp',
                  message: 'Vui lòng thử lại.',
                  actionLabel: 'Thử lại',
                  onAction: () => ref.invalidate(learnerEssayDraftsProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return const RikiEmptyState(
                      icon: Icons.edit_note_rounded,
                      title: 'Chưa có bản nháp nào',
                      message:
                          'Lưu bản nháp bài viết hoặc lưu từ màn Quét chữ viết tay để tiếp tục chỉnh sửa tại đây.',
                    );
                  }
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.space2),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return RikiCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title.trim().isNotEmpty
                                        ? item.title
                                        : 'Bản nháp #${item.id}',
                                    style: AppTypography.cardTitle,
                                  ),
                                ),
                                if (item.scannedAt != null)
                                  Text(
                                    df.format(item.scannedAt!.toLocal()),
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                            if (item.previewText.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                item.previewText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () async {
                                    try {
                                      final detail = await ref
                                          .read(
                                            learnerEssayDraftRepositoryProvider,
                                          )
                                          .getDraft(item.id);
                                      onOpenDraft(detail);
                                    } catch (_) {
                                      ref
                                          .read(
                                            rikiToastServiceProvider.notifier,
                                          )
                                          .error(
                                            title:
                                                'Không tải được nội dung bản nháp',
                                          );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Mở viết tiếp'),
                                ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Xóa bản nháp',
                                  onPressed: () async {
                                    try {
                                      await ref
                                          .read(
                                            learnerEssayDraftRepositoryProvider,
                                          )
                                          .deleteDraft(item.id);
                                      ref.invalidate(
                                        learnerEssayDraftsProvider,
                                      );
                                    } catch (_) {
                                      ref
                                          .read(
                                            rikiToastServiceProvider.notifier,
                                          )
                                          .error(
                                            title: 'Không xóa được bản nháp',
                                          );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool _hasEssayApiClient(WidgetRef ref) {
  try {
    ref.watch(apiClientProvider);
    return true;
  } catch (_) {
    return false;
  }
}

class _EssayQuotaBanner extends ConsumerWidget {
  const _EssayQuotaBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_hasEssayApiClient(ref)) {
      return const SizedBox.shrink();
    }
    final accessAsync = ref.watch(studyAccessProvider);
    return accessAsync.maybeWhen(
      data: (access) {
        final resolved = resolveFeatureAccess(
          access,
          'AI_WRITING',
          creditKey: 'writing',
        );
        if (!resolved.allowed) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space3),
            child: FeatureLockedView(
              compact: true,
              title: resolved.isDisabled
                  ? 'Tính năng luyện viết đang tạm ngừng cung cấp'
                  : 'Cần mở khóa luyện viết tiếng Nhật',
              reason:
                  resolved.lockReason ??
                  'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.',
              featureBadge: resolved.isDisabled
                  ? 'Tạm ngưng hệ thống'
                  : 'Yêu cầu lượt AI',
              actionLabel: 'Mua gói ngay',
              isDisabled: resolved.isDisabled,
              onViewPlans: () => context.push(AppRoutes.profileSubscriptions),
            ),
          );
        }
        // Like Web: one shared AI wallet, each grading costs the feature's credit price.
        final remaining = resolved.creditsRemaining > 0
            ? resolved.creditsRemaining
            : (access.unifiedAiUsesRemaining > 0
                  ? access.unifiedAiUsesRemaining
                  : (access.writingUsesRemaining > 0
                        ? access.writingUsesRemaining
                        : access.aiGradingUsesRemaining));
        final cost = resolved.creditCost > 0 ? resolved.creditCost : 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space3),
          child: Align(
            alignment: Alignment.centerLeft,
            child: RikiStatusBadge(
              key: const ValueKey<String>('essay_quota_badge'),
              label: 'Lượt AI còn lại: $remaining · $cost lượt/lần chấm',
              icon: Icons.bolt_rounded,
              tone: remaining >= cost
                  ? RikiStatusTone.info
                  : RikiStatusTone.warning,
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
