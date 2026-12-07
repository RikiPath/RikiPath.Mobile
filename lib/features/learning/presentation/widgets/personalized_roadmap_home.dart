import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/utils/student_display_formatters.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/catalog/application/jlpt_catalog_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/learning/domain/learning_snapshot.dart';
import 'package:rikipath_mobile/features/learning/domain/recommended_learning_path.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap.dart';
import 'package:rikipath_mobile/features/learning/domain/standard_roadmap_repository.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/adaptive_roadmap_sections.dart';
import 'package:rikipath_mobile/features/learning/presentation/widgets/standard_roadmap_view.dart';
import 'package:rikipath_mobile/features/placement_test/application/placement_test_controller.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test.dart';
import 'package:rikipath_mobile/features/placement_test/domain/placement_test_repository.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';

/// Hiển thị trình chuyển 2 lộ trình (Hệ thống đề xuất & Lộ trình AI) trên tab Học tập.
class PersonalizedRoadmapHome extends ConsumerStatefulWidget {
  const PersonalizedRoadmapHome({required this.onShowLessons, super.key});

  final VoidCallback onShowLessons;

  @override
  ConsumerState<PersonalizedRoadmapHome> createState() =>
      _PersonalizedRoadmapHomeState();
}

class _PersonalizedRoadmapHomeState
    extends ConsumerState<PersonalizedRoadmapHome> {
  LearningMode? _selectedMode;

  Future<void> _selectMode(
    LearningMode mode, {
    required bool canSyncAiMode,
  }) async {
    if (_selectedMode != mode) {
      setState(() => _selectedMode = mode);
    }
    if (mode == LearningMode.aiPersonalized && !canSyncAiMode) {
      return;
    }
    try {
      final profileRepo = ref.read(userProfileRepositoryProvider);
      if (profileRepo is LearnerSetupStateRepository) {
        await (profileRepo as LearnerSetupStateRepository).setRoadmapMode(
          mode: mode,
        );
        if (!mounted) return;
        ref.invalidate(userProfileControllerProvider);
        ref.invalidate(learnerSetupStateProvider);
      }
    } catch (_) {
      // Best-effort sync; switcher remains responsive locally.
    }
  }

  @override
  Widget build(BuildContext context) {
    final pathState = ref.watch(activeLearningPathProvider);
    final placementState = ref.watch(placementTestStatusProvider);
    final profileState = ref.watch(userProfileControllerProvider);

    final activePath = pathState.asData?.value;
    final placement = placementState.asData?.value;
    final profile = profileState.asData?.value.profile;

    final hasActiveAi = activePath?.status == LearningPathStatus.active;
    final aiUnlocked =
        hasActiveAi || placement?.hasCompletedPlacementTest == true;

    final effectiveMode =
        _selectedMode ??
        (hasActiveAi
            ? LearningMode.aiPersonalized
            : (profile?.learningMode == LearningMode.standard &&
                      placement?.placementDecision == PlacementDecision.skipped
                  ? LearningMode.standard
                  : LearningMode.aiPersonalized));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
          child: _RoadmapModeSelector(
            selected: effectiveMode,
            aiLocked: !aiUnlocked,
            onSelect: (mode) => unawaited(
              _selectMode(mode, canSyncAiMode: aiUnlocked),
            ),
          ),
        ),
        Expanded(
          child: effectiveMode == LearningMode.standard
              ? _EmbeddedStandardRoadmapView(onShowLessons: widget.onShowLessons)
              : _buildAiRoadmapContent(context, pathState, placementState),
        ),
      ],
    );
  }

  Widget _buildAiRoadmapContent(
    BuildContext context,
    AsyncValue<RecommendedLearningPath?> pathState,
    AsyncValue<PlacementTestStatus> placementState,
  ) {
    return pathState.when(
      loading: () =>
          SakuraSectionLoading(title: context.l10n.loadingOverlayDataTitle),
      error: (_, _) => _RoadmapMessage(
        title: 'Chưa tải được lộ trình',
        description:
            'Vui lòng kiểm tra kết nối rồi thử lại. Bài học có sẵn vẫn có thể truy cập.',
        onPrimary: () => ref.invalidate(activeLearningPathProvider),
        primaryLabel: 'Thử lại',
        onShowLessons: widget.onShowLessons,
      ),
      data: (path) {
        if (path?.status == LearningPathStatus.active) {
          return _ActiveRoadmap(path: path!);
        }
        return placementState.when(
          loading: () =>
              SakuraSectionLoading(title: context.l10n.loadingOverlayDataTitle),
          error: (_, _) => _RoadmapMessage(
            title: 'Chưa tải được trạng thái đánh giá',
            description:
                'Vui lòng kiểm tra kết nối rồi thử lại. Bài học có sẵn vẫn có thể truy cập.',
            onPrimary: () => ref.invalidate(placementTestStatusProvider),
            primaryLabel: 'Thử lại',
            onShowLessons: widget.onShowLessons,
          ),
          data: (placement) =>
              !placement.hasCompletedPlacementTest &&
                  !placement.isReadyForLearningPath &&
                  placement.targetJlptLevelId == null &&
                  placement.placementDecision != PlacementDecision.skipped
              ? _RoadmapMessage(
                  title: 'Bạn chưa có lộ trình cá nhân hóa',
                  description:
                      'Thiết lập mục tiêu JLPT và hoàn thành đánh giá năng lực để RikiPath khởi tạo lộ trình phù hợp với bạn.',
                  onPrimary: () =>
                      context.push('${AppRoutes.onboarding}?from=roadmap'),
                  primaryLabel: 'Đặt mục tiêu JLPT',
                  onShowLessons: widget.onShowLessons,
                )
              : !placement.hasCompletedPlacementTest
              ? (placement.placementDecision == PlacementDecision.skipped
                    ? _RoadmapMessage(
                        title: 'Lộ trình tiêu chuẩn đã sẵn sàng',
                        description:
                            'Bạn đã bỏ qua đánh giá năng lực. Mở lộ trình hệ thống đề xuất ngay hoặc làm bài đánh giá để mở khóa lộ trình cá nhân hóa.',
                        onPrimary: () => _selectMode(
                          LearningMode.standard,
                          canSyncAiMode: false,
                        ),
                        primaryLabel: 'Mở lộ trình hệ thống',
                        onShowLessons: widget.onShowLessons,
                      )
                    : _RoadmapMessage(
                        title: 'Bạn chưa có lộ trình cá nhân hóa',
                        description:
                            'Làm bài đánh giá năng lực để mở lộ trình cá nhân hóa, hoặc bỏ qua để sử dụng lộ trình hệ thống đề xuất.',
                        onPrimary: () => context.push(AppRoutes.placementTest),
                        primaryLabel: 'Bắt đầu đánh giá năng lực',
                        onShowLessons: widget.onShowLessons,
                      ))
              : _NoActiveRoadmap(
                  isEligible: placement.isReadyForLearningPath,
                  onShowLessons: widget.onShowLessons,
                ),
        );
      },
    );
  }
}

