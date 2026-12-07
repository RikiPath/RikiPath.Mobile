import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/sakura_loading.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_path_repository.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/adaptive_roadmap_sections.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/learning_header.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/learning_state_views.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/standard_roadmap_view.dart';
import 'package:rikipath_mobile/features/placement_test/application/placement_test_controller.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test_repository.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';

class LearningRoadmapScreen extends ConsumerStatefulWidget {
  const LearningRoadmapScreen({this.aiOnly = false, super.key});

  final bool aiOnly;

  @override
  ConsumerState<LearningRoadmapScreen> createState() =>
      _LearningRoadmapScreenState();
}

class _LearningRoadmapScreenState extends ConsumerState<LearningRoadmapScreen> {
  bool _isPreparingPreview = false;
  bool _isSwitchingMode = false;
  LearningMode? _selectedMode;
  String? _previewError;
  int? _updatingDay;
  String? _dayError;
  Timer? _generationPollTimer;

  @override
  void dispose() {
    _generationPollTimer?.cancel();
    super.dispose();
  }

  void _startGenerationPolling() {
    _generationPollTimer?.cancel();
    _generationPollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) {
        if (!mounted) return;
        ref.invalidate(learningPathGenerationStatusProvider);
      },
    );
  }

  void _stopGenerationPolling() {
    _generationPollTimer?.cancel();
    _generationPollTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final roadmapState = ref.watch(standardRoadmapProvider);
    final placementState = ref.watch(placementTestStatusProvider);
    final pathState = ref.watch(learningPathControllerProvider);
    final activeState = ref.watch(activeLearningPathProvider);
    final accessState = ref.watch(studyAccessProvider);
    final generationStatusState = ref.watch(
      learningPathGenerationStatusProvider,
    );
    final hasSelfStudyPlan = accessState.hasValue
        ? resolveFeatureAccess(
            accessState.requireValue,
            'LESSONS_CONTENT',
          ).allowed
        : null;
    final activePath = activeState.asData?.value;
    final latestPath = pathState.asData?.value;
    final generationStatus = generationStatusState.asData?.value;
    final roadmap = roadmapState.asData?.value;
    final placement = placementState.asData?.value;
    final eligible =
        placement?.hasCompletedPlacementTest == true &&
        placement?.isReadyForLearningPath == true;

    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: AppColors.learnerBackground,
      appBar: LearningHeader.detail(
        title: widget.aiOnly
            ? 'Lộ trình cá nhân hóa'
            : l10nRoadmapTitle(context),
        subtitle: widget.aiOnly
            ? 'Xem và quản lý hành trình học của bạn'
            : roadmap == null
            ? context.l10n.loadingRoadmap
            : context.l10n.standardRoadmapProgress(
                roadmap.completedLessons,
                roadmap.totalLessons,
              ),
        onBack: () => _goBack(context),
      ),
      body: SafeArea(
        top: false,
        child: roadmapState.when(
          loading: () => const LearningLoadingView(),
          error: (error, _) {
            final code = error is ApiError ? error.errorCode : null;
            if (code == 'STUDY_LEVEL_REQUIRED') {
              return _SetupRequiredRoadmapView(
                title: 'Bắt đầu hành trình chinh phục JLPT',
                description:
                    'Thiết lập mục tiêu JLPT (N5–N2) và thời lượng học mỗi ngày trước khi mở lộ trình.',
                primaryLabel: 'Đặt mục tiêu JLPT',
                onPrimary: () =>
                    context.push('${AppRoutes.onboarding}?from=roadmap'),
              );
            }
            if (code == 'STANDARD_ROADMAP_PLACEMENT_REQUIRED' ||
                code == 'PLACEMENT_IN_PROGRESS' ||
                code == 'PLACEMENT_PENDING_SUBMISSION') {
            return _SetupRequiredRoadmapView(
              title: code == 'PLACEMENT_IN_PROGRESS'
                  ? 'Hoàn tất bài đánh giá năng lực để mở lộ trình'
                  : 'Chọn cách bắt đầu lộ trình JLPT của bạn',
              description:
                  'Làm bài đánh giá năng lực để mở khóa lộ trình cá nhân hóa, hoặc bỏ qua để học ngay theo lộ trình hệ thống đề xuất.',
              primaryLabel: code == 'PLACEMENT_IN_PROGRESS'
                  ? 'Tiếp tục đánh giá năng lực'
                  : 'Bắt đầu đánh giá năng lực',
              onPrimary: () => context.push(AppRoutes.placementTest),
              secondaryLabel: 'Bỏ qua và sử dụng lộ trình tiêu chuẩn',
              onSecondary: () async {
                final repo = ref.read(placementTestRepositoryProvider);
                final roadmapRepo = ref.read(standardRoadmapRepositoryProvider);
                if (repo is PlacementSkipRepository) {
                  await (repo as PlacementSkipRepository).skip();
                } else if (roadmapRepo is AdaptiveRoadmapRepository) {
                  await (roadmapRepo as AdaptiveRoadmapRepository).activate();
                }
                ref.invalidate(placementTestStatusProvider);
                ref.invalidate(learnerSetupStateProvider);
                ref.invalidate(standardRoadmapProvider);
              },
            );
          }
          return LearningErrorView(
            onRetry: () => ref.invalidate(standardRoadmapProvider),
          );
        },
        data: (data) => StandardRoadmapView(
          showStandard:
              !widget.aiOnly &&
              (_selectedMode ?? data.learningMode) != LearningMode.aiPersonalized,
          roadmap: data,
          selectedMode: widget.aiOnly
              ? LearningMode.aiPersonalized
              : (_selectedMode ?? data.learningMode),
          isSwitchingMode: _isSwitchingMode,
          hasSelfStudyPlan: hasSelfStudyPlan,
          generationStatus: generationStatus,
          onSwitchMode: widget.aiOnly ? null : _switchMode,
          onOpenCheckpoint: _openCheckpointSheet,
          onOpenStageDetail: (stage) => context.push(
            AppRoutes.learnRoadmapStage(stage.stageId),
          ),
          onOpenPersonalizedPhase: (idx) => context.push(
            AppRoutes.learnPersonalizedPhase(idx),
          ),
          onShowAiHistory: _showAiHistorySheet,
          onOpenLesson: (lessonId) => context.push(
            AppRoutes.lesson(lessonId, from: 'roadmap'),
          ),
          onRefresh: () => _refresh(ref),
            canGenerateAiPath: eligible,
            hasCompletedPlacement: placement?.hasCompletedPlacementTest == true,
            isGeneratingAiPath: pathState.isLoading || _isPreparingPreview,
            aiPathError:
                _previewError ?? _pathError(context, pathState, placementState),
            aiPath: activePath ?? latestPath,
            hasPendingPreview:
                latestPath?.status == LearningPathStatus.draft &&
                latestPath?.pathId != null,
            onUpdateAiDay: _updateAiDay,
            updatingAiDay: _updatingDay,
            aiDayError: _dayError,
            onGenerateAiPath: () async {
              if (eligible) {
                if (latestPath?.status == LearningPathStatus.draft &&
                    latestPath?.pathId != null) {
                  _showExistingPreview(latestPath!);
                } else if (activePath != null || latestPath != null) {
                  _previewReplacement(data);
                } else {
                  _startGenerationPolling();
                  final generated = await ref
                      .read(learningPathControllerProvider.notifier)
                      .generate();
                  _stopGenerationPolling();
                  ref.invalidate(learningPathGenerationStatusProvider);
                  if (generated) {
                    ref.invalidate(activeLearningPathProvider);
                    ref.invalidate(learnerSetupStateProvider);
                  }
                }
              }
            },
          ),
        ),
      ),
        ),
        AppLoadingOverlay(
          visible: pathState.isLoading || _isPreparingPreview,
          title: 'Đang tạo lộ trình cá nhân hóa',
          subtitle: context.l10n.loadingOverlayCompletingSubtitle,
        ),
      ],
    );
  }

  String l10nRoadmapTitle(BuildContext context) =>
      context.l10n.standardRoadmapTitle;

  Future<void> _switchMode(LearningMode nextMode) async {
    if (_isSwitchingMode) return;
    setState(() {
      _isSwitchingMode = true;
      _selectedMode = nextMode;
    });
    try {
      final profileRepo = ref.read(userProfileRepositoryProvider);
      if (profileRepo is LearnerSetupStateRepository) {
        await (profileRepo as LearnerSetupStateRepository).setRoadmapMode(
          mode: nextMode,
        );
        ref.invalidate(userProfileControllerProvider);
        ref.invalidate(learnerSetupStateProvider);
        ref.invalidate(standardRoadmapProvider);
      }
      if (!mounted) return;
      ref.read(rikiToastServiceProvider.notifier).success(
            title: nextMode == LearningMode.aiPersonalized
                ? 'Đã chuyển sang Lộ trình cá nhân hóa'
                : 'Đã chuyển sang Lộ trình hệ thống đề xuất',
          );
    } catch (error) {
      if (!mounted) return;
      setState(() => _selectedMode = null);
      ref.read(rikiToastServiceProvider.notifier).error(
            title: context.l10n.toastActionFailedTitle,
            description: appErrorMessage(
              error,
              context.l10n,
              fallback: 'Không thể chuyển chế độ lộ trình.',
            ),
          );
    } finally {
      if (mounted) setState(() => _isSwitchingMode = false);
    }
  }

  Future<void> _openCheckpointSheet(RoadmapCheckpoint checkpoint) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RoadmapCheckpointSheet(
        checkpoint: checkpoint,
        onCompleted: () {
          ref.invalidate(standardRoadmapProvider);
          ref.invalidate(learnerSetupStateProvider);
        },
      ),
    );
  }

  Future<void> _showAiHistorySheet() async {
    final repo = ref.read(learningPathRepositoryProvider);
    if (repo is! LearningPathVersionRepository) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => AiRoadmapHistorySheet(
        repository: repo as LearningPathVersionRepository,
      ),
    );
  }

  Future<void> _updateAiDay(int day, {required bool complete}) async {
    if (_updatingDay != null) return;
    setState(() {
      _updatingDay = day;
      _dayError = null;
    });
    try {
      final repository = ref.read(learningPathRepositoryProvider);
      if (repository is! LearningPathDayRepository) {
        throw StateError('Learning Path day actions are unavailable.');
      }
      final dayRepository = repository as LearningPathDayRepository;
      final updated = complete
          ? await dayRepository.completeDay(day)
          : await dayRepository.startDay(day);
      ref.read(learningPathControllerProvider.notifier).showServerPath(updated);
      ref.invalidate(activeLearningPathProvider);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _dayError = appErrorMessage(
          error,
          context.l10n,
          fallback: 'Không thể cập nhật ngày học. Vui lòng thử lại.',
        );
      });
    } finally {
      if (mounted) setState(() => _updatingDay = null);
    }
  }

  Future<void> _previewReplacement(StandardRoadmap roadmap) async {
    if (_isPreparingPreview) return;
    setState(() {
    _isPreparingPreview = true;
    _previewError = null;
    });
    _startGenerationPolling();
    try {
      final repository = ref.read(learningPathRepositoryProvider);
      if (repository is! LearningPathVersionRepository) {
        throw StateError('Learning Path preview is unavailable.');
      }
      final versionRepository = repository as LearningPathVersionRepository;
      final preview = await versionRepository.preview(
        startingJlptLevelId: roadmap.currentStudyLevelId,
        targetJlptLevelId: roadmap.targetJlptLevelId,
      );
      if (preview.pathId == null) {
        throw const FormatException('Learning Path preview has no ID.');
      }
      if (!mounted) return;
      _stopGenerationPolling();
      setState(() => _isPreparingPreview = false);
      await _presentPreview(preview, versionRepository);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _previewError = appErrorMessage(
          error,
          context.l10n,
          fallback: context.l10n.learningPathPreviewFailed,
        );
      });
    } finally {
      _stopGenerationPolling();
      if (mounted) setState(() => _isPreparingPreview = false);
    }
  }

  Future<void> _showExistingPreview(RecommendedLearningPath preview) async {
    final repository = ref.read(learningPathRepositoryProvider);
    if (repository is! LearningPathVersionRepository) return;
    await _presentPreview(preview, repository as LearningPathVersionRepository);
  }

  Future<void> _presentPreview(
    RecommendedLearningPath preview,
    LearningPathVersionRepository repository,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LearningPathPreviewDialog(
        preview: preview,
        repository: repository,
        onChanged: () {
          ref.invalidate(learningPathControllerProvider);
          ref.invalidate(activeLearningPathProvider);
        },
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(standardRoadmapProvider);
    ref.invalidate(placementTestStatusProvider);
    ref.invalidate(learningPathControllerProvider);
    ref.invalidate(activeLearningPathProvider);
    await ref.read(standardRoadmapProvider.future);
  }

  String? _pathError(
    BuildContext context,
    AsyncValue<Object?> pathState,
    AsyncValue<Object?> placementState,
  ) {
    if (placementState.hasError) {
      return appErrorMessage(
        placementState.error!,
        context.l10n,
        fallback: context.l10n.checkConnectionRetry,
      );
    }
    if (pathState.hasError) {
      final error = pathState.error!;
      if (error is ValidationError) {
        return context.l10n.learningPathRequirements;
      }
      return appErrorMessage(
        error,
        context.l10n,
        fallback: context.l10n.learningPathGenerateFailed,
      );
    }
    return null;
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.learn);
  }
}

