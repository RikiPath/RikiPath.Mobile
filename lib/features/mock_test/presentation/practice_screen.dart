import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/core/widgets/sakura_scroll_scaffold.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/home/presentation/widgets/home_header.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/presentation/widgets/practice_hero_banner.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';

bool _hasPracticeApiClient(WidgetRef ref) {
  try {
    ref.read(apiClientProvider);
    return true;
  } catch (_) {
    return false;
  }
}

enum _PracticeTab { standard, ai }

/// The landing page is navigation only. Exams and writing keep their own
/// server-backed flows and do not load a fixture when this page opens.
class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({super.key});

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  _PracticeTab _tab = _PracticeTab.standard;
  final PageStorageBucket _pageStorageBucket = PageStorageBucket();

  @override
  Widget build(BuildContext context) {
    final dailyReviews = ref.watch(dailyReviewControllerProvider);
    final analyticsState = ref.watch(learnerAnalyticsControllerProvider);
    final notificationState = ref.watch(notificationControllerProvider);
    final access = _hasPracticeApiClient(ref)
        ? ref.watch(studyAccessProvider).whenOrNull(data: (value) => value)
        : null;
    final writingAccess = resolveFeatureAccess(
      access,
      'AI_WRITING',
      creditKey: 'writing',
    );
    final speakingAccess = resolveFeatureAccess(
      access,
      'AI_SPEAKING',
      creditKey: 'speaking',
    );
    final textScanAccess =
        (access != null &&
            access.features.any(
              (f) => f.code.trim().toUpperCase() == 'TEXT_SCAN',
            ))
        ? resolveFeatureAccess(access, 'TEXT_SCAN', creditKey: 'ocr')
        : writingAccess;
    String? aiBadgeStatus(ResolvedFeatureAccess resolved) {
      if (resolved.isUnknown) return null;
      if (resolved.isDisabled) return 'Tạm ngừng';
      if (!resolved.allowed) return 'Chưa có lượt AI';
      final cost = resolved.creditCost > 0 ? resolved.creditCost : 1;
      return '$cost lượt AI';
    }

    final writingLocked = !writingAccess.isUnknown && !writingAccess.allowed;
    final speakingLocked = !speakingAccess.isUnknown && !speakingAccess.allowed;
    const defaultNoAiCreditReason =
        'Bạn chưa có lượt AI nào. Mua gói lượt AI để sử dụng tính năng này.';
    final writingLockReason = writingAccess.isDisabled
        ? (writingAccess.lockReason ?? 'Tính năng đang tạm ngừng cung cấp.')
        : (writingAccess.lockReason ?? defaultNoAiCreditReason);
    final speakingLockReason = speakingAccess.isDisabled
        ? (speakingAccess.lockReason ?? 'Tính năng đang tạm ngừng cung cấp.')
        : (speakingAccess.lockReason ?? defaultNoAiCreditReason);

    final analytics = analyticsState.value;
    final liveStreak = analytics?.isAvailable(AnalyticsSection.streak) == true
        ? analytics?.streakDays
        : null;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isJa = Localizations.localeOf(context).languageCode == 'ja';

    return SakuraScrollScaffold(
      backgroundColor: AppColors.learnerBackground,
      appBarBuilder: (context, isScrolled) => HomeHeader(
        isScrolled: isScrolled,
        streakDays: liveStreak,
        isStreakLoading: analyticsState.isLoading,
        unreadNotificationCount: notificationState.value?.unreadCount,
        onNotificationsPressed: () => context.push(AppRoutes.notifications),
        onCalendarPressed: () => context.push(AppRoutes.calendar),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          key: const ValueKey<String>('practice_landing_view'),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: _PracticeTabSwitcher(
                selected: _tab,
                isJa: isJa,
                reduceMotion: reduceMotion,
                onSelect: (tab) => setState(() => _tab = tab),
              ),
            ),
            Expanded(
              child: PageStorage(
                bucket: _pageStorageBucket,
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: KeyedSubtree(
                    key: ValueKey<_PracticeTab>(_tab),
                    child: switch (_tab) {
                      _PracticeTab.standard => ListView(
                        key: const PageStorageKey<String>(
                          'practice_standard_tab_list',
                        ),
                        padding: const EdgeInsets.only(bottom: AppSpacing.space8),
                        children: [
                          const PracticeHeroBanner(
                            key: ValueKey<String>('practice_hero_banner'),
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space4,
                            ),
                            child: Column(
                              children: [
                                _PracticeEntryCard(
                                  key: const ValueKey<String>(
                                    'practice_mock_library_card',
                                  ),
                                  icon: Icons.assignment_outlined,
                                  icon3d: Sakura3DIconType.mockExam,
                                  title: context.l10n.mockLibraryTitle,
                                  description:
                                      context.l10n.mockLibraryDescription,
                                  tone: AppFeatureTones.practice,
                                  onPressed: () =>
                                      context.push(AppRoutes.mockTestLibrary),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                _PracticeEntryCard(
                                  key: const ValueKey<String>(
                                    'practice_sets_card',
                                  ),
                                  icon: Icons.quiz_outlined,
                                  icon3d: Sakura3DIconType.mockExam,
                                  title: context.l10n.practiceSetsTitle,
                                  description:
                                      'Luyện tập theo từng chuyên đề và kỹ năng JLPT.',
                                  tone: AppFeatureTones.practice,
                                  onPressed: () =>
                                      context.push(AppRoutes.practiceSets),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                _LiveDailyReviewCard(state: dailyReviews),
                                const SizedBox(height: AppSpacing.space3),
                                _PracticeEntryCard(
                                  key: const ValueKey<String>(
                                    'practice_writing_card',
                                  ),
                                  icon: Icons.draw_outlined,
                                  icon3d: Sakura3DIconType.brush,
                                  title: context.l10n.practiceWritingTitle,
                                  description:
                                      context.l10n.practiceWritingDescription,
                                  tone: AppFeatureTones.writing,
                                  onPressed: () =>
                                      context.push(AppRoutes.writingHiragana),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      _PracticeTab.ai => ListView(
                        key: const PageStorageKey<String>(
                          'practice_ai_tab_list',
                        ),
                        padding: const EdgeInsets.only(bottom: AppSpacing.space8),
                        children: [
                          const PracticeHeroBanner(
                            key: ValueKey<String>('practice_hero_banner'),
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space4,
                            ),
                            child: Column(
                              children: [
                                _AiPracticeSummaryBar(
                                  access: access,
                                  isJa: isJa,
                                  onManagePlan: () => context.push(
                                    AppRoutes.profileSubscriptions,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                _PracticeEntryCard(
                                  key: const ValueKey<String>(
                                    'practice_essay_writing_card',
                                  ),
                                  icon: Icons.edit_note_outlined,
                                  icon3d: Sakura3DIconType.essay,
                                  title: context.l10n.essayWritingTitle,
                                  description:
                                      context.l10n.essayWritingDescription,
                                  tone: AppFeatureTones.writing,
                                  status: aiBadgeStatus(writingAccess),
                                  locked: writingLocked,
                                  lockTooltip: writingLocked
                                      ? writingLockReason
                                      : null,
                                  onPressed: writingLocked
                                      ? () => showFeatureUnlockDialog(
                                          context: context,
                                          featureLabel:
                                              context.l10n.essayWritingTitle,
                                          isCreditLock:
                                              !writingAccess.isDisabled,
                                          isDisabled: writingAccess.isDisabled,
                                          disabledMessage:
                                              writingAccess.lockReason,
                                          featureIcon: Icons.edit_note_outlined,
                                          onBuyPlan: () => context.push(
                                            AppRoutes.profileSubscriptions,
                                          ),
                                        )
                                      : () => context.push(
                                          AppRoutes.essayWriting,
                                        ),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                _PracticeEntryCard(
                                  key: const ValueKey<String>(
                                    'practice_speech_card',
                                  ),
                                  icon: Icons.record_voice_over_outlined,
                                  icon3d: Sakura3DIconType.speech,
                                  title: context.l10n.practiceSpeechTitle,
                                  description:
                                      context.l10n.practiceSpeechDescription,
                                  tone: AppFeatureTones.speech,
                                  status: aiBadgeStatus(speakingAccess),
                                  locked: speakingLocked,
                                  lockTooltip: speakingLocked
                                      ? speakingLockReason
                                      : null,
                                  onPressed: speakingLocked
                                      ? () => showFeatureUnlockDialog(
                                          context: context,
                                          featureLabel:
                                              context.l10n.practiceSpeechTitle,
                                          isCreditLock:
                                              !speakingAccess.isDisabled,
                                          isDisabled: speakingAccess.isDisabled,
                                          disabledMessage:
                                              speakingAccess.lockReason,
                                          featureIcon:
                                              Icons.record_voice_over_outlined,
                                          onBuyPlan: () => context.push(
                                            AppRoutes.profileSubscriptions,
                                          ),
                                        )
                                      : () => context.push(
                                          AppRoutes.speechPractice,
                                        ),
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                _PracticeEntryCard(
                                  key: const ValueKey<String>(
                                    'practice_text_scan_card',
                                  ),
                                  icon: Icons.document_scanner_outlined,
                                  icon3d: Sakura3DIconType.ocr,
                                  title: context.l10n.practiceTextScanTitle,
                                  description:
                                      context.l10n.practiceTextScanDescription,
                                  tone: AppFeatureTones.textScan,
                                  status: textScanAccess.isDisabled ? 'Tạm ngừng' : 'Miễn phí',
                                  onPressed: () =>
                                      context.push(AppRoutes.textScan),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PracticeTabSwitcher extends StatelessWidget {
  const _PracticeTabSwitcher({
    required this.selected,
    required this.isJa,
    required this.reduceMotion,
    required this.onSelect,
  });

  final _PracticeTab selected;
  final bool isJa;
  final bool reduceMotion;
  final ValueChanged<_PracticeTab> onSelect;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(1.0);
      final height = textScale > 1.15
          ? (48.0 * textScale.clamp(1.0, 1.35)).clamp(48.0, 56.0)
          : 48.0;
      final motionDuration = reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 250);
      const motionCurve = Curves.easeInOutCubic;
      final halfWidth = constraints.maxWidth / 2;
      const indicatorPadding = 3.0;

      return Container(
        key: const ValueKey<String>('practice_section_tabs'),
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFF1EDEF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: motionDuration,
              curve: motionCurve,
              top: indicatorPadding,
              bottom: indicatorPadding,
              left: selected == _PracticeTab.standard
                  ? indicatorPadding
                  : halfWidth,
              width: halfWidth - indicatorPadding,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (final entry in [
                  (
                    const ValueKey<String>('practice_tab_standard'),
                    _PracticeTab.standard,
                    isJa ? '通常練習' : 'Luyện tập thường',
                    Icons.quiz_outlined,
                  ),
                  (
                    const ValueKey<String>('practice_tab_ai'),
                    _PracticeTab.ai,
                    isJa ? 'AI練習' : 'Luyện tập AI',
                    Icons.bolt_rounded,
                  ),
                ])
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: selected == entry.$2,
                      child: InkWell(
                        key: entry.$1,
                        onTap: () => onSelect(entry.$2),
                        borderRadius: BorderRadius.circular(12),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  TweenAnimationBuilder<Color?>(
                                    duration: motionDuration,
                                    curve: motionCurve,
                                    tween: ColorTween(
                                      end: selected == entry.$2
                                          ? AppColors.brandPrimary
                                          : AppColors.textSecondary,
                                    ),
                                    builder: (context, color, _) => Icon(
                                      entry.$4,
                                      size: 17,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  AnimatedDefaultTextStyle(
                                    duration: motionDuration,
                                    curve: motionCurve,
                                    style: TextStyle(
                                      color: selected == entry.$2
                                          ? AppColors.brandPrimary
                                          : AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      letterSpacing: -0.1,
                                    ),
                                    child: Text(entry.$3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _AiPracticeSummaryBar extends StatelessWidget {
  const _AiPracticeSummaryBar({
    required this.access,
    required this.isJa,
    required this.onManagePlan,
  });

  final StudyAccessStatus? access;
  final bool isJa;
  final VoidCallback onManagePlan;

  @override
  Widget build(BuildContext context) {
    final aiRemaining = access == null
        ? null
        : (access!.unifiedAiUsesRemaining > 0
              ? access!.unifiedAiUsesRemaining
              : (access!.aiGradingUsesRemaining +
                    access!.speakingUsesRemaining +
                    access!.writingUsesRemaining));
    final badgeText = access == null
        ? (isJa ? 'AIクレジット対象機能' : 'Sử dụng lượt AI theo gói học')
        : 'Lượt AI còn lại: $aiRemaining';

    return RikiCard(
      key: const ValueKey<String>('practice_ai_credits_banner'),
      backgroundColor: AppColors.cardWarmWhite,
      borderColor: AppColors.cardBorderMuted,
      boxShadow: AppShadows.sakuraSubtle,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space2,
      ),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.warningBackground,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.warningBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: 5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: AppColors.warningText,
                    ),
                    const SizedBox(width: AppSpacing.space1),
                    Flexible(
                      child: Text(
                        badgeText,
                        style: AppTypography.badgeText.copyWith(
                          color: AppColors.warningText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextButton(
              key: const ValueKey<String>('practice_ai_manage_plan_button'),
              onPressed: onManagePlan,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brandPrimary,
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space2,
                  vertical: 4,
                ),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                isJa ? 'プランを見る' : 'Xem gói & lượt',
                style: AppTypography.badgeText.copyWith(
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveDailyReviewCard extends StatelessWidget {
  const _LiveDailyReviewCard({required this.state});

  final AsyncValue<DailyReviewState> state;

  @override
  Widget build(BuildContext context) {
    final value = state.value;
    final description = state.isLoading
        ? context.l10n.reviewLoadingTitle
        : state.hasError
        ? context.l10n.reviewLoadFailed
        : value!.isComplete
        ? context.l10n.reviewCompleteCount(value.reviewedCount)
        : context.l10n.reviewDueCount(value.cards.length - value.currentIndex);
    final status = value == null
        ? (state.isLoading ? context.l10n.loading : context.l10n.retry)
        : context.l10n.reviewProgress(
            value.currentIndex.clamp(0, value.cards.length),
            value.cards.length,
          );

    return _PracticeEntryCard(
      key: const ValueKey<String>('practice_daily_review_card'),
      icon: Icons.style_outlined,
      icon3d: Sakura3DIconType.srs,
      title: context.l10n.dailyReviewTitle,
      description: description,
      tone: AppFeatureTones.review,
      status: status,
      onPressed: () => context.push(AppRoutes.dailyReview),
    );
  }
}

class _PracticeEntryCard extends StatelessWidget {
  const _PracticeEntryCard({
    required this.icon,
    required this.icon3d,
    required this.title,
    required this.description,
    required this.tone,
    required this.onPressed,
    this.status,
    this.locked = false,
    this.lockTooltip,
    super.key,
  });

  final IconData icon;
  final Sakura3DIconType icon3d;
  final String title;
  final String description;
  final RikiFeatureTone tone;
  final String? status;
  final bool locked;
  final String? lockTooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final stackStatus = MediaQuery.textScalerOf(context).scale(1) >= 1.8;
    final statusLabel = status;
    final card = RikiCard(
      onTap: onPressed,
      backgroundColor: locked
          ? AppColors.cardWarmWhite.withValues(alpha: 0.72)
          : AppColors.cardWarmWhite,
      borderColor: AppColors.cardBorderMuted,
      boxShadow: AppShadows.sakuraSubtle,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space3,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Opacity(
            opacity: locked ? 0.55 : 1,
            child: RikiFeatureIcon(icon: icon, icon3d: icon3d, tone: tone),
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle.copyWith(
                          color: locked ? AppColors.textSecondary : null,
                        ),
                      ),
                    ),
                    if (!stackStatus && statusLabel != null) ...[
                      const SizedBox(width: AppSpacing.space2),
                      RikiStatusPill(label: statusLabel, tone: tone),
                    ],
                  ],
                ),
                if (stackStatus && statusLabel != null) ...[
                  const SizedBox(height: AppSpacing.space1),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: RikiStatusPill(label: statusLabel, tone: tone),
                  ),
                ],
                const SizedBox(height: AppSpacing.space1),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.learnerTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          Icon(
            locked ? Icons.lock_outline_rounded : Icons.chevron_right,
            size: locked ? 18 : 24,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
    if (locked && lockTooltip != null) {
      return RikiArrowTooltip(message: lockTooltip!, child: card);
    }
    return card;
  }
}