class _RoadmapModeSelector extends StatelessWidget {
  const _RoadmapModeSelector({
    required this.selected,
    required this.aiLocked,
    required this.onSelect,
  });

  final LearningMode selected;
  final bool aiLocked;
  final ValueChanged<LearningMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Container(
      key: const ValueKey<String>('learn_roadmap_mode_switcher'),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModePillButton(
              buttonKey: const ValueKey<String>('learn_roadmap_mode_standard'),
              icon: Icons.route_outlined,
              label: 'Lộ trình hệ thống đề xuất',
              selected: selected == LearningMode.standard,
              reduceMotion: reduceMotion,
              onTap: () => onSelect(LearningMode.standard),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModePillButton(
              buttonKey: const ValueKey<String>('learn_roadmap_mode_ai'),
              icon: Icons.auto_awesome_outlined,
              trailingIcon: aiLocked ? Icons.lock_outline_rounded : null,
              label: 'Lộ trình AI',
              selected: selected == LearningMode.aiPersonalized,
              reduceMotion: reduceMotion,
              onTap: () => onSelect(LearningMode.aiPersonalized),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModePillButton extends StatelessWidget {
  const _ModePillButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
    this.trailingIcon,
  });

  final Key buttonKey;
  final IconData icon;
  final IconData? trailingIcon;
  final String label;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.brandPrimaryPressed : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: buttonKey,
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: AppColors.neutralShadow,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: fg),
                    const SizedBox(width: 5),
                    Text(
                      label,
                      style: AppTypography.metadata.copyWith(
                        color: fg,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: 4),
                      Icon(trailingIcon, size: 13, color: fg),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmbeddedStandardRoadmapView extends ConsumerStatefulWidget {
  const _EmbeddedStandardRoadmapView({required this.onShowLessons});

  final VoidCallback onShowLessons;

  @override
  ConsumerState<_EmbeddedStandardRoadmapView> createState() =>
      _EmbeddedStandardRoadmapViewState();
}

class _EmbeddedStandardRoadmapViewState
    extends ConsumerState<_EmbeddedStandardRoadmapView> {
  bool _activating = false;

  Future<void> _activateStandardRoadmap() async {
    if (_activating) return;
    setState(() => _activating = true);
    try {
      final placementRepo = ref.read(placementTestRepositoryProvider);
      final roadmapRepo = ref.read(standardRoadmapRepositoryProvider);
      if (placementRepo is PlacementSkipRepository) {
        await (placementRepo as PlacementSkipRepository).skip();
      } else if (roadmapRepo is AdaptiveRoadmapRepository) {
        await (roadmapRepo as AdaptiveRoadmapRepository).activate();
      }
      ref.invalidate(placementTestStatusProvider);
      ref.invalidate(learnerSetupStateProvider);
      ref.invalidate(standardRoadmapProvider);
    } finally {
      if (mounted) setState(() => _activating = false);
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

  @override
  Widget build(BuildContext context) {
    final roadmapState = ref.watch(standardRoadmapProvider);
    final placement = ref.watch(placementTestStatusProvider).asData?.value;
    final accessState = ref.watch(studyAccessProvider);
    final hasSelfStudyPlan = accessState.hasValue
        ? resolveFeatureAccess(
            accessState.requireValue,
            'LESSONS_CONTENT',
          ).allowed
        : null;

    return roadmapState.when(
      loading: () =>
          SakuraSectionLoading(title: context.l10n.loadingOverlayDataTitle),
      error: (error, _) {
        final code = error is ApiError ? error.errorCode : null;
        if (code == 'STUDY_LEVEL_REQUIRED') {
          return _RoadmapMessage(
            title: 'Bắt đầu lộ trình hệ thống đề xuất',
            description:
                'Thiết lập mục tiêu JLPT (N5–N2) và thời lượng học mỗi ngày trước khi mở lộ trình.',
            primaryLabel: 'Đặt mục tiêu JLPT',
            onPrimary: () =>
                context.push('${AppRoutes.onboarding}?from=roadmap'),
            onShowLessons: widget.onShowLessons,
          );
        }
        if (code == 'STANDARD_ROADMAP_PLACEMENT_REQUIRED' ||
            code == 'PLACEMENT_IN_PROGRESS' ||
            code == 'PLACEMENT_PENDING_SUBMISSION') {
          return _RoadmapMessage(
            title: 'Mở lộ trình hệ thống đề xuất',
            description:
                'Bạn có thể làm bài đánh giá năng lực hoặc kích hoạt ngay lộ trình tiêu chuẩn theo trình độ hiện tại.',
            primaryLabel: _activating
                ? 'Đang kích hoạt…'
                : 'Dùng lộ trình hệ thống đề xuất',
            onPrimary: _activating ? null : _activateStandardRoadmap,
            onShowLessons: widget.onShowLessons,
          );
        }
        return _RoadmapMessage(
          title: 'Chưa tải được lộ trình hệ thống đề xuất',
          description:
              'Vui lòng kiểm tra kết nối rồi thử lại. Bài học có sẵn vẫn có thể truy cập.',
          primaryLabel: 'Thử lại',
          onPrimary: () => ref.invalidate(standardRoadmapProvider),
          onShowLessons: widget.onShowLessons,
        );
      },
      data: (roadmap) => StandardRoadmapView(
        showStandard: true,
        showAiSection: false,
        roadmap: roadmap,
        hasSelfStudyPlan: hasSelfStudyPlan,
        onSwitchMode: null,
        onOpenCheckpoint: _openCheckpointSheet,
        onOpenStageDetail: (stage) =>
            context.push(AppRoutes.learnRoadmapStage(stage.stageId)),
        onOpenLesson: (lessonId) =>
            context.push(AppRoutes.lesson(lessonId, from: 'roadmap')),
        onRefresh: () async {
          ref.invalidate(standardRoadmapProvider);
          ref.invalidate(studyAccessProvider);
          await ref.read(standardRoadmapProvider.future);
        },
        canGenerateAiPath: false,
        hasCompletedPlacement: placement?.hasCompletedPlacementTest == true,
        isGeneratingAiPath: false,
        aiPathError: null,
        aiPath: null,
        onGenerateAiPath: () {},
      ),
    );
  }
}

class _NoActiveRoadmap extends ConsumerWidget {
  const _NoActiveRoadmap({
    required this.isEligible,
    required this.onShowLessons,
  });

  final bool isEligible;
  final VoidCallback onShowLessons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latestState = ref.watch(learningPathControllerProvider);
    return latestState.when(
      loading: () =>
          SakuraSectionLoading(title: context.l10n.loadingOverlayDataTitle),
      error: (_, _) => _RoadmapMessage(
        title: 'Chưa tải được bản xem trước',
        description: 'Vui lòng kiểm tra kết nối rồi thử lại.',
        primaryLabel: 'Thử lại',
        onPrimary: () => ref.invalidate(learningPathControllerProvider),
        onShowLessons: onShowLessons,
      ),
      data: (latest) {
        if (latest?.status == LearningPathStatus.active) {
          return _ActiveRoadmap(path: latest!);
        }
        final hasDraft = latest?.status == LearningPathStatus.draft;
        return _RoadmapMessage(
          title: hasDraft
              ? 'Bản xem trước đang chờ xác nhận'
              : isEligible
              ? 'Bạn đã hoàn thành đánh giá đầu vào'
              : 'Cần hoàn thiện mục tiêu học tập',
          description: hasDraft
              ? 'Xem và xác nhận lộ trình đề xuất trước khi bắt đầu học.'
              : isEligible
              ? 'Hãy tạo và xác nhận bản xem trước để bắt đầu lộ trình cá nhân hóa.'
              : 'Kết quả đánh giá đã có, nhưng mục tiêu học tập chưa đủ điều kiện tạo lộ trình.',
          onPrimary: isEligible
              ? () => context.push('${AppRoutes.learnRoadmap}?mode=ai')
              : () => context.push(AppRoutes.profileJlptGoal),
          primaryLabel: hasDraft
              ? 'Xem bản xem trước'
              : isEligible
              ? 'Tạo lộ trình cá nhân hóa'
              : 'Đặt mục tiêu JLPT',
          onShowLessons: onShowLessons,
        );
      },
    );
  }
}

class _RoadmapMessage extends StatelessWidget {
  const _RoadmapMessage({
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.onShowLessons,
    this.onPrimary,
  });

  final String title;
  final String description;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final VoidCallback onShowLessons;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey('learning_no_personalized_roadmap'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 176,
            child: Image.asset(
              'assets/images/learning/sakura_roadmap_hero.png',
              width: double.infinity,
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionTitle.copyWith(
                    color: AppColors.learnerTextPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (onPrimary != null) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('learning_roadmap_primary_action'),
                      onPressed: onPrimary,
                      child: Text(primaryLabel),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                TextButton(
                  key: const ValueKey('learning_show_existing_lessons'),
                  onPressed: onShowLessons,
                  child: const Text('Khám phá Thư viện'),
                ),
                const Text(
                  'Bạn vẫn có thể học các bài học có sẵn mà không cần làm bài đánh giá.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum _LessonFilter { all, todo, done }

/// Một bài trong lộ trình kèm tiến độ đã xác nhận và tiêu đề đã làm sạch.
class _RoadmapEntry {
  _RoadmapEntry({
    required this.lesson,
    required this.day,
    required this.recommendedIndex,
    required this.progress,
  }) : parsed = StudentDisplayFormatters.parseCleanLessonTitle(lesson.title);

  final RecommendedLesson lesson;
  final int? day;
  final int recommendedIndex;
  final LearningLessonSummary? progress;
  final CleanLessonTitle parsed;

  bool get isCompleted => progress?.isCompleted == true;
  bool get isStarted => !isCompleted && (progress?.progressPercent ?? 0) > 0;
  String get badge => parsed.lessonBadge ?? 'Bài ${recommendedIndex + 1}';
}

class _RoadmapStage {
  const _RoadmapStage({
    required this.index,
    required this.chipLabel,
    required this.title,
    required this.focus,
    required this.entries,
  });

  final int index;
  final String chipLabel;
  final String title;
  final String focus;
  final List<_RoadmapEntry> entries;

  int get completed => entries.where((entry) => entry.isCompleted).length;
}

const Map<String, int> _levelRank = <String, int>{
  'N5': 0,
  'N4': 1,
  'N3': 2,
  'N2': 3,
  'N1': 4,
};

/// Bài theo đúng thứ tự số bài khi mọi tiêu đề có mã `[Nx-n]`; nếu không,
/// giữ thứ tự đề xuất của lộ trình.
List<_RoadmapEntry> _orderedEntries(List<_RoadmapEntry> entries) {
  if (entries.isEmpty ||
      entries.any((entry) => entry.parsed.orderIndex == null)) {
    return entries;
  }
  return List<_RoadmapEntry>.of(entries)..sort((a, b) {
    final level = (_levelRank[a.parsed.levelCode] ?? 9).compareTo(
      _levelRank[b.parsed.levelCode] ?? 9,
    );
    if (level != 0) return level;
    final order = a.parsed.orderIndex!.compareTo(b.parsed.orderIndex!);
    if (order != 0) return order;
    return a.recommendedIndex.compareTo(b.recommendedIndex);
  });
}

List<_RoadmapStage> _buildStages(
  RecommendedLearningPath path,
  Map<int, LearningLessonSummary> progressById,
) {
  final entries = <_RoadmapEntry>[];
  var position = 0;
  for (final day in path.dailySchedules) {
    for (final lesson in day.lessons) {
      entries.add(
        _RoadmapEntry(
          lesson: lesson,
          day: day.day,
          recommendedIndex: position++,
          progress: progressById[lesson.lessonId],
        ),
      );
    }
  }
  final phases = path.phases;
  if (phases.isEmpty) {
    return [
      _RoadmapStage(
        index: 0,
        chipLabel: 'Toàn bộ lộ trình',
        title: 'Toàn bộ lộ trình',
        focus: '',
        entries: _orderedEntries(entries),
      ),
    ];
  }
  final buckets = List<List<_RoadmapEntry>>.generate(
    phases.length,
    (_) => <_RoadmapEntry>[],
  );
  for (final entry in entries) {
    final day = entry.day;
    var target = phases.length - 1;
    if (day != null) {
      final match = phases.indexWhere(
        (phase) => day >= phase.startDay && day <= phase.endDay,
      );
      target = match >= 0
          ? match
          : (day < phases.first.startDay ? 0 : phases.length - 1);
    }
    buckets[target].add(entry);
  }
  return [
    for (var i = 0; i < phases.length; i++)
      _RoadmapStage(
        index: i,
        chipLabel:
            'Chặng ${i + 1} · Ngày ${phases[i].startDay}–${phases[i].endDay}',
        title: phases[i].title,
        focus: phases[i].focus,
        entries: _orderedEntries(buckets[i]),
      ),
  ];
}

class _ActiveRoadmap extends ConsumerStatefulWidget {
  const _ActiveRoadmap({required this.path});

  final RecommendedLearningPath path;

  @override
  ConsumerState<_ActiveRoadmap> createState() => _ActiveRoadmapState();
}

class _ActiveRoadmapState extends ConsumerState<_ActiveRoadmap> {
  static const int _groupThreshold = 12;
  static const int _groupSize = 10;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _currentLessonKey = GlobalKey();
  int? _selectedStage;
  _LessonFilter _filter = _LessonFilter.all;
  bool _showJumpToCurrent = false;
  bool _noteExpanded = false;
  int _groupEpoch = 0;

  // Derived during build; read by the scroll listener.
  int? _currentStageIndex;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateJumpVisibility);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateJumpVisibility)
      ..dispose();
    super.dispose();
  }

  void _updateJumpVisibility() {
    if (!_scrollController.hasClients) return;
    var currentVisible = false;
    final lessonContext = _currentLessonKey.currentContext;
    final lessonBox = lessonContext?.findRenderObject() as RenderBox?;
    final scrollableBox = lessonContext == null
        ? null
        : Scrollable.maybeOf(lessonContext)?.context.findRenderObject()
              as RenderBox?;
    if (lessonBox != null &&
        lessonBox.attached &&
        scrollableBox != null &&
        scrollableBox.attached) {
      final top = lessonBox
          .localToGlobal(Offset.zero, ancestor: scrollableBox)
          .dy;
      currentVisible =
          top + lessonBox.size.height > 56 && top < scrollableBox.size.height;
    }
    final show =
        _currentStageIndex != null &&
        _scrollController.offset > 240 &&
        !currentVisible;
    if (show != _showJumpToCurrent) {
      setState(() => _showJumpToCurrent = show);
    }
  }

  void _jumpToCurrentLesson() {
    final stage = _currentStageIndex;
    if (stage == null) return;
    setState(() {
      _selectedStage = stage;
      if (_filter == _LessonFilter.done) _filter = _LessonFilter.all;
      _groupEpoch++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lessonContext = _currentLessonKey.currentContext;
      if (lessonContext == null || !mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          lessonContext,
          alignment: 0.35,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.path;
    final levelId = path.startingJlptLevelId;
    final levelsState = ref.watch(jlptCatalogControllerProvider);
    final levels = levelsState.asData?.value;
    final startingLevel = levels
        ?.where((level) => level.id == levelId)
        .firstOrNull;
    final targetLevel = levels
        ?.where((level) => level.id == path.targetJlptLevelId)
        .firstOrNull;
    final rangeResolved =
        startingLevel != null &&
        (path.targetJlptLevelId == null || targetLevel != null);
    final levelIds = rangeResolved
        ? [
            for (final level in levels!)
              if (level.sortOrder >= startingLevel.sortOrder &&
                  level.sortOrder <=
                      (targetLevel?.sortOrder ?? startingLevel.sortOrder))
                level.id,
          ]
        : [?levelId];
    final catalogStates = {
      for (final id in levelIds) id: ref.watch(lessonCatalogProvider(id)),
    };
    final progressById = {
      for (final entry in catalogStates.entries)
        if (entry.value.asData?.value case final snapshot?)
          if (snapshot.certificateLevelId == null ||
              snapshot.certificateLevelId == entry.key)
            for (final lesson in snapshot.lessons) lesson.lessonId: lesson,
    };
    final recommendations = path.orderedLessons;
    final allProgressKnown =
        rangeResolved &&
        catalogStates.values.every((state) => state.hasValue) &&
        recommendations.isNotEmpty &&
        recommendations.every(
          (lesson) => progressById.containsKey(lesson.lessonId),
        );
    final next = allProgressKnown
        ? recommendations
              .where(
                (lesson) => progressById[lesson.lessonId]!.isCompleted != true,
              )
              .firstOrNull
        : null;
    final isLoading =
        levelsState.isLoading ||
        catalogStates.values.any((state) => state.isLoading);
    final hasError =
        levelsState.hasError ||
        catalogStates.values.any((state) => state.hasError);

    final stages = allProgressKnown
        ? _buildStages(path, progressById)
        : const <_RoadmapStage>[];
    final currentStage = next == null
        ? -1
        : stages.indexWhere(
            (stage) => stage.entries.any(
              (entry) => entry.lesson.lessonId == next.lessonId,
            ),
          );
    _currentStageIndex = currentStage >= 0 ? currentStage : null;
    final defaultStage =
        _currentStageIndex ?? (stages.isEmpty ? 0 : stages.length - 1);
    final selectedStage = stages.isEmpty
        ? null
        : stages[(_selectedStage ?? defaultStage).clamp(0, stages.length - 1)];
    final nextEntry = next == null
        ? null
        : stages
              .expand((stage) => stage.entries)
              .where((entry) => entry.lesson.lessonId == next.lessonId)
              .firstOrNull;
    final completedCount = allProgressKnown
        ? recommendations
              .where((lesson) => progressById[lesson.lessonId]!.isCompleted)
              .length
        : 0;
    final note = StudentDisplayFormatters.sanitizeRoadmapNote(path.summary);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(activeLearningPathProvider);
            for (final id in levelIds) {
              ref.invalidate(lessonCatalogProvider(id));
            }
            await ref.read(activeLearningPathProvider.future);
          },
          child: CustomScrollView(
            key: const PageStorageKey('learning_personalized_roadmap'),
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  RikiMobileMetrics.screenGutter,
                  RikiMobileMetrics.screenGutter,
                  RikiMobileMetrics.screenGutter,
                  0,
                ),
                sliver: SliverList.list(
                  children: [
                    _JourneyCard(
                      completed: allProgressKnown ? completedCount : null,
                      total: recommendations.length,
                      note: note,
                      noteExpanded: _noteExpanded,
                      onToggleNote: () =>
                          setState(() => _noteExpanded = !_noteExpanded),
                    ),
                    const SizedBox(height: RikiMobileMetrics.cardGap),
                    if (next != null)
                      _NextLessonCard(
                        badge: nextEntry?.badge,
                        title:
                            nextEntry?.parsed.cleanTitle ??
                            StudentDisplayFormatters.parseCleanLessonTitle(
                              next.title,
                            ).cleanTitle,
                        onStart: () =>
                            context.push(AppRoutes.lesson(next.routeId)),
                      )
                    else if (allProgressKnown)
                      const _RoadmapCompletedCard(),
                    if (recommendations.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(18),
                          child: Text(
                            'Lộ trình hiện chưa có bài học được đề xuất.',
                          ),
                        ),
                      ),
                    if (isLoading)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: SakuraSectionLoading(
                          title: context.l10n.loadingOverlayListTitle,
                        ),
                      ),
                    if (hasError)
                      TextButton(
                        onPressed: () {
                          ref.invalidate(jlptCatalogControllerProvider);
                          for (final id in levelIds) {
                            ref.invalidate(lessonCatalogProvider(id));
                          }
                        },
                        child: const Text('Thử tải lại tiến độ bài học'),
                      ),
                  ],
                ),
              ),
              if (allProgressKnown && selectedStage != null) ...[
                if (stages.length > 1)
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StageTabsHeaderDelegate(
                      stages: stages,
                      selected: selectedStage.index,
                      onSelected: (index) => setState(() {
                        _selectedStage = index;
                        _groupEpoch++;
                      }),
                    ),
                  )
                else
                  const SliverToBoxAdapter(
                    child: SizedBox(height: RikiMobileMetrics.cardGap),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: RikiMobileMetrics.screenGutter,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _StageLessonsSection(
                      key: ValueKey<String>(
                        'roadmap_stage_${selectedStage.index}_${_filter.name}',
                      ),
                      stage: selectedStage,
                      hasPhases: path.phases.isNotEmpty,
                      filter: _filter,
                      expandSignal: _groupEpoch,
                      currentLessonId: next?.lessonId,
                      currentLessonKey: _currentLessonKey,
                      groupThreshold: _groupThreshold,
                      groupSize: _groupSize,
                      onFilterChanged: (filter) =>
                          setState(() => _filter = filter),
                      onOpenStage: path.phases.isEmpty
                          ? null
                          : () => context.push(
                              AppRoutes.learnPersonalizedPhase(
                                selectedStage.index,
                              ),
                            ),
                      onOpenLesson: (entry) => context.push(
                        AppRoutes.lesson(entry.lesson.routeId, from: 'ai'),
                      ),
                    ),
                  ),
                ),
              ] else if (!allProgressKnown && !isLoading)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: RikiMobileMetrics.screenGutter,
                  ),
                  sliver: SliverList.list(
                    children: [
                      const SizedBox(height: 14),
                      const Text(
                        'Bài học trong lộ trình',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tiến độ chưa được xác nhận cho toàn bộ bài học; danh sách dưới đây chỉ hiển thị đề xuất từ lộ trình.',
                      ),
                      for (final lesson in recommendations)
                        Card(
                          child: ListTile(
                            title: Text(
                              StudentDisplayFormatters.parseCleanLessonTitle(
                                lesson.title,
                              ).cleanTitle,
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push(
                              AppRoutes.lesson(lesson.routeId, from: 'ai'),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  RikiMobileMetrics.screenGutter,
                  RikiMobileMetrics.cardGap,
                  RikiMobileMetrics.screenGutter,
                  96,
                ),
                sliver: SliverToBoxAdapter(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        0,
                        RikiMobileMetrics.minTouchTarget,
                      ),
                    ),
                    onPressed: () =>
                        context.push('${AppRoutes.learnRoadmap}?mode=ai'),
                    child: const Text('Quản lý lộ trình'),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: RikiMobileMetrics.screenGutter,
          child: IgnorePointer(
            ignoring: !_showJumpToCurrent,
            child: AnimatedOpacity(
              opacity: _showJumpToCurrent ? 1 : 0,
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: Center(
                child: FilledButton.icon(
                  key: const ValueKey<String>('roadmap_jump_to_current'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(
                      0,
                      RikiMobileMetrics.minTouchTarget,
                    ),
                    shape: const StadiumBorder(),
                    elevation: 2,
                  ),
                  onPressed: _jumpToCurrentLesson,
                  icon: const Icon(Icons.my_location_rounded, size: 18),
                  label: const Text('Tới bài đang học'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({
    required this.completed,
    required this.total,
    required this.note,
    required this.noteExpanded,
    required this.onToggleNote,
  });

  final int? completed;
  final int total;
  final String? note;
  final bool noteExpanded;
  final VoidCallback onToggleNote;

  @override
  Widget build(BuildContext context) {
    final done = completed;
    final ratio = done == null || total == 0 ? null : done / total;
    final visibleNote = note;
    return RikiCard(
      key: const ValueKey<String>('roadmap_journey_card'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.tile),
                child: Image.asset(
                  'assets/images/learning/sakura_roadmap_hero.png',
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerLeft,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: AppSpacing.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hành trình của bạn',
                      style: AppTypography.sectionTitle.copyWith(
                        color: AppColors.learnerTextPrimary,
                      ),
                    ),
                    if (done != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Đã hoàn thành $done/$total bài học',
                        style: AppTypography.metadata.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: RikiProgressIndicator(
                              value: ratio,
                              minHeight: 6,
                              semanticsLabel: 'Tiến độ lộ trình',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${((ratio ?? 0) * 100).round()}%',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.brandStrong,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (visibleNote != null) ...[
            const SizedBox(height: AppSpacing.space3),
            Text(
              visibleNote,
              maxLines: noteExpanded ? null : 2,
              overflow: noteExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey<String>('roadmap_note_toggle'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, RikiMobileMetrics.minTouchTarget),
                  padding: EdgeInsets.zero,
                ),
                onPressed: onToggleNote,
                iconAlignment: IconAlignment.end,
                icon: Icon(
                  noteExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                ),
                label: Text(
                  noteExpanded ? 'Thu gọn nhận xét' : 'Xem nhận xét lộ trình',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextLessonCard extends StatelessWidget {
  const _NextLessonCard({
    required this.badge,
    required this.title,
    required this.onStart,
  });

  final String? badge;
  final String title;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      key: const ValueKey<String>('roadmap_next_lesson_card'),
      backgroundColor: AppColors.brandTint,
      borderColor: AppColors.brandBorder,
      padding: const EdgeInsets.all(AppSpacing.space4),
      onTap: onStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.play_circle_outline_rounded,
                size: 18,
                color: AppColors.brandPrimaryPressed,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  [
                    'Học tiếp',
                    if (badge != null) '• $badge',
                    '· ~15 phút',
                  ].join(' '),
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.brandStrong,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.cardTitle.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: const ValueKey('learning_continue_ai_lesson'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, RikiMobileMetrics.minTouchTarget),
              ),
              onPressed: onStart,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Học ngay'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadmapCompletedCard extends StatelessWidget {
  const _RoadmapCompletedCard();

  @override
  Widget build(BuildContext context) {
    return RikiCard(
      backgroundColor: AppColors.successBackground,
      borderColor: AppColors.successBorder,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: AppColors.success),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Text(
              'Bạn đã hoàn thành toàn bộ bài học trong lộ trình.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageTabsHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _StageTabsHeaderDelegate({
    required this.stages,
    required this.selected,
    required this.onSelected,
  });

  final List<_RoadmapStage> stages;
  final int selected;
  final ValueChanged<int> onSelected;

  static const double _extent = RikiMobileMetrics.minTouchTarget + 16;

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      key: const ValueKey<String>('roadmap_stage_tabs'),
      color: AppColors.learnerBackground,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: RikiFilterChipRow<int>(
        padding: const EdgeInsets.symmetric(
          horizontal: RikiMobileMetrics.screenGutter,
        ),
        items: [
          for (final stage in stages)
            RikiChipItem<int>(
              key: ValueKey<String>('roadmap_stage_tab_${stage.index}'),
              value: stage.index,
              label: stage.chipLabel,
            ),
        ],
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StageTabsHeaderDelegate oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.stages != stages;
}

class _StageLessonsSection extends StatelessWidget {
  const _StageLessonsSection({
    required this.stage,
    required this.hasPhases,
    required this.filter,
    required this.expandSignal,
    required this.currentLessonId,
    required this.currentLessonKey,
    required this.groupThreshold,
    required this.groupSize,
    required this.onFilterChanged,
    required this.onOpenLesson,
    this.onOpenStage,
    super.key,
  });

  final _RoadmapStage stage;
  final bool hasPhases;
  final _LessonFilter filter;
  final int expandSignal;
  final int? currentLessonId;
  final GlobalKey currentLessonKey;
  final int groupThreshold;
  final int groupSize;
  final ValueChanged<_LessonFilter> onFilterChanged;
  final ValueChanged<_RoadmapEntry> onOpenLesson;
  final VoidCallback? onOpenStage;

  @override
  Widget build(BuildContext context) {
    final total = stage.entries.length;
    final done = stage.completed;
    final visible = stage.entries
        .where(
          (entry) => switch (filter) {
            _LessonFilter.all => true,
            _LessonFilter.todo => !entry.isCompleted,
            _LessonFilter.done => entry.isCompleted,
          },
        )
        .toList(growable: false);

    final groups = <List<_RoadmapEntry>>[];
    if (visible.length > groupThreshold) {
      for (var i = 0; i < visible.length; i += groupSize) {
        groups.add(
          visible.sublist(i, (i + groupSize).clamp(0, visible.length)),
        );
      }
    }
    final currentGroup = groups.indexWhere(
      (group) => group.any((entry) => entry.lesson.lessonId == currentLessonId),
    );
    final firstOpenGroup = currentGroup >= 0
        ? currentGroup
        : groups.indexWhere(
            (group) => group.any((entry) => !entry.isCompleted),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasPhases)
          RikiCard(
            key: ValueKey<String>('home_personalized_phase_${stage.index}'),
            borderColor: AppColors.brandBorder,
            padding: const EdgeInsets.all(AppSpacing.space3),
            onTap: onOpenStage,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Chặng ${stage.index + 1}: ${stage.title}',
                        style: AppTypography.cardTitle,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
                if (stage.focus.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Mục tiêu: ${stage.focus.trim()}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RikiProgressIndicator(
                        value: total == 0 ? 0 : done / total,
                        minHeight: 6,
                        semanticsLabel: 'Tiến độ chặng',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$done/$total bài',
                      style: AppTypography.metadata.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.space2),
        RikiFilterChipRow<_LessonFilter>(
          padding: EdgeInsets.zero,
          items: const [
            RikiChipItem<_LessonFilter>(
              key: ValueKey<String>('roadmap_filter_all'),
              value: _LessonFilter.all,
              label: 'Tất cả',
            ),
            RikiChipItem<_LessonFilter>(
              key: ValueKey<String>('roadmap_filter_todo'),
              value: _LessonFilter.todo,
              label: 'Chưa học',
            ),
            RikiChipItem<_LessonFilter>(
              key: ValueKey<String>('roadmap_filter_done'),
              value: _LessonFilter.done,
              label: 'Đã xong',
            ),
          ],
          selected: filter,
          onSelected: onFilterChanged,
        ),
        const SizedBox(height: AppSpacing.space2),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
            child: Column(
              children: [
                Text(
                  filter == _LessonFilter.done
                      ? 'Chưa có bài nào hoàn thành trong chặng này.'
                      : 'Bạn đã học xong mọi bài trong chặng này.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                TextButton(
                  onPressed: () => onFilterChanged(_LessonFilter.all),
                  child: const Text('Xem tất cả bài'),
                ),
              ],
            ),
          )
        else if (groups.isEmpty)
          for (final entry in visible) _lessonRow(entry)
        else
          for (var g = 0; g < groups.length; g++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space2),
              child: RikiCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: 2,
                ),
                child: RikiDisclosure(
                  headerKey: ValueKey<String>(
                    'roadmap_group_${stage.index}_$g',
                  ),
                  expandSignal: g == firstOpenGroup ? expandSignal : 0,
                  initiallyExpanded:
                      g == firstOpenGroup &&
                      groups[g].any((entry) => !entry.isCompleted),
                  title: _formatLessonGroupTitle(groups[g], g, groupSize),
                  trailingLabel:
                      '${groups[g].where((entry) => entry.isCompleted).length}/${groups[g].length}',
                  leading: Icon(
                    groups[g].every((entry) => entry.isCompleted)
                        ? Icons.check_circle_rounded
                        : Icons.folder_open_rounded,
                    size: 20,
                    color: groups[g].every((entry) => entry.isCompleted)
                        ? AppColors.success
                        : AppColors.brandPrimary,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                    child: Column(
                      children: [
                        for (final entry in groups[g]) _lessonRow(entry),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }

  Widget _lessonRow(_RoadmapEntry entry) {
    final isCurrent = entry.lesson.lessonId == currentLessonId;
    return Padding(
      key: isCurrent ? currentLessonKey : null,
      padding: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: _RoadmapLessonRow(
        entry: entry,
        isCurrent: isCurrent,
        onTap: () => onOpenLesson(entry),
      ),
    );
  }
}

String _formatLessonGroupTitle(
  List<_RoadmapEntry> group,
  int groupIndex,
  int groupSize,
) {
  final startIdx = groupIndex * groupSize + 1;
  final endIdx = startIdx + group.length - 1;
  final itemRange = startIdx == endIdx ? 'Mục $startIdx' : 'Mục $startIdx–$endIdx';
  final firstDay = group.first.day;
  final lastDay = group.last.day;
  if (firstDay != null && lastDay != null) {
    return firstDay == lastDay
        ? '$itemRange · Ngày $firstDay'
        : '$itemRange · Ngày $firstDay–$lastDay';
  }
  final firstBadge = group.first.badge;
  final lastBadge = group.last.badge;
  if (firstBadge == lastBadge) {
    return '$itemRange · $firstBadge';
  }
  return '$itemRange ($firstBadge – $lastBadge)';
}

class _RoadmapLessonRow extends StatelessWidget {
  const _RoadmapLessonRow({
    required this.entry,
    required this.isCurrent,
    required this.onTap,
  });

  final _RoadmapEntry entry;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, String status) = entry.isCompleted
        ? (Icons.check_circle_rounded, AppColors.success, 'Đã xong')
        : isCurrent
        ? (Icons.play_circle_fill_rounded, AppColors.brandPrimary, 'Đang học')
        : entry.isStarted
        ? (Icons.timelapse_rounded, AppColors.brandPrimary, 'Đang học')
        : (
            Icons.radio_button_unchecked_rounded,
            AppColors.textDisabled,
            'Chưa học',
          );
    final level = entry.parsed.levelCode;
    return Semantics(
      label: '${entry.badge}, ${entry.parsed.cleanTitle}, $status',
      button: true,
      excludeSemantics: true,
      child: RikiCard(
        key: ValueKey<String>('standard_lesson_${entry.lesson.lessonId}'),
        backgroundColor: isCurrent ? AppColors.brandTint : AppColors.surface,
        borderColor: isCurrent
            ? AppColors.brandSelectedBorder
            : AppColors.border,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: 10,
        ),
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: AppSpacing.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level == null ? entry.badge : '${entry.badge} · $level',
                    style: AppTypography.metadata.copyWith(
                      color: isCurrent
                          ? AppColors.brandStrong
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.parsed.cleanTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            Text(
              '~15 phút',
              style: AppTypography.metadata.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