class _LearningPathPreviewDialog extends StatefulWidget {
  const _LearningPathPreviewDialog({
    required this.preview,
    required this.repository,
    required this.onChanged,
  });

  final RecommendedLearningPath preview;
  final LearningPathVersionRepository repository;
  final VoidCallback onChanged;

  @override
  State<_LearningPathPreviewDialog> createState() =>
      _LearningPathPreviewDialogState();
}

class _LearningPathPreviewDialogState
    extends State<_LearningPathPreviewDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _finish({required bool confirm}) async {
    final pathId = widget.preview.pathId;
    if (_busy || pathId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await runWithAppLoadingOverlay<void>(
        context,
        title: context.l10n.loadingOverlayProcessingTitle,
        subtitle: context.l10n.loadingOverlayCompletingSubtitle,
        action: () async {
          if (confirm) {
            await widget.repository.confirmPreview(pathId);
          } else {
            await widget.repository.cancelPreview(pathId);
          }
          widget.onChanged();
        },
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = appErrorMessage(
          error,
          context.l10n,
          fallback: context.l10n.learningPathPreviewFailed,
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        key: const ValueKey<String>('ai_learning_path_preview_dialog'),
        title: const Text('Đề xuất lộ trình mới'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.preview.summary),
              const SizedBox(height: AppSpacing.space2),
              const Text(
                'Lộ trình đang học chỉ được thay thế sau khi bạn xác nhận. '
                'Tiến độ và lịch sử bài học cũ vẫn được lưu.',
              ),
              if (_error case final message?) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(message, style: TextStyle(color: AppColors.error)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey<String>('ai_learning_path_cancel_preview'),
            onPressed: _busy ? null : () => _finish(confirm: false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey<String>('ai_learning_path_confirm_preview'),
            onPressed: _busy ? null : () => _finish(confirm: true),
            child: Text(context.l10n.confirm),
          ),
        ],
      ),
    );
  }
}

