import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rikipath_mobile/core/network/media_url_resolver.dart';
import 'package:rikipath_mobile/core/widgets/riki_audio_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/practice/application/srs_v2_controller.dart';
import 'package:rikipath_mobile/features/practice/domain/review_quality.dart';
import 'package:rikipath_mobile/features/practice/domain/srs_v2.dart';

class SrsV2WorkspaceView extends ConsumerStatefulWidget {
  const SrsV2WorkspaceView({super.key});

  @override
  ConsumerState<SrsV2WorkspaceView> createState() => _SrsV2WorkspaceViewState();
}

class _SrsV2WorkspaceViewState extends ConsumerState<SrsV2WorkspaceView> {
  final TextEditingController _typingController = TextEditingController();

  @override
  void dispose() {
    _typingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(srsV2ControllerProvider);
    final controller = ref.read(srsV2ControllerProvider.notifier);

    return asyncState.when(
      loading: () =>
          RikiFullScreenLoader(title: context.l10n.reviewLoadingTitle),
      error: (_, _) => RikiErrorState(
        title: context.l10n.reviewLoadFailed,
        message: context.l10n.checkConnectionRetry,
        actionLabel: context.l10n.retry,
        onAction: controller.refresh,
      ),
      data: (state) {
        return Column(
          children: [
            if (state.isBusy)
              RikiProgressIndicator(
                key: const ValueKey<String>('srs_v2_busy_indicator'),
                semanticsLabel: context.l10n.processingSemantics,
              ),
            _SrsV2TabRow(
              selected: state.activeTab,
              dueCount: state.summary.dueTodayCount,
              cardCount: state.cardsPage.totalCount,
              onSelect: controller.selectTab,
              onOpenPreferences: () =>
                  _openPreferencesSheet(context, state.preferences, controller),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                  vertical: AppSpacing.space1,
                ),
                child: RikiErrorBanner(message: state.error!),
              ),
            Expanded(
              child: switch (state.activeTab) {
                SrsV2WorkspaceTab.overview => _OverviewTab(
                  state: state,
                  onSelectMode: controller.selectStudyMode,
                  onSelectKind: controller.selectSessionKind,
                  onStart: () => controller.startOrResumeSession(),
                ),
                SrsV2WorkspaceTab.study => _StudyTab(
                  state: state,
                  typingController: _typingController,
                  onReveal: controller.revealCurrentAnswer,
                  onSubmit: (quality, answer) async {
                    await controller.submitCardAnswer(
                      quality: quality,
                      userAnswer: answer,
                    );
                    _typingController.clear();
                  },
                  onFinish: controller.finishCurrentSession,
                  onStartScheduled: () => controller.startOrResumeSession(
                    kindOverride: SrsSessionKind.scheduled,
                  ),
                ),
                SrsV2WorkspaceTab.cards => _SrsCardsSection(
                  state: state,
                  controller: controller,
                  onCreateCustomCard: () =>
                      _openCreateCardSheet(context, controller),
                  onToggleSuspend: controller.toggleCardSuspended,
                  onDelete: (card) => controller.deleteCard(card.reviewCardId),
                  onEnrollTemplate: controller.enrollTemplate,
                ),
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _openPreferencesSheet(
    BuildContext context,
    SrsUserPreferences current,
    SrsV2Controller controller,
  ) async {
    var draft = current;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            AppSpacing.space6,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Cấu hình ôn tập SRS',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.space3),
                Text(
                  'Thẻ mới mỗi ngày: ${draft.dailyNewLimit}',
                  style: AppTypography.bodySmall,
                ),
                Slider(
                  value: draft.dailyNewLimit.toDouble().clamp(0, 100),
                  min: 0,
                  max: 100,
                  divisions: 20,
                  onChanged: (v) => setModalState(
                    () => draft = draft.copyWith(dailyNewLimit: v.round()),
                  ),
                ),
                Text(
                  'Mục tiêu ôn mỗi ngày: ${draft.dailyReviewLimit}',
                  style: AppTypography.bodySmall,
                ),
                Slider(
                  value: draft.dailyReviewLimit.toDouble().clamp(5, 300),
                  min: 5,
                  max: 300,
                  divisions: 59,
                  onChanged: (v) => setModalState(
                    () => draft = draft.copyWith(dailyReviewLimit: v.round()),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: draft.showFuriganaHint,
                  onChanged: (v) => setModalState(
                    () => draft = draft.copyWith(showFuriganaHint: v),
                  ),
                  title: const Text('Hiện gợi ý Furigana'),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: draft.dailyReminderEnabled,
                  onChanged: (v) => setModalState(
                    () => draft = draft.copyWith(dailyReminderEnabled: v),
                  ),
                  title: Text(
                    'Nhắc học hằng ngày (${draft.reminderHour.toString().padLeft(2, '0')}:${draft.reminderMinute.toString().padLeft(2, '0')})',
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                RikiPrimaryButton(
                  key: const ValueKey<String>('srs_v2_prefs_save_button'),
                  label: context.l10n.saveChanges,
                  onPressed: () => Navigator.of(sheetCtx).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (confirmed == true) {
      await controller.savePreferences(draft);
    }
  }

  Future<void> _openCreateCardSheet(
    BuildContext context,
    SrsV2Controller controller,
  ) async {
    final front = TextEditingController();
    final reading = TextEditingController();
    final back = TextEditingController();
    final note = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          MediaQuery.of(sheetCtx).viewInsets.bottom + AppSpacing.space4,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Tạo thẻ SRS mới', style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.space3),
              TextField(
                key: const ValueKey<String>('srs_v2_custom_front'),
                controller: front,
                decoration: InputDecoration(
                  labelText: context.l10n.japaneseWordRequiredLabel,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              TextField(
                controller: reading,
                decoration: InputDecoration(labelText: context.l10n.reading),
              ),
              const SizedBox(height: AppSpacing.space2),
              TextField(
                key: const ValueKey<String>('srs_v2_custom_back'),
                controller: back,
                decoration: InputDecoration(labelText: context.l10n.meaning),
              ),
              const SizedBox(height: AppSpacing.space2),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Ghi chú cá nhân'),
              ),
              const SizedBox(height: AppSpacing.space4),
              RikiPrimaryButton(
                key: const ValueKey<String>('srs_v2_custom_save_btn'),
                label: context.l10n.srsAddToReview,
                onPressed: () => Navigator.of(sheetCtx).pop(true),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true &&
        front.text.trim().isNotEmpty &&
        back.text.trim().isNotEmpty) {
      await controller.createCustomCard(
        frontText: front.text,
        backText: back.text,
        reading: reading.text,
        personalNote: note.text,
      );
    }
    front.dispose();
    reading.dispose();
    back.dispose();
    note.dispose();
  }
}

class _SrsV2TabRow extends StatelessWidget {
  const _SrsV2TabRow({
    required this.selected,
    required this.dueCount,
    required this.cardCount,
    required this.onSelect,
    required this.onOpenPreferences,
  });

  final SrsV2WorkspaceTab selected;
  final int dueCount;
  final int cardCount;
  final ValueChanged<SrsV2WorkspaceTab> onSelect;
  final VoidCallback onOpenPreferences;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space1,
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const ValueKey<String>('srs_v2_tab_overview'),
                    selected: selected == SrsV2WorkspaceTab.overview,
                    label: Text(context.l10n.srsV2OverviewTab),
                    onSelected: (_) => onSelect(SrsV2WorkspaceTab.overview),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  ChoiceChip(
                    key: const ValueKey<String>('srs_v2_tab_study'),
                    selected: selected == SrsV2WorkspaceTab.study,
                    label: Text(
                      dueCount > 0
                          ? '${context.l10n.srsV2StudyTab} ($dueCount)'
                          : context.l10n.srsV2StudyTab,
                    ),
                    onSelected: (_) => onSelect(SrsV2WorkspaceTab.study),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  ChoiceChip(
                    key: const ValueKey<String>('srs_v2_tab_cards'),
                    selected: selected == SrsV2WorkspaceTab.cards,
                    label: Text(
                      cardCount > 0
                          ? '${context.l10n.srsV2CardsTab} ($cardCount)'
                          : context.l10n.srsV2CardsTab,
                    ),
                    onSelected: (_) => onSelect(SrsV2WorkspaceTab.cards),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            key: const ValueKey<String>('srs_v2_preferences_button'),
            tooltip: 'Cài đặt SRS',
            onPressed: onOpenPreferences,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab({
    required this.state,
    required this.onSelectMode,
    required this.onSelectKind,
    required this.onStart,
  });

  final SrsV2WorkspaceState state;
  final ValueChanged<SrsStudyMode> onSelectMode;
  final ValueChanged<SrsSessionKind> onSelectKind;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = state.summary;
    return RefreshIndicator(
      onRefresh: () => ref.read(srsV2ControllerProvider.notifier).refresh(),
      child: ListView(
        key: const ValueKey<String>('srs_v2_overview_tab'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          AppSpacing.space8,
        ),
      children: [
        RikiCard(
          borderColor: AppColors.brandBorder,
          backgroundColor: AppColors.cardWarmWhite,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${s.dueTodayCount} thẻ đến hạn hôm nay',
                          style: AppTypography.sectionTitle.copyWith(
                            color: AppColors.brandStrong,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Đã ôn ${s.reviewedTodayCount} • Độ chính xác ${s.todayAccuracyPercent.round()}% • Chuỗi ${s.currentStreakDays} ngày',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  RikiStatusBadge(
                    label: '${s.masteredCount} thành thạo',
                    tone: RikiStatusTone.success,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  RikiStatusBadge(
                    label: 'Mới: ${s.newCount}',
                    tone: RikiStatusTone.info,
                  ),
                  RikiStatusBadge(
                    label: 'Đang học: ${s.learningCount}',
                    tone: RikiStatusTone.warning,
                  ),
                  RikiStatusBadge(
                    label: 'Ôn lại: ${s.relearningCount}',
                    tone: RikiStatusTone.orange,
                  ),
                  RikiStatusBadge(
                    label: 'Tổng thẻ: ${s.activeCards}',
                    tone: RikiStatusTone.neutral,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        RikiCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Chế độ ôn tập', style: AppTypography.cardTitle),
              const SizedBox(height: AppSpacing.space2),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  for (final m in SrsStudyMode.values)
                    ChoiceChip(
                      key: ValueKey<String>('srs_v2_mode_${m.apiValue}'),
                      selected: state.selectedMode == m,
                      label: Text(_modeLabel(context, m)),
                      onSelected: (_) => onSelectMode(m),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              SegmentedButton<SrsSessionKind>(
                segments: const [
                  ButtonSegment(
                    value: SrsSessionKind.scheduled,
                    label: Text('Theo lịch'),
                    icon: Icon(Icons.schedule_outlined),
                  ),
                  ButtonSegment(
                    value: SrsSessionKind.practice,
                    label: Text('Luyện thêm'),
                    icon: Icon(Icons.fitness_center_outlined),
                  ),
                ],
                selected: {state.sessionKind},
                onSelectionChanged: (set) => onSelectKind(set.first),
              ),
              const SizedBox(height: AppSpacing.space4),
              RikiPrimaryButton(
                key: const ValueKey<String>('srs_v2_start_session_button'),
                label: state.activeSession != null && state.activeQueue.isNotEmpty
                    ? 'Tiếp tục phiên (${state.activeQueue.length} thẻ)'
                    : 'Bắt đầu phiên ôn tập',
                leadingIcon: Icons.play_arrow_rounded,
                onPressed: state.isBusy ? null : onStart,
              ),
            ],
          ),
        ),
        if (s.forecastNext7Days.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          RikiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Dự báo 7 ngày tới', style: AppTypography.cardTitle),
                const SizedBox(height: AppSpacing.space2),
                for (final day in s.forecastNext7Days)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(
                            day.label.isNotEmpty ? day.label : day.date,
                            style: AppTypography.bodySmall,
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (day.dueCount / 50).clamp(0.0, 1.0),
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            backgroundColor: AppColors.brandTint,
                            color: AppColors.brandPrimary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Text(
                          '${day.dueCount}',
                          style: AppTypography.badgeText,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
      ),
    );
  }
}

class _StudyTab extends ConsumerWidget {
  const _StudyTab({
    required this.state,
    required this.typingController,
    required this.onReveal,
    required this.onSubmit,
    required this.onFinish,
    required this.onStartScheduled,
  });

  final SrsV2WorkspaceState state;
  final TextEditingController typingController;
  final VoidCallback onReveal;
  final Future<void> Function(int quality, String? userAnswer) onSubmit;
  final VoidCallback onFinish;
  final VoidCallback onStartScheduled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiBaseUrl = ref.watch(mediaBaseUrlProvider);
    final session = state.activeSession;
    if (session == null || state.activeQueue.isEmpty) {
      return Center(
        key: const ValueKey<String>('srs_v2_study_empty'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space6),
          child: RikiEmptyState(
            icon: Icons.style_outlined,
            title: context.l10n.srsV2StudyTab,
            message: 'Chưa có phiên ôn tập nào đang mở.',
            actionLabel: 'Bắt đầu ngay',
            onAction: onStartScheduled,
          ),
        ),
      );
    }

    if (state.isSessionFinished) {
      return Center(
        key: const ValueKey<String>('srs_v2_session_done'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space6),
          child: RikiCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.celebration_rounded,
                  size: 48,
                  color: AppColors.success,
                ),
                const SizedBox(height: AppSpacing.space3),
                Text(
                  context.l10n.reviewCompleteTitle,
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.space4),
                RikiPrimaryButton(
                  key: const ValueKey<String>('srs_v2_finish_session_button'),
                  label: 'Hoàn tất phiên học',
                  onPressed: state.isBusy ? null : onFinish,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = state.currentCard!;
    final mode = card.assignedStudyMode;
    return ListView(
      key: const ValueKey<String>('srs_v2_active_study_card'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.reviewProgress(
                  state.currentIndex + 1,
                  state.activeQueue.length,
                ),
                style: AppTypography.cardTitle,
              ),
            ),
            RikiStatusBadge(
              label: _modeLabel(context, mode),
              tone: RikiStatusTone.brand,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        RikiProgressIndicator(
          value: (state.currentIndex + 1) / state.activeQueue.length,
          minHeight: 8,
          backgroundColor: AppColors.brandTint,
          semanticsLabel: context.l10n.reviewProgress(
            state.currentIndex + 1,
            state.activeQueue.length,
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        RikiCard(
          padding: const EdgeInsets.all(AppSpacing.space5),
          child: Column(
            children: [
              Text(
                _cardTypeLabel(card.cardType),
                style: AppTypography.badgeText,
              ),
              if (card.audioUrl != null && card.audioUrl!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                RikiNetworkAudioPlayer(
                  key: ValueKey<String>('srs_v2_audio_${card.reviewCardId}'),
                  audioUrl: card.audioUrl!,
                  title: 'Nghe phát âm',
                  apiBaseUrl: apiBaseUrl,
                ),
              ],
              const SizedBox(height: AppSpacing.space3),
              Text(
                card.term,
                textAlign: TextAlign.center,
                style: AppTypography.heroTitle.copyWith(
                  color: AppColors.learnerTextPrimary,
                ),
              ),
              if (state.isAnswerRevealed) ...[
                const SizedBox(height: AppSpacing.space3),
                if (card.reading != null)
                  Text(card.reading!, style: AppTypography.cardTitle),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  card.meaning,
                  style: AppTypography.sectionTitle.copyWith(
                    color: AppColors.success,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (card.exampleSentence != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    card.exampleSentence!,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall,
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        if (mode == SrsStudyMode.mcq && card.mcqOptions.isNotEmpty) ...[
          for (final opt in card.mcqOptions) ...[
            OutlinedButton(
              key: ValueKey<String>('srs_v2_mcq_${opt.optionKey}'),
              onPressed: state.isBusy
                  ? null
                  : () => unawaited(onSubmit(4, opt.text)),
              child: Text(opt.text),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
        ] else if (mode == SrsStudyMode.typing && !state.isAnswerRevealed) ...[
          TextField(
            key: const ValueKey<String>('srs_v2_typing_input'),
            controller: typingController,
            decoration: const InputDecoration(
              labelText: 'Gõ cách đọc hoặc nghĩa tiếng Việt',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          RikiPrimaryButton(
            key: const ValueKey<String>('srs_v2_typing_submit_btn'),
            label: 'Kiểm tra đáp án',
            onPressed: state.isBusy
                ? null
                : () => unawaited(onSubmit(4, typingController.text)),
          ),
        ] else if (!state.isAnswerRevealed) ...[
          RikiPrimaryButton(
            key: const ValueKey<String>('srs_v2_flip_reveal_btn'),
            label: context.l10n.revealAnswer,
            onPressed: onReveal,
          ),
        ] else ...[
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              for (final rating in ReviewRating.values)
                OutlinedButton(
                  key: ValueKey<String>('srs_v2_rate_${rating.name}'),
                  onPressed: state.isBusy
                      ? null
                      : () => unawaited(onSubmit(rating.quality, null)),
                  child: Text(
                    _ratingWithPreview(
                      context,
                      rating,
                      card.intervalPreviews,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SrsCardsSection extends StatefulWidget {
  const _SrsCardsSection({
    required this.state,
    required this.controller,
    required this.onCreateCustomCard,
    required this.onToggleSuspend,
    required this.onDelete,
    required this.onEnrollTemplate,
  });

  final SrsV2WorkspaceState state;
  final SrsV2Controller controller;
  final VoidCallback onCreateCustomCard;
  final Future<void> Function(SrsCardItem item) onToggleSuspend;
  final Future<void> Function(SrsCardItem item) onDelete;
  final Future<void> Function(SrsTemplateItem template) onEnrollTemplate;

  @override
  State<_SrsCardsSection> createState() => _SrsCardsSectionState();
}

class _SrsCardsSectionState extends State<_SrsCardsSection> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cardsPage = widget.state.cardsPage;
    final hasMore = cardsPage.items.length < cardsPage.totalCount;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            AppSpacing.space1,
          ),
          child: TextField(
            key: const ValueKey<String>('srs_v2_cards_search_input'),
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm từ vựng, Hán tự hoặc nghĩa...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _searchController.text.trim().isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        unawaited(widget.controller.searchCards(''));
                      },
                    )
                  : null,
            ),
            onSubmitted: (value) =>
                unawaited(widget.controller.searchCards(value)),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.controller.refresh,
            child: _CardsTab(
              state: widget.state,
              onCreateCustomCard: widget.onCreateCustomCard,
              onToggleSuspend: widget.onToggleSuspend,
              onDelete: widget.onDelete,
              onEnrollTemplate: widget.onEnrollTemplate,
            ),
          ),
        ),
        if (hasMore)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space1,
                AppSpacing.space4,
                AppSpacing.space2,
              ),
              child: RikiSecondaryButton(
                key: const ValueKey<String>('srs_v2_cards_load_more'),
                label:
                    'Tải thêm thẻ (${cardsPage.items.length}/${cardsPage.totalCount})',
                onPressed: widget.state.isBusy
                    ? null
                    : () => unawaited(widget.controller.loadMoreCards()),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardsTab extends StatelessWidget {
  const _CardsTab({
    required this.state,
    required this.onCreateCustomCard,
    required this.onToggleSuspend,
    required this.onDelete,
    required this.onEnrollTemplate,
  });

  final SrsV2WorkspaceState state;
  final VoidCallback onCreateCustomCard;
  final Future<void> Function(SrsCardItem item) onToggleSuspend;
  final Future<void> Function(SrsCardItem item) onDelete;
  final Future<void> Function(SrsTemplateItem template) onEnrollTemplate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey<String>('srs_v2_cards_tab'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space8,
      ),
      children: [
        RikiPrimaryButton(
          key: const ValueKey<String>('srs_v2_create_card_btn'),
          label: 'Tạo thẻ SRS mới',
          leadingIcon: Icons.add,
          onPressed: onCreateCustomCard,
        ),
        const SizedBox(height: AppSpacing.space3),
        for (final item in state.cardsPage.items) ...[
          RikiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.term, style: AppTypography.cardTitle),
                    ),
                    RikiStatusBadge(
                      label: item.isSuspended
                          ? 'Tạm dừng'
                          : _learningStateLabel(item.learningState),
                      tone: item.isSuspended
                          ? RikiStatusTone.warning
                          : RikiStatusTone.brand,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(item.meaning, style: AppTypography.body),
                const SizedBox(height: AppSpacing.space2),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => unawaited(onToggleSuspend(item)),
                      icon: Icon(
                        item.isSuspended
                            ? Icons.play_arrow_outlined
                            : Icons.pause_outlined,
                        size: 18,
                      ),
                      label: Text(item.isSuspended ? 'Mở lại' : 'Tạm dừng'),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    TextButton.icon(
                      onPressed: () => unawaited(onDelete(item)),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: AppColors.error,
                      ),
                      label: Text(
                        context.l10n.delete,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
        if (state.templates.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          const Text('Bộ thẻ mẫu đề xuất', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.space2),
          for (final tpl in state.templates) ...[
            RikiCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tpl.frontText, style: AppTypography.cardTitle),
                        Text(
                          tpl.meaning ?? tpl.backText,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (tpl.alreadyEnrolled ||
                      tpl.existingReviewCardId != null ||
                      state.cardsPage.items.any(
                        (c) =>
                            c.term.trim().toLowerCase() ==
                            tpl.frontText.trim().toLowerCase(),
                      ))
                    const RikiStatusBadge(
                      label: 'Đã thêm',
                      tone: RikiStatusTone.success,
                    )
                  else
                    OutlinedButton(
                      onPressed: state.isBusy
                          ? null
                          : () => unawaited(onEnrollTemplate(tpl)),
                      child: Text(context.l10n.srsAddToReview),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
        ],
      ],
    );
  }
}

String _cardTypeLabel(String raw) => switch (raw.trim().toLowerCase()) {
  'vocabulary' || 'vocab' => 'Từ vựng',
  'kanji' => 'Hán tự',
  'grammar' => 'Ngữ pháp',
  'custom' => 'Thẻ cá nhân',
  _ => raw,
};

String _learningStateLabel(String raw) => switch (raw.trim().toLowerCase()) {
  'new' => 'Mới',
  'learning' => 'Đang học',
  'relearning' => 'Ôn lại',
  'review' => 'Đang ôn',
  'mastered' => 'Thành thạo',
  _ => raw,
};

String _modeLabel(BuildContext context, SrsStudyMode mode) => switch (mode) {
  SrsStudyMode.flip => context.l10n.srsV2ModeFlip,
  SrsStudyMode.typing => context.l10n.srsV2ModeTyping,
  SrsStudyMode.mcq => context.l10n.srsV2ModeMcq,
  SrsStudyMode.mixed => context.l10n.srsV2ModeMixed,
};

String _ratingWithPreview(
  BuildContext context,
  ReviewRating rating,
  SrsIntervalPreview? preview,
) {
  final base = switch (rating) {
    ReviewRating.again => context.l10n.reviewAgain,
    ReviewRating.hard => context.l10n.reviewHard,
    ReviewRating.good => context.l10n.reviewGood,
    ReviewRating.easy => context.l10n.reviewEasy,
  };
  if (preview == null) return base;
  final suffix = switch (rating) {
    ReviewRating.again => preview.againLabel,
    ReviewRating.hard => preview.hardLabel,
    ReviewRating.good => preview.goodLabel,
    ReviewRating.easy => preview.easyLabel,
  };
  return '$base ($suffix)';
}
