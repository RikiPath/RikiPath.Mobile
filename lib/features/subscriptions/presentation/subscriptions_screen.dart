import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/safe_external_http_uri.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/utils/student_display_formatters.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/home_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/data/pending_payment_store.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:url_launcher/url_launcher.dart';

final NumberFormat _vndFmt = NumberFormat('#,###', 'vi_VN');
final DateFormat _subDateFmt = DateFormat('dd/MM/yyyy');

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({
    this.initialPurchaseId,
    this.initialResult,
    super.key,
  });

  final int? initialPurchaseId;
  final String? initialResult;

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen>
    with WidgetsBindingObserver {
  static const List<int> _backoffSeconds = <int>[2, 3, 5, 8, 13];
  static const int _maxPendingPolls = 24;

  SubscriptionCheckoutResult? _pendingCheckout;
  String? _pendingStatus;
  Timer? _pollTimer;
  int _pollCount = 0;
  int? _purchasingPlanId;
  bool _checkingStatus = false;

  List<PurchasedSubscriptionRecord> _historyItems =
      const <PurchasedSubscriptionRecord>[];
  List<String> _historyCategories = const <String>[];
  int _historyPage = 1;
  int _historyTotal = 0;
  bool _historyHasMore = false;
  bool _historyLoading = false;
  bool _historyLoadedOnce = false;
  String? _historyError;
  String? _selectedStatus;
  String? _selectedCategory;
  _PackagesTab _mobileTab = _PackagesTab.current;

  /// Báo cho sheet lịch sử (route riêng) dựng lại khi trạng thái đổi.
  final ValueNotifier<int> _historyTick = ValueNotifier<int>(0);

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _historyTick.value++;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_loadHistory(reset: true));
        unawaited(_restorePendingPayment());
      }
    });
  }

  Future<void> _restorePendingPayment() async {
    final userId = ref.read(authenticatedUserIdProvider);
    final persisted = await PendingPaymentStore.load(userId);
    final purchaseId = widget.initialPurchaseId ?? persisted?.purchaseId;
    if (purchaseId == null || purchaseId <= 0 || !mounted) return;
    setState(() {
      _pendingCheckout = SubscriptionCheckoutResult(
        purchaseId: purchaseId,
        checkoutUrl: persisted?.checkoutUrl ?? '',
        expiresAt: persisted?.expiresAt,
      );
      _pendingStatus = 'Pending';
    });
    _pollCount = 0;
    _scheduleNextPoll(purchaseId);
    unawaited(_checkStatus(purchaseId, silent: widget.initialResult == null));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final pending = _pendingCheckout;
    if (pending == null || _pendingStatus != 'Pending') return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }
    if (state == AppLifecycleState.resumed) {
      _scheduleNextPoll(pending.purchaseId);
      unawaited(_checkStatus(pending.purchaseId, silent: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _historyTick.dispose();
    super.dispose();
  }

  Future<void> _openCheckoutUrl(String url) async {
    final uri = parseSafeExternalHttpUri(url);
    final toasts = ref.read(rikiToastServiceProvider.notifier);
    if (uri == null) {
      toasts.error(title: 'Liên kết thanh toán không hợp lệ');
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      toasts.info(
        title: 'Không mở được trình duyệt',
        description: 'Đã sao chép liên kết thanh toán vào bộ nhớ tạm.',
      );
    }
  }

  Future<void> _confirmAndStartPurchase(SubscriptionPlanOffer plan) async {
    if (_purchasingPlanId != null) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            AppSpacing.space5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RikiStatusBadge(
                label: plan.kindLabel,
                tone: RikiStatusTone.brand,
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(plan.name, style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.space1),
              Text(
                'Thanh toán: ${_vndFmt.format(plan.price)}đ'
                '${plan.durationDays > 0 ? ' · ${plan.durationDays} ngày' : ''}'
                '${plan.aiUses > 0 ? ' · ${plan.aiUses} lượt luyện tập' : ''}',
                style: AppTypography.cardTitle.copyWith(
                  color: AppColors.brandPrimary,
                ),
              ),
              if (plan.description != null && plan.description!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                Text(plan.description!, style: AppTypography.bodySmall),
              ],
              if (plan.features.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space2),
                for (final benefit in plan.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(benefit, style: AppTypography.bodySmall),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: AppSpacing.space4),
              RikiPrimaryButton(
                key: ValueKey<String>('confirm_purchase_btn_${plan.id}'),
                label: 'Xác nhận thanh toán',
                onPressed: () => Navigator.of(sheetCtx).pop(true),
              ),
              const SizedBox(height: AppSpacing.space2),
              TextButton(
                onPressed: () => Navigator.of(sheetCtx).pop(false),
                child: const Text('Để sau'),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && mounted) {
      await _startPurchase(plan);
    }
  }

  Future<void> _startPurchase(SubscriptionPlanOffer plan) async {
    if (_purchasingPlanId != null) return;
    setState(() => _purchasingPlanId = plan.id);
    final toasts = ref.read(rikiToastServiceProvider.notifier);
    try {
      final result = await ref
          .read(subscriptionActionsProvider)
          .purchasePlan(plan.id);
      final userId = ref.read(authenticatedUserIdProvider);
      await PendingPaymentStore.save(
        userId,
        PendingPaymentRecord(
          purchaseId: result.purchaseId,
          checkoutUrl: result.checkoutUrl,
          planId: plan.id,
          planName: plan.name,
          expiresAt: result.expiresAt,
        ),
      );
      if (!mounted) return;
      setState(() {
        _pendingCheckout = result;
        _pendingStatus = 'Pending';
        _pollCount = 0;
      });
      _scheduleNextPoll(result.purchaseId);
      await _openCheckoutUrl(result.checkoutUrl);
    } catch (error) {
      if (!mounted) return;
      toasts.error(
        title: 'Chưa tạo được đơn thanh toán',
        description: appErrorMessage(error, context.l10n),
      );
    } finally {
      if (mounted) setState(() => _purchasingPlanId = null);
    }
  }

  void _scheduleNextPoll(int purchaseId) {
    _pollTimer?.cancel();
    if (_pollCount >= _maxPendingPolls || _pendingStatus != 'Pending') return;
    final delayIdx = _pollCount.clamp(0, _backoffSeconds.length - 1);
    final delay = Duration(seconds: _backoffSeconds[delayIdx]);
    _pollTimer = Timer(delay, () {
      if (!mounted || _pendingStatus != 'Pending') return;
      if (!_checkingStatus) {
        _pollCount++;
        unawaited(_checkStatus(purchaseId, silent: true));
      } else {
        _scheduleNextPoll(purchaseId);
      }
    });
  }

  static String _friendlyStatusLabel(String? status) =>
      switch (status?.trim().toLowerCase()) {
        'paid' => 'Thanh toán thành công',
        'failed' => 'Thanh toán chưa thành công',
        'cancelled' || 'canceled' => 'Giao dịch đã được hủy',
        'expired' => 'Phiên thanh toán đã hết hạn',
        _ => 'Đang chờ xác nhận thanh toán',
      };

  Future<void> _checkStatus(int purchaseId, {bool silent = false}) async {
    if (_checkingStatus) return;
    setState(() => _checkingStatus = true);
    final toasts = ref.read(rikiToastServiceProvider.notifier);
    final userId = ref.read(authenticatedUserIdProvider);
    try {
      final status = await ref
          .read(subscriptionActionsProvider)
          .checkPurchaseStatus(purchaseId);
      if (!mounted) return;
      setState(() => _pendingStatus = status);
      if (status != 'Pending') {
        _pollTimer?.cancel();
        await PendingPaymentStore.clear(userId);
        if (status == 'Paid') {
          ref.invalidate(studyAccessProvider);
          ref.invalidate(standardRoadmapProvider);
          ref.invalidate(activeLearningPathProvider);
          ref.invalidate(learningControllerProvider);
          ref.invalidate(homeControllerProvider);
          unawaited(_loadHistory(reset: true));
          toasts.success(title: 'Thanh toán thành công! Gói học đã được kích hoạt.');
        } else if (!silent) {
          toasts.info(
            title: 'Đơn thanh toán: ${_friendlyStatusLabel(status)}',
          );
        }
      } else {
        _scheduleNextPoll(purchaseId);
        if (!silent) {
          toasts.info(title: 'Đơn thanh toán đang chờ xác nhận.');
        }
      }
    } catch (error) {
      if (!mounted) return;
      if (_pendingStatus == 'Pending') {
        _scheduleNextPoll(purchaseId);
      }
      if (!silent) {
        toasts.error(
          title: 'Chưa kiểm tra được trạng thái',
          description: appErrorMessage(error, context.l10n),
        );
      }
    } finally {
      if (mounted) setState(() => _checkingStatus = false);
    }
  }

  Future<void> _loadHistory({bool reset = false, bool append = false}) async {
    final repo = ref.read(subscriptionV2RepositoryProvider);
    if (repo == null || _historyLoading) return;
    final targetPage = reset ? 1 : (append ? _historyPage + 1 : _historyPage);
    setState(() {
      _historyLoading = true;
      if (reset) {
        _historyError = null;
      }
    });
    try {
      final result = await repo.fetchHistory(
        status: _selectedStatus,
        category: _selectedCategory,
        page: targetPage,
        pageSize: 8,
      );
      if (!mounted) return;
      final mergedCategories = <String>{
        ..._historyCategories,
        ...result.availableCategories,
        for (final item in result.items)
          if (item.category != null && item.category!.trim().isNotEmpty)
            item.category!.trim(),
      }.toList(growable: false);
      setState(() {
        _historyItems = append
            ? <PurchasedSubscriptionRecord>[..._historyItems, ...result.items]
            : result.items;
        _historyPage = result.page;
        _historyTotal = result.total;
        _historyHasMore = result.hasMore;
        _historyCategories = mergedCategories;
        _historyLoadedOnce = true;
        _historyLoading = false;
        _historyError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _historyLoading = false;
        _historyLoadedOnce = true;
        _historyError = appErrorMessage(error, context.l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accessAsync = ref.watch(studyAccessProvider);
    final plansAsync = ref.watch(subscriptionPlansProvider);
    final hasHistoryV2 = ref.watch(subscriptionV2RepositoryProvider) != null;

    if (RikiBreakpoints.isCompact(context)) {
      return _buildCompactScaffold(accessAsync, plansAsync, hasHistoryV2);
    }

    return Scaffold(
      key: const Key('subscriptions_screen'),
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(title: const Text('Gói học & Lượt luyện tập')),
      body: RefreshIndicator(
        onRefresh: () => _refreshAll(hasHistoryV2),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space4),
          children: [
            if (_pendingCheckout != null) ...[
              _buildPendingCard(_pendingCheckout!),
              const SizedBox(height: AppSpacing.space4),
            ],
            switch (accessAsync) {
              AsyncLoading() => const RikiSkeleton(height: 120),
              AsyncError(:final error) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RikiErrorBanner(
                    message: appErrorMessage(error, context.l10n),
                  ),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(studyAccessProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
              AsyncData(:final value) => _buildAccessCard(value),
            },
            const SizedBox(height: AppSpacing.space5),
            Text('Các gói học & luyện tập', style: AppTypography.cardTitle),
            const SizedBox(height: AppSpacing.space3),
            switch (plansAsync) {
              AsyncLoading() => const RikiSkeleton(height: 180),
              AsyncError(:final error) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RikiErrorBanner(
                    message: appErrorMessage(error, context.l10n),
                  ),
                  TextButton.icon(
                    onPressed: () => ref.invalidate(subscriptionPlansProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
              AsyncData(:final value) => _buildGroupedPlans(
                value,
                hasActiveSelfStudy: accessAsync.asData?.value.active == true,
              ),
            },
            if (hasHistoryV2) ...[
              const SizedBox(height: AppSpacing.space4),
              ..._buildV2HistorySection(),
            ] else if (accessAsync case AsyncData(:final value)
                when value.purchases.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              Text('Lịch sử gói đã mua', style: AppTypography.cardTitle),
              const SizedBox(height: AppSpacing.space2),
              for (final p in value.purchases) _buildHistoryCard(p),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _refreshAll(bool hasHistoryV2) async {
    ref.invalidate(studyAccessProvider);
    ref.invalidate(subscriptionPlansProvider);
    await Future.wait([
      ref.read(studyAccessProvider.future),
      ref.read(subscriptionPlansProvider.future),
      if (hasHistoryV2) _loadHistory(reset: true),
    ]);
  }

  /// Điện thoại (< 768px): màn chi tiết "Gói học của tôi" với hai tab, lưới
  /// quyền lợi 2x2 và lịch sử mua gói trong bottom sheet.
  Widget _buildCompactScaffold(
    AsyncValue<StudyAccessStatus> accessAsync,
    AsyncValue<List<SubscriptionPlanOffer>> plansAsync,
    bool hasHistoryV2,
  ) {
    final access = accessAsync.asData?.value;
    final canShowHistory =
        hasHistoryV2 || (access?.purchases.isNotEmpty ?? false);
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      key: const Key('subscriptions_screen'),
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: canPop ? 0 : AppSpacing.space4,
        leadingWidth: canPop ? 116 : null,
        leading: canPop
            ? TextButton.icon(
                key: const Key('subscriptions_back_button'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  minimumSize: const Size(
                    RikiMobileMetrics.minTouchTarget,
                    RikiMobileMetrics.minTouchTarget,
                  ),
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                label: const Text('Quay lại'),
              )
            : null,
        title: const Text(
          'Gói học của tôi',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (canShowHistory)
            TextButton.icon(
              key: const Key('subscription_history_button'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brandPrimaryPressed,
                minimumSize: const Size(
                  RikiMobileMetrics.minTouchTarget,
                  RikiMobileMetrics.minTouchTarget,
                ),
              ),
              onPressed: () => unawaited(_openHistorySheet(access)),
              icon: const Icon(Icons.receipt_long_outlined, size: 20),
              label: const Text('Lịch sử'),
            ),
          const SizedBox(width: AppSpacing.space2),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RikiMobileMetrics.screenGutter,
              AppSpacing.space2,
              RikiMobileMetrics.screenGutter,
              AppSpacing.space1,
            ),
            child: RikiSegmentedControl<_PackagesTab>(
              segments: const <RikiChipItem<_PackagesTab>>[
                RikiChipItem(
                  value: _PackagesTab.current,
                  label: 'Gói đang dùng',
                  key: Key('subscription_tab_current'),
                ),
                RikiChipItem(
                  value: _PackagesTab.store,
                  label: 'Mua thêm / Gia hạn',
                  key: Key('subscription_tab_store'),
                ),
              ],
              selected: _mobileTab,
              onChanged: (tab) => setState(() => _mobileTab = tab),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refreshAll(hasHistoryV2),
              child: ListView(
                key: ValueKey<String>('subscription_tab_body_${_mobileTab.name}'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  RikiMobileMetrics.screenGutter,
                  AppSpacing.space2,
                  RikiMobileMetrics.screenGutter,
                  AppSpacing.space6 + MediaQuery.paddingOf(context).bottom,
                ),
                children: _mobileTab == _PackagesTab.current
                    ? _buildCurrentPlanTab(accessAsync)
                    : _buildStoreTab(plansAsync, accessAsync),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetry(Object error, VoidCallback onRetry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RikiErrorBanner(message: appErrorMessage(error, context.l10n)),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCurrentPlanTab(AsyncValue<StudyAccessStatus> accessAsync) {
    return [
      if (_pendingCheckout != null) ...[
        _buildPendingCard(_pendingCheckout!),
        const SizedBox(height: RikiMobileMetrics.cardGap),
      ],
      switch (accessAsync) {
        AsyncLoading() => const RikiSkeleton(height: 220),
        AsyncError(:final error) => _buildRetry(
          error,
          () => ref.invalidate(studyAccessProvider),
        ),
        AsyncData(:final value) => _buildMobileAccess(value),
      },
    ];
  }

  Widget _buildMobileAccess(StudyAccessStatus access) {
    final totalLimitedCredits = _totalLimitedCredits(access);
    final hasUnlimitedPool = access.speaking || access.writing;
    final expiresAt = access.selfStudyExpiresAt;
    final unlimited = StudentDisplayFormatters.isUnlimitedExpiry(expiresAt);
    final days = access.selfStudyDaysRemaining;
    final expiryText = access.active
        ? 'Hạn dùng: ${StudentDisplayFormatters.formatStudentExpiryDate(expiresAt)}'
              '${!unlimited && days != null ? ' · còn $days ngày' : ''}'
        : 'Bạn chưa có gói tự học nào đang hoạt động.';
    final legacyTotal = access.legacyAiBalances.fold<int>(
      0,
      (sum, b) => sum + b.remaining,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RikiCard(
          key: const Key('subscription_access_card'),
          backgroundColor: AppColors.cardWarmWhite,
          borderColor: access.active
              ? AppColors.brandBorder
              : AppColors.cardBorderMuted,
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: RikiMobileMetrics.minTouchTarget,
                    height: RikiMobileMetrics.minTouchTarget,
                    decoration: const BoxDecoration(
                      color: AppColors.brandSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.workspace_premium_rounded,
                      color: AppColors.brandPrimaryPressed,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gói đang dùng',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          access.active
                              ? StudentDisplayFormatters.sanitizeStudentLabel(
                                  access.planName ?? 'Gói tự học',
                                )
                              : 'Chưa có gói tự học',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  RikiStatusBadge(
                    label: access.active ? 'Đang hoạt động' : 'Chưa kích hoạt',
                    tone: access.active
                        ? RikiStatusTone.success
                        : RikiStatusTone.neutral,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Row(
                children: [
                  const Icon(
                    Icons.event_available_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(
                      expiryText,
                      key: const Key('subscription_expiry_text'),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              Container(
                key: const Key('subscription_ai_wallet_summary'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandTint,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.brandBorder),
                ),
                child: Text(
                  hasUnlimitedPool
                      ? 'Lượt luyện tập · $totalLimitedCredits+ lượt'
                      : 'Lượt luyện tập · $totalLimitedCredits lượt',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.brandPrimaryPressed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space5),
        Text('Quyền lợi gói học của bạn', style: AppTypography.cardTitle),
        const SizedBox(height: AppSpacing.space3),
        _QuotaBentoGrid(
          tiles: <_QuotaTile>[
            _QuotaTile(
              key: const Key('subscription_quota_ai_grading'),
              icon: Icons.fact_check_outlined,
              title: 'Chấm bài AI',
              value: 'Còn ${access.aiGradingUsesRemaining} lượt',
            ),
            _QuotaTile(
              key: const Key('subscription_quota_speaking'),
              icon: Icons.record_voice_over_outlined,
              title: 'Luyện nói',
              value: access.speaking
                  ? 'Tự do luyện tập'
                  : 'Còn ${access.speakingUsesRemaining} lượt',
              unlimited: access.speaking,
            ),
            _QuotaTile(
              key: const Key('subscription_quota_writing'),
              icon: Icons.edit_note_rounded,
              title: 'Luyện viết',
              value: access.writing
                  ? 'Tự do luyện tập'
                  : 'Còn ${access.writingUsesRemaining} lượt',
              unlimited: access.writing,
            ),
            _QuotaTile(
              key: const Key('subscription_quota_learning_path'),
              icon: Icons.alt_route_rounded,
              title: 'Gợi ý lộ trình',
              value: 'Còn ${access.learningPathUsesRemaining} lượt',
            ),
          ],
        ),
        if (access.legacyAiBalances.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space3),
          RikiDisclosure(
            headerKey: const Key('subscription_legacy_toggle'),
            title: 'Xem chi tiết lượt cộng thêm (+$legacyTotal lượt)',
            titleStyle: AppTypography.bodySmall.copyWith(
              color: AppColors.brandPrimaryPressed,
              fontWeight: FontWeight.w600,
            ),
            child: Column(
              children: [
                for (final b in access.legacyAiBalances)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space1,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            StudentDisplayFormatters.sanitizeStudentLabel(
                              b.label,
                            ),
                            style: AppTypography.bodySmall,
                          ),
                        ),
                        Text(
                          '+${b.remaining} lượt',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.space5),
        FilledButton(
          key: const Key('subscription_open_store_button'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => setState(() => _mobileTab = _PackagesTab.store),
          child: const Text('Mua thêm lượt hoặc Gia hạn gói →'),
        ),
      ],
    );
  }

  List<Widget> _buildStoreTab(
    AsyncValue<List<SubscriptionPlanOffer>> plansAsync,
    AsyncValue<StudyAccessStatus> accessAsync,
  ) {
    return [
      Text(
        'Chọn gói phù hợp với bạn',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.space3),
      switch (plansAsync) {
        AsyncLoading() => const RikiSkeleton(height: 180),
        AsyncError(:final error) => _buildRetry(
          error,
          () => ref.invalidate(subscriptionPlansProvider),
        ),
        AsyncData(:final value) => _buildGroupedPlans(
          value,
          hasActiveSelfStudy: accessAsync.asData?.value.active == true,
        ),
      },
    ];
  }

  Future<void> _openHistorySheet(StudyAccessStatus? access) async {
    final hasV2 = ref.read(subscriptionV2RepositoryProvider) != null;
    if (hasV2 && !_historyLoadedOnce && !_historyLoading) {
      unawaited(_loadHistory(reset: true));
    }
    await showRikiMobileSheet<void>(
      context: context,
      title: 'Lịch sử mua gói',
      builder: (_) => ListenableBuilder(
        listenable: _historyTick,
        builder: (context, _) => hasV2
            ? _buildMobileHistoryBody()
            : _buildLegacyHistoryBody(access),
      ),
    );
  }

  Widget _buildLegacyHistoryBody(StudyAccessStatus? access) {
    final purchases = access?.purchases ?? const <PurchasedSubscriptionRecord>[];
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(
        RikiMobileMetrics.screenGutter,
        0,
        RikiMobileMetrics.screenGutter,
        RikiMobileMetrics.screenGutter,
      ),
      children: [
        if (purchases.isEmpty)
          Text(
            'Chưa có giao dịch nào.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          for (final p in purchases) _buildMobileHistoryRow(p),
      ],
    );
  }

  Widget _buildMobileHistoryBody() {
    return ListView(
      key: const Key('sub_history_sheet'),
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: RikiMobileMetrics.screenGutter),
      children: [
        RikiFilterChipRow<String>(
          items: const <RikiChipItem<String>>[
            RikiChipItem(
              value: '',
              label: 'Tất cả',
              key: Key('sub_history_status_all'),
            ),
            RikiChipItem(
              value: 'active',
              label: 'Đang dùng',
              key: Key('sub_history_status_active'),
            ),
            RikiChipItem(
              value: 'expired',
              label: 'Hết hạn',
              key: Key('sub_history_status_expired'),
            ),
          ],
          selected: _selectedStatus ?? '',
          onSelected: (value) => _applyHistoryFilter(
            status: value.isEmpty ? null : value,
            clearStatus: value.isEmpty,
          ),
        ),
        if (_historyCategories.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space1),
          RikiFilterChipRow<String>(
            items: <RikiChipItem<String>>[
              const RikiChipItem(
                value: '',
                label: 'Tất cả loại',
                key: Key('sub_history_category_all'),
              ),
              for (final category in _historyCategories)
                RikiChipItem(
                  value: category,
                  label: _historyCategoryLabel(category),
                  key: ValueKey('sub_history_category_$category'),
                ),
            ],
            selected: _selectedCategory ?? '',
            onSelected: (value) => _applyHistoryFilter(
              category: value.isEmpty ? null : value,
              clearCategory: value.isEmpty,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.space2),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RikiMobileMetrics.screenGutter,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_historyTotal > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                  child: Text(
                    '$_historyTotal giao dịch',
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              if (_historyLoading && !_historyLoadedOnce)
                const RikiSkeleton(height: 88)
              else if (_historyError != null && _historyItems.isEmpty) ...[
                RikiErrorBanner(message: _historyError!),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _loadHistory(reset: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ),
              ] else if (_historyItems.isEmpty)
                Padding(
                  key: const Key('sub_history_empty'),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.space4,
                  ),
                  child: Text(
                    'Chưa có giao dịch phù hợp.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
              else ...[
                for (final p in _historyItems) _buildMobileHistoryRow(p),
                if (_historyHasMore)
                  Center(
                    child: OutlinedButton(
                      key: const Key('sub_history_load_more_button'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          0,
                          RikiMobileMetrics.minTouchTarget,
                        ),
                      ),
                      onPressed: _historyLoading
                          ? null
                          : () => _loadHistory(append: true),
                      child: Text(_historyLoading ? 'Đang tải...' : 'Tải thêm'),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Hàng lịch sử hai cột: tên gói + chi tiết bên trái, số tiền + trạng
  /// thái bên phải.
  Widget _buildMobileHistoryRow(PurchasedSubscriptionRecord p) {
    final categoryLabel = p.category != null && p.category!.trim().isNotEmpty
        ? _historyCategoryLabel(p.category!.trim())
        : null;
    final status = _historyStatus(p);
    final expiry = p.endDate == null
        ? null
        : StudentDisplayFormatters.isUnlimitedExpiry(p.endDate)
        ? StudentDisplayFormatters.unlimitedExpiryLabel
        : 'Hạn dùng ${StudentDisplayFormatters.formatStudentExpiryDate(p.endDate)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: RikiMobileMetrics.cardGap),
      child: RikiCard(
        key: ValueKey('sub_history_item_${p.id}'),
        backgroundColor: AppColors.cardWarmWhite,
        borderColor: AppColors.cardBorderMuted,
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StudentDisplayFormatters.sanitizeStudentLabel(p.planName),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [?categoryLabel, ?expiry].join(' · '),
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space3),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_vndFmt.format(p.amountPaid)}đ',
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.space1),
                RikiStatusBadge(label: status.label, tone: status.tone),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static int _totalLimitedCredits(StudyAccessStatus access) =>
      access.unifiedAiUsesRemaining > 0
      ? access.unifiedAiUsesRemaining
      : access.aiGradingUsesRemaining +
            (access.speaking ? 0 : access.speakingUsesRemaining) +
            (access.writing ? 0 : access.writingUsesRemaining) +
            access.learningPathUsesRemaining;

  static ({String label, RikiStatusTone tone}) _historyStatus(
    PurchasedSubscriptionRecord p,
  ) {
    final label = switch (p.status?.toLowerCase()) {
      'active' => 'Đang dùng',
      'paid' => p.active ? 'Đang dùng' : 'Đã thanh toán',
      'expired' => 'Hết hạn',
      'pending' => 'Chờ thanh toán',
      'cancelled' || 'canceled' => 'Đã hủy',
      'failed' => 'Thất bại',
      _ => p.active ? 'Đang dùng' : 'Hết hạn',
    };
    final tone = switch (label) {
      'Đang dùng' => RikiStatusTone.success,
      'Đã thanh toán' => RikiStatusTone.info,
      'Chờ thanh toán' => RikiStatusTone.warning,
      'Thất bại' => RikiStatusTone.danger,
      _ => RikiStatusTone.neutral,
    };
    return (label: label, tone: tone);
  }

  Widget _buildPendingCard(SubscriptionCheckoutResult checkout) {
    final isPaid = _pendingStatus == 'Paid';
    final statusLabel = _friendlyStatusLabel(_pendingStatus);
    return RikiCard(
      key: const Key('subscription_pending_card'),
      backgroundColor: AppColors.brandTint,
      borderColor: AppColors.brandBorder,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Đơn thanh toán · $statusLabel',
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 8),
          if (!isPaid)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (checkout.checkoutUrl.isNotEmpty)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () => _openCheckoutUrl(checkout.checkoutUrl),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: const Text('Mở trang thanh toán'),
                  ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: _checkingStatus
                      ? null
                      : () => _checkStatus(checkout.purchaseId),
                  child: Text(
                    _checkingStatus ? 'Đang kiểm tra...' : 'Kiểm tra trạng thái',
                  ),
                ),
                if (checkout.checkoutUrl.isNotEmpty)
                  TextButton(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: checkout.checkoutUrl),
                      );
                      if (mounted) {
                        ref
                            .read(rikiToastServiceProvider.notifier)
                            .info(title: 'Đã sao chép liên kết thanh toán.');
                      }
                    },
                    child: const Text('Sao chép liên kết'),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAccessCard(StudyAccessStatus access) {
    final totalLimitedCredits = access.unifiedAiUsesRemaining > 0
        ? access.unifiedAiUsesRemaining
        : access.aiGradingUsesRemaining +
              (access.speaking ? 0 : access.speakingUsesRemaining) +
              (access.writing ? 0 : access.writingUsesRemaining) +
              access.learningPathUsesRemaining;
    final hasUnlimitedPool = access.speaking || access.writing;

    return RikiCard(
      key: const Key('subscription_access_card'),
      backgroundColor: AppColors.cardWarmWhite,
      borderColor: AppColors.cardBorderMuted,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  access.active
                      ? (access.planName ?? 'Gói tự học đang hoạt động')
                      : 'Chưa có gói tự học hoạt động',
                  style: AppTypography.cardTitle,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                key: const Key('subscription_ai_wallet_summary'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandTint,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.brandBorder),
                ),
                child: Text(
                  hasUnlimitedPool
                      ? 'Lượt luyện tập · $totalLimitedCredits+ lượt'
                      : 'Lượt luyện tập · $totalLimitedCredits lượt',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (access.selfStudyExpiresAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Hạn dùng: ${StudentDisplayFormatters.formatStudentExpiryDate(access.selfStudyExpiresAt, format: _subDateFmt)}'
              '${access.selfStudyDaysRemaining != null && !StudentDisplayFormatters.isUnlimitedExpiry(access.selfStudyExpiresAt) ? ' (còn ${access.selfStudyDaysRemaining} ngày)' : ''}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Phân bổ quyền lợi theo kỹ năng',
            style: AppTypography.metadata.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _QuotaChip(
                label: 'Chấm bài: ${access.aiGradingUsesRemaining} lượt',
              ),
              _QuotaChip(
                label:
                    'Luyện nói: ${access.speaking ? 'Mở' : '${access.speakingUsesRemaining} lượt'}',
              ),
              _QuotaChip(
                label:
                    'Luyện viết: ${access.writing ? 'Mở' : '${access.writingUsesRemaining} lượt'}',
              ),
              _QuotaChip(
                label:
                    'Lộ trình cá nhân hóa: ${access.learningPathUsesRemaining} lượt',
              ),
            ],
          ),
          if (access.legacyAiBalances.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final b in access.legacyAiBalances)
                  _QuotaChip(
                    label: '+${b.remaining} lượt từ gói trước đây (${b.label})',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupedPlans(
    List<SubscriptionPlanOffer> plans, {
    required bool hasActiveSelfStudy,
  }) {
    final sellable = plans
        .where((p) => p.isSellable)
        .toList(growable: false);
    if (sellable.isEmpty) {
      return Text(
        'Hiện chưa có gói nào đang mở bán.',
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      );
    }

    const orderedGroups = <SubscriptionPlanGroup>[
      SubscriptionPlanGroup.selfStudy,
      SubscriptionPlanGroup.practicePack,
      SubscriptionPlanGroup.combo,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in orderedGroups)
          if (sellable.any((p) => p.planGroup == group)) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space2),
              child: Text(
                group.label,
                key: ValueKey<String>('plan_group_${group.code}'),
                style: AppTypography.sectionTitle.copyWith(fontSize: 16),
              ),
            ),
            for (final plan in sellable.where((p) => p.planGroup == group)) ...[
              _buildPlanCard(plan, hasActiveSelfStudy: hasActiveSelfStudy),
              const SizedBox(height: AppSpacing.space3),
            ],
            const SizedBox(height: AppSpacing.space2),
          ],
      ],
    );
  }

  void _applyHistoryFilter({
    String? status,
    bool clearStatus = false,
    String? category,
    bool clearCategory = false,
  }) {
    setState(() {
      if (clearStatus) {
        _selectedStatus = null;
      } else if (status != null) {
        _selectedStatus = status;
      }
      if (clearCategory) {
        _selectedCategory = null;
      } else if (category != null) {
        _selectedCategory = category;
      }
    });
    unawaited(_loadHistory(reset: true));
  }

  List<Widget> _buildV2HistorySection() {
    return [
      Row(
        children: [
          Expanded(
            child: Text('Lịch sử gói đã mua', style: AppTypography.cardTitle),
          ),
          if (_historyTotal > 0)
            Text(
              '$_historyTotal giao dịch',
              style: AppTypography.metadata.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.space2),
      RikiFilterGrid(
        children: [
          RikiFilterDropdown<String?>(
            key: const Key('sub_history_status_filter'),
            label: 'Trạng thái',
            value: _selectedStatus,
            isActive: _selectedStatus != null,
            options: const <RikiFilterOption<String?>>[
              RikiFilterOption<String?>(
                key: Key('sub_history_status_all'),
                value: null,
                label: 'Tất cả',
              ),
              RikiFilterOption<String?>(
                key: Key('sub_history_status_active'),
                value: 'active',
                label: 'Đang dùng',
              ),
              RikiFilterOption<String?>(
                key: Key('sub_history_status_expired'),
                value: 'expired',
                label: 'Hết hạn',
              ),
            ],
            onChanged: (next) => _applyHistoryFilter(
              status: next,
              clearStatus: next == null,
            ),
          ),
          if (_historyCategories.isNotEmpty)
            RikiFilterDropdown<String?>(
              key: const Key('sub_history_category_filter'),
              label: 'Loại gói',
              value: _selectedCategory,
              isActive: _selectedCategory != null,
              options: <RikiFilterOption<String?>>[
                const RikiFilterOption<String?>(
                  key: Key('sub_history_category_all'),
                  value: null,
                  label: 'Tất cả loại',
                ),
                for (final category in _historyCategories)
                  RikiFilterOption<String?>(
                    key: ValueKey('sub_history_category_$category'),
                    value: category,
                    label: _historyCategoryLabel(category),
                  ),
              ],
              onChanged: (next) => _applyHistoryFilter(
                category: next,
                clearCategory: next == null,
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.space2),
      if (_historyLoading && !_historyLoadedOnce)
        const RikiSkeleton(height: 88)
      else if (_historyError != null && _historyItems.isEmpty) ...[
        RikiErrorBanner(message: _historyError!),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _loadHistory(reset: true),
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ),
      ] else if (_historyItems.isEmpty)
        RikiCard(
          key: const Key('sub_history_empty'),
          backgroundColor: AppColors.cardWarmWhite,
          borderColor: AppColors.cardBorderMuted,
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Text(
            'Chưa có giao dịch phù hợp.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        )
      else ...[
        for (final p in _historyItems) _buildHistoryCard(p),
        if (_historyHasMore)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              child: OutlinedButton(
                key: const Key('sub_history_load_more_button'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: _historyLoading
                    ? null
                    : () => _loadHistory(append: true),
                child: Text(_historyLoading ? 'Đang tải...' : 'Tải thêm'),
              ),
            ),
          ),
      ],
    ];
  }

  Widget _buildHistoryCard(PurchasedSubscriptionRecord p) {
    final categoryLabel = p.category != null && p.category!.trim().isNotEmpty
        ? _historyCategoryLabel(p.category!.trim())
        : null;
    final statusLabel = _historyStatus(p).label;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RikiCard(
        key: ValueKey('sub_history_item_${p.id}'),
        backgroundColor: AppColors.cardWarmWhite,
        borderColor: AppColors.cardBorderMuted,
        padding: const EdgeInsets.all(AppSpacing.space3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.planName,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      ?categoryLabel,
                      '${_vndFmt.format(p.amountPaid)}đ',
                      if (p.endDate != null)
                        StudentDisplayFormatters.isUnlimitedExpiry(p.endDate)
                            ? StudentDisplayFormatters.unlimitedExpiryLabel
                            : 'Hạn dùng ${StudentDisplayFormatters.formatStudentExpiryDate(p.endDate, format: _subDateFmt)}',
                      'Lượt luyện tập còn: ${p.aiUsesRemaining}',
                    ].join(' · '),
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              statusLabel,
              style: AppTypography.bodySmall.copyWith(
                color: p.active ? AppColors.success : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _historyCategoryLabel(String category) {
    return switch (category.toLowerCase()) {
      'self_study' || 'selfstudy' => 'Gói tự học',
      'ai_pack' => 'Gói luyện tập',
      'combo' => 'Gói toàn diện',
      'speaking' => 'Luyện nói',
      'writing' => 'Luyện viết',
      'ai_grading' || 'aigrading' => 'Chấm bài tự động',
      'learning_path' || 'learningpath' => 'Lộ trình cá nhân hóa',
      _ => category,
    };
  }

  Widget _buildPlanCard(
    SubscriptionPlanOffer plan, {
    required bool hasActiveSelfStudy,
  }) {
    final isSelfStudyRenewal =
        hasActiveSelfStudy &&
        (plan.planGroup == SubscriptionPlanGroup.selfStudy ||
            plan.planGroup == SubscriptionPlanGroup.combo);

    return RikiCard(
      key: ValueKey('subscription_plan_${plan.id}'),
      backgroundColor: AppColors.cardWarmWhite,
      borderColor: plan.isPopular
          ? AppColors.brandPrimary
          : AppColors.cardBorderMuted,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(plan.name, style: AppTypography.cardTitle),
              ),
              Text(
                '${_vndFmt.format(plan.price)}đ',
                style: AppTypography.cardTitle.copyWith(
                  color: AppColors.brandPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              plan.kindLabel,
              if (plan.durationDays > 0) '${plan.durationDays} ngày',
              if (plan.aiUses > 0) '${plan.aiUses} lượt luyện tập',
            ].join(' · '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (plan.description != null && plan.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(plan.description!, style: AppTypography.bodySmall),
          ],
          if (plan.features.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final benefit in plan.features.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(benefit, style: AppTypography.metadata),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 12),
          RikiPrimaryButton(
            key: ValueKey('buy_subscription_${plan.id}'),
            label: _purchasingPlanId == plan.id
                ? 'Đang tạo liên kết thanh toán...'
                : isSelfStudyRenewal
                ? 'Gia hạn gói'
                : 'Mua gói ngay',
            onPressed: _purchasingPlanId == null
                ? () => _confirmAndStartPurchase(plan)
                : null,
          ),
        ],
      ),
    );
  }
}

class _QuotaChip extends StatelessWidget {
  const _QuotaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: AppTypography.metadata),
      visualDensity: VisualDensity.compact,
      backgroundColor: AppColors.surfaceSubtle,
    );
  }
}

enum _PackagesTab { current, store }

/// Lưới 2x2 quyền lợi gói học; mỗi hàng cao bằng ô cao nhất.
class _QuotaBentoGrid extends StatelessWidget {
  const _QuotaBentoGrid({required this.tiles});

  final List<_QuotaTile> tiles;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      if (rows.isNotEmpty) {
        rows.add(const SizedBox(height: RikiMobileMetrics.cardGap));
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: RikiMobileMetrics.cardGap),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _QuotaTile extends StatelessWidget {
  const _QuotaTile({
    required this.icon,
    required this.title,
    required this.value,
    this.unlimited = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool unlimited;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: AppColors.cardBorderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: Icon(icon, size: 20, color: AppColors.brandPrimaryPressed),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            title,
            style: AppTypography.metadata.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: unlimited ? AppColors.success : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