class _SetupRequiredRoadmapView extends StatefulWidget {
  const _SetupRequiredRoadmapView({
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String description;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final Future<void> Function()? onSecondary;

  @override
  State<_SetupRequiredRoadmapView> createState() =>
      _SetupRequiredRoadmapViewState();
}

class _SetupRequiredRoadmapViewState extends State<_SetupRequiredRoadmapView> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          padding: const EdgeInsets.all(AppSpacing.space5),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.route_rounded,
                size: 40,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                widget.title,
                style: AppTypography.sectionTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                widget.description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.space3),
                Text(
                  _error!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.space5),
              FilledButton(
                onPressed: _busy ? null : widget.onPrimary,
                child: Text(widget.primaryLabel),
              ),
              if (widget.secondaryLabel != null &&
                  widget.onSecondary != null) ...[
                const SizedBox(height: AppSpacing.space2),
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() {
                            _busy = true;
                            _error = null;
                          });
                          try {
                            await widget.onSecondary!();
                          } catch (_) {
                            if (mounted) {
                              setState(() {
                                _error =
                                    'Chưa lưu được lựa chọn bỏ qua đánh giá năng lực. Vui lòng thử lại.';
                              });
                            }
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: Text(
                    _busy ? 'Đang kích hoạt…' : widget.secondaryLabel!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
