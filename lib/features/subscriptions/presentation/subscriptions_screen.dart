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
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/domain/subscription_models.dart';
import 'package:url_launcher/url_launcher.dart';

final NumberFormat _vndFmt = NumberFormat('#,###', 'vi_VN');
final DateFormat _subDateFmt = DateFormat('dd/MM/yyyy');

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen>
    with WidgetsBindingObserver {
  SubscriptionCheckoutResult? _pendingCheckout;
  String? _pendingStatus;
  Timer? _pollTimer;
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_loadHistory(reset: true));
      }
    });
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
      _startPolling(pending.purchaseId);
      unawaited(_checkStatus(pending.purchaseId, silent: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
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

  Future<void> _startPurchase(SubscriptionPlanOffer plan) async {
    if (_purchasingPlanId != null) return;
    setState(() => _purchasingPlanId = plan.id);
    final toasts = ref.read(rikiToastServiceProvider.notifier);
    try {
      final result = await ref
          .read(subscriptionActionsProvider)
          .purchasePlan(plan.id);
      if (!mounted) return;
      setState(() {
        _pendingCheckout = result;
        _pendingStatus = 'Pending';
      });
      _startPolling(result.purchaseId);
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

  void _startPolling(int purchaseId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && _pendingStatus == 'Pending' && !_checkingStatus) {
        unawaited(_checkStatus(purchaseId, silent: true));
      }
    });
  }

  Future<void> _checkStatus(int purchaseId, {bool silent = false}) async {
    if (_checkingStatus) return;
    setState(() => _checkingStatus = true);
    final toasts = ref.read(rikiToastServiceProvider.notifier);
    try {
      final status = await ref
          .read(subscriptionActionsProvider)
          .checkPurchaseStatus(purchaseId);
      if (!mounted) return;
      setState(() => _pendingStatus = status);
      if (status != 'Pending') {
        _pollTimer?.cancel();
        if (status == 'Paid') {
          unawaited(_loadHistory(reset: true));
          toasts.success(title: 'Thanh toán thành công! Gói học đã được kích hoạt.');
        } else if (!silent) {
          toasts.info(title: 'Trạng thái đơn #$purchaseId: $status');
        }
      } else if (!silent) {
        toasts.info(title: 'Đơn #$purchaseId đang chờ thanh toán.');
      }
    } catch (error) {
      if (!mounted || silent) return;
      toasts.error(
        title: 'Chưa kiểm tra được trạng thái',
        description: appErrorMessage(error, context.l10n),
      );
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

    return Scaffold(
      key: const Key('subscriptions_screen'),
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(title: const Text('Gói tự học & Lượt AI')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(studyAccessProvider);
          ref.invalidate(subscriptionPlansProvider);
          await Future.wait([
            ref.read(studyAccessProvider.future),
            ref.read(subscriptionPlansProvider.future),
            if (hasHistoryV2) _loadHistory(reset: true),
          ]);
        },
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
            Text('Các gói & lượt bổ sung', style: AppTypography.cardTitle),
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
              AsyncData(:final value) => value.isEmpty
                  ? Text(
                      'Hiện chưa có gói nào đang mở bán.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  : Column(
                      children: [
                        for (final plan in value) ...[
                          _buildPlanCard(plan),
                          const SizedBox(height: AppSpacing.space3),
                        ],
                      ],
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

  Widget _buildPendingCard(SubscriptionCheckoutResult checkout) {
    final isPaid = _pendingStatus == 'Paid';
    final statusLabel = switch (_pendingStatus?.toLowerCase()) {
      'paid' => 'Đã thanh toán',
      'failed' => 'Thất bại',
      'cancelled' || 'canceled' => 'Đã hủy',
      _ => 'Chờ thanh toán',
    };
    return RikiCard(
      key: const Key('subscription_pending_card'),
      backgroundColor: AppColors.brandTint,
      borderColor: AppColors.brandBorder,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Đơn thanh toán #${checkout.purchaseId} · $statusLabel',
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 8),
          if (!isPaid)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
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
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAccessCard(StudyAccessStatus access) {
    final totalLimitedCredits =
        access.aiGradingUsesRemaining +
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
                      ? 'Ví lượt AI · $totalLimitedCredits+ lượt'
                      : 'Ví lượt AI · $totalLimitedCredits lượt',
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
              'Hạn dùng: ${_subDateFmt.format(access.selfStudyExpiresAt!)}'
              '${access.selfStudyDaysRemaining != null ? ' (còn ${access.selfStudyDaysRemaining} ngày)' : ''}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'Phân bổ lượt AI theo kỹ năng',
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
                label: 'Chấm AI: ${access.aiGradingUsesRemaining} lượt',
              ),
              _QuotaChip(
                label:
                    'Luyện nói AI: ${access.speaking ? 'Mở' : '${access.speakingUsesRemaining} lượt'}',
              ),
              _QuotaChip(
                label:
                    'Luyện viết AI: ${access.writing ? 'Mở' : '${access.writingUsesRemaining} lượt'}',
              ),
              _QuotaChip(
                label: 'Lộ trình AI: ${access.learningPathUsesRemaining} lượt',
              ),
            ],
          ),
        ],
      ),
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
    final statusLabel = switch (p.status?.toLowerCase()) {
      'active' => 'Đang dùng',
      'paid' => p.active ? 'Đang dùng' : 'Đã thanh toán',
      'expired' => 'Hết hạn',
      'pending' => 'Chờ thanh toán',
      'cancelled' || 'canceled' => 'Đã hủy',
      'failed' => 'Thất bại',
      _ => p.active ? 'Đang dùng' : 'Hết hạn',
    };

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
                        'HSD ${_subDateFmt.format(p.endDate!)}',
                      'Lượt AI còn: ${p.aiUsesRemaining}',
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
      'self_study' || 'selfstudy' => 'Tự học',
      'speaking' => 'Luyện nói AI',
      'writing' => 'Luyện viết AI',
      'ai_grading' || 'aigrading' => 'Chấm bài AI',
      'learning_path' || 'learningpath' => 'Lộ trình AI',
      _ => category,
    };
  }

  Widget _buildPlanCard(SubscriptionPlanOffer plan) {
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
              if (plan.aiUses > 0) '${plan.aiUses} lượt AI',
            ].join(' · '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (plan.description != null && plan.description!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(plan.description!, style: AppTypography.bodySmall),
          ],
          const SizedBox(height: 12),
          RikiPrimaryButton(
            key: ValueKey('buy_subscription_${plan.id}'),
            label: _purchasingPlanId == plan.id
                ? 'Đang tạo liên kết thanh toán...'
                : 'Mua gói ngay',
            onPressed: _purchasingPlanId == null
                ? () => _startPurchase(plan)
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
