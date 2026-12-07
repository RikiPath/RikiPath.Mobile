import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/app_error_message.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/safe_external_http_uri.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/utils/student_display_formatters.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/cohorts/presentation/widgets/cohort_summary_facts.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/cohorts/domain/cohort_operations.dart';
import 'package:rikipath_mobile/features/cohorts/domain/study_cohort.dart';
import 'package:url_launcher/url_launcher.dart';

class LearnerCohortsScreen extends ConsumerStatefulWidget {
  const LearnerCohortsScreen({super.key});

  @override
  ConsumerState<LearnerCohortsScreen> createState() =>
      _LearnerCohortsScreenState();
}

class _LearnerCohortsScreenState extends ConsumerState<LearnerCohortsScreen> {
  String _selectedLevel = 'ALL';
  final TextEditingController _searchController = TextEditingController();
  final Map<int, String> _idempotencyKeys = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dt) => DateFormat('dd/MM/yyyy HH:mm').format(dt);

  String _weekdayLabel(StudyCohortSummary cohort) {
    if (cohort.sessions.isEmpty) return 'Lịch cố định';
    final labels = <String>{
      for (final s in cohort.sessions) DateFormat('EEE').format(s.startTime),
    };
    return labels.join(', ');
  }

  bool _checkoutInFlight = false;

  String _formatPrice(num price) {
    final s = NumberFormat('#,##0', 'en_US').format(price).replaceAll(',', '.');
    return '$s đ';
  }

  Future<void> _confirmAndEnroll(StudyCohortSummary cohort) async {
    if (_checkoutInFlight) return;
    final byEntitlement = cohort.hasApprovedEntitlement;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xác nhận ghi danh lớp ${cohort.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cấp độ: ${cohort.level}'),
              const SizedBox(height: 4),
              Text(
                cohortIntensityText(cohort),
                key: const ValueKey('confirm_cohort_intensity'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                '${cohort.sessionMinutes ?? 90} phút/buổi · ${cohort.totalSessions ?? cohort.sessions.length} buổi',
              ),
              const SizedBox(height: 4),
              Text(
                'Học phí trọn khóa: ${_formatPrice(cohort.price)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text('Số chỗ còn lại: ${cohort.seatsAvailable}/${cohort.capacity}'),
              const SizedBox(height: 4),
              Text('Giáo viên: ${cohort.mentorName}'),
              const SizedBox(height: 4),
              Text('Khai giảng: ${_formatDate(cohort.startsAt)}'),
              const SizedBox(height: 4),
              Text('Hạn đăng ký: ${_formatDate(cohort.enrollmentClosesAtUtc)}'),
              if (cohort.sessions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Lịch học dự kiến (${cohort.sessions.length} buổi):',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                for (final s in cohort.sessions.take(5))
                  Text(
                    '• Buổi ${s.number}: ${DateFormat('dd/MM HH:mm').format(s.startTime)}–${DateFormat('HH:mm').format(s.endTime)}',
                    style: AppTypography.bodySmall,
                  ),
                if (cohort.sessions.length > 5)
                  Text(
                    '… và ${cohort.sessions.length - 5} buổi tiếp theo (xem đủ sau khi vào lớp).',
                    style: AppTypography.metadata.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
              if (cohort.entitlementReference != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Mã quyền lớp nhóm: ${cohort.entitlementReference}',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.brandPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              byEntitlement
                  ? 'Ghi danh bằng quyền học'
                  : 'Thanh toán trọn khóa',
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _checkoutInFlight) return;

    _checkoutInFlight = true;
    final key = _idempotencyKeys[cohort.id] ??= generateClientIdempotencyKey();
    try {
      final result = await runWithAppLoadingOverlay<CohortCheckoutResult>(
        context,
        title: byEntitlement
            ? 'Đang ghi danh lớp nhóm...'
            : 'Đang tạo phiên thanh toán...',
        action: () => ref
            .read(learnerCohortDiscoveryProvider.notifier)
            .checkoutCohort(
              cohortId: cohort.id,
              idempotencyKey: key,
              entitlementReference: byEntitlement
                  ? cohort.entitlementReference
                  : null,
            ),
      );
      if (!mounted) return;
      final toasts = ref.read(rikiToastServiceProvider.notifier);
      if (result.isEnrolled) {
        toasts.success(title: 'Đã ghi danh');
      } else if (result.requiresPayment) {
        toasts.info(title: 'Đang chờ xác nhận thanh toán');
        final checkoutUri = parseSafeExternalHttpUri(result.checkoutUrl);
        final launched =
            checkoutUri != null &&
            await launchUrl(
              checkoutUri,
              mode: LaunchMode.externalApplication,
            );
        if (!launched && mounted) {
          await Clipboard.setData(ClipboardData(text: result.checkoutUrl!));
          toasts.info(
            title: 'Đã sao chép liên kết thanh toán',
            description:
                'Chưa tự mở được trình duyệt. Bạn có thể tiếp tục thanh toán ngay trong chi tiết lớp.',
          );
        }
      } else {
        toasts.info(title: 'Đang chờ xác nhận thanh toán');
      }
      if (!mounted) return;
      if (result.courseId > 0) {
        await context.push(AppRoutes.learnerCohortDetail(result.courseId));
      } else {
        await context.push(AppRoutes.learnerMyCourses);
      }
    } catch (error) {
      if (!mounted) return;
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: 'Chưa thể ghi danh',
            description: appErrorMessage(error, context.l10n),
          );
    } finally {
      _checkoutInFlight = false;
    }
  }

  static const List<(String?, String)> _intensityOptions = [
    (null, 'Tất cả'),
    ('Light', 'Nhẹ'),
    ('Standard', 'Tiêu chuẩn'),
    ('Advanced', 'Nâng cao'),
  ];

  // Backend weekday convention: 0 = Sunday … 6 = Saturday.
  static const List<(int?, String)> _weekdayOptions = [
    (null, 'Mọi ngày'),
    (1, 'T2'),
    (2, 'T3'),
    (3, 'T4'),
    (4, 'T5'),
    (5, 'T6'),
    (6, 'T7'),
    (0, 'CN'),
  ];

  static const List<(String?, String?, String)> _timeOptions = [
    (null, null, 'Mọi giờ'),
    ('06:00', '12:00', 'Sáng (6h–12h)'),
    ('12:00', '18:00', 'Chiều (12h–18h)'),
    ('18:00', '23:00', 'Tối (18h–23h)'),
  ];

  /// Mentors seen across every load, so the Mentor options stay available
  /// after the list is narrowed by a server-side filter.
  final Map<int, String> _knownMentors = {};

  void _setFilter(CohortDiscoveryFilter filter) {
    ref.read(learnerCohortFilterProvider.notifier).setFilter(filter);
  }

  Widget _buildFilters(CohortDiscoveryFilter filter) {
    final mentors = _knownMentors.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final currentTime = (filter.fromTime, filter.toTime);
    final hasAnyFilter =
        _selectedLevel != 'ALL' ||
        filter.intensity != null ||
        filter.weekday != null ||
        filter.fromTime != null ||
        filter.toTime != null ||
        filter.mentorId != null;

    return Column(
      key: const Key('learner_cohort_filters'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RikiFilterGrid(
          children: [
            RikiFilterDropdown<String>(
              key: const Key('cohort_filter_level'),
              label: 'Cấp độ',
              value: _selectedLevel,
              isActive: _selectedLevel != 'ALL',
              options: [
                for (final level in ['ALL', 'N5', 'N4', 'N3', 'N2'])
                  RikiFilterOption<String>(
                    key: ValueKey('cohort_filter_level_$level'),
                    value: level,
                    label: level == 'ALL' ? 'Tất cả' : level,
                  ),
              ],
              onChanged: (level) {
                setState(() => _selectedLevel = level);
                _setFilter(
                  filter.copyWith(level: () => level == 'ALL' ? null : level),
                );
              },
            ),
            RikiFilterDropdown<String?>(
              key: const Key('cohort_filter_intensity'),
              label: 'Cường độ',
              value: filter.intensity,
              isActive: filter.intensity != null,
              options: [
                for (final (value, label) in _intensityOptions)
                  RikiFilterOption<String?>(
                    key: ValueKey('cohort_filter_intensity_${value ?? 'all'}'),
                    value: value,
                    label: label,
                  ),
              ],
              onChanged: (value) =>
                  _setFilter(filter.copyWith(intensity: () => value)),
            ),
            RikiFilterDropdown<int?>(
              key: const Key('cohort_filter_weekday'),
              label: 'Ngày học',
              value: filter.weekday,
              isActive: filter.weekday != null,
              options: [
                for (final (value, label) in _weekdayOptions)
                  RikiFilterOption<int?>(
                    key: ValueKey(
                      'cohort_filter_weekday_${value?.toString() ?? 'all'}',
                    ),
                    value: value,
                    label: label,
                  ),
              ],
              onChanged: (value) =>
                  _setFilter(filter.copyWith(weekday: () => value)),
            ),
            RikiFilterDropdown<(String?, String?)>(
              key: const Key('cohort_filter_time'),
              label: 'Khung giờ',
              value: currentTime,
              isActive: filter.fromTime != null || filter.toTime != null,
              options: [
                for (final (from, to, label) in _timeOptions)
                  RikiFilterOption<(String?, String?)>(
                    key: ValueKey(
                      'cohort_filter_time_${from ?? 'all'}_${to ?? 'all'}',
                    ),
                    value: (from, to),
                    label: label,
                  ),
              ],
              onChanged: (range) => _setFilter(
                filter.copyWith(fromTime: () => range.$1, toTime: () => range.$2),
              ),
            ),
            if (mentors.isNotEmpty)
              RikiFilterDropdown<int?>(
                key: const Key('cohort_filter_mentor'),
                label: 'Giáo viên',
                value: filter.mentorId,
                isActive: filter.mentorId != null,
                options: [
                  const RikiFilterOption<int?>(
                    key: ValueKey('cohort_filter_mentor_all'),
                    value: null,
                    label: 'Tất cả',
                  ),
                  for (final m in mentors)
                    RikiFilterOption<int?>(
                      key: ValueKey('cohort_filter_mentor_${m.key}'),
                      value: m.key,
                      label: m.value,
                    ),
                ],
                onChanged: (value) =>
                    _setFilter(filter.copyWith(mentorId: () => value)),
              ),
          ],
        ),
        if (hasAnyFilter)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const Key('cohort_filter_reset_button'),
              onPressed: () {
                setState(() => _selectedLevel = 'ALL');
                _setFilter(const CohortDiscoveryFilter());
              },
              icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
              label: const Text('Đặt lại bộ lọc'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: AppColors.brandPrimary,
              ),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Điện thoại (< 768px): banner lượt đăng ký một dòng + thanh "Tìm + Lọc".
  // ---------------------------------------------------------------------------

  void _resetAllFilters() {
    _searchController.clear();
    setState(() => _selectedLevel = 'ALL');
    ref.read(learnerCohortFilterProvider.notifier).clear();
  }

  static String? _labelFor<T>(List<(T, String)> options, T value) {
    for (final (v, label) in options) {
      if (v == value) return label;
    }
    return null;
  }

  Widget _buildEntitlementBanner(CohortDiscoveryData value) {
    final usable = value.entitlements.where((e) => e.isUsable).length;
    return Container(
      key: const Key('learner_cohorts_entitlement_banner'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
      decoration: BoxDecoration(
        color: AppColors.brandTint.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(
          color: AppColors.brandPrimary.withValues(alpha: 0.2),
        ),
      ),
      child: RikiDisclosure(
        headerKey: const Key('learner_cohorts_entitlement_toggle'),
        leading: const Icon(
          Icons.confirmation_number_outlined,
          size: 20,
          color: AppColors.brandPrimaryPressed,
        ),
        title: StudentDisplayFormatters.groupEnrollmentQuotaMessage(usable),
        titleMaxLines: 1,
        trailingLabel: 'Xem chi tiết',
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (value.entitlements.isEmpty)
                Text(
                  'Lượt đăng ký lớp nhóm đi kèm một số gói học. Khi bạn có lượt, thông tin sẽ hiện ở đây.',
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              else
                for (final ent in value.entitlements)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.space1),
                    child: Row(
                      children: [
                        Icon(
                          ent.isUsable
                              ? Icons.check_circle_outline_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 16,
                          color: ent.isUsable
                              ? AppColors.success
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child: Text(
                            StudentDisplayFormatters.humanizeEnrollmentRecord(
                              ent.status,
                              isUsable: ent.isUsable,
                            ),
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileSearchBar(CohortDiscoveryFilter filter) {
    final intensityLabel = _labelFor(_intensityOptions, filter.intensity);
    final weekdayLabel = _labelFor(_weekdayOptions, filter.weekday);
    String? timeLabel;
    for (final (from, to, label) in _timeOptions) {
      if (from == filter.fromTime && to == filter.toTime) timeLabel = label;
    }
    final mentorLabel = filter.mentorId == null
        ? null
        : _knownMentors[filter.mentorId];

    final tags = <RikiActiveFilterTag>[
      if (_selectedLevel != 'ALL')
        RikiActiveFilterTag(
          key: const Key('cohort_filter_tag_level'),
          label: _selectedLevel,
          onRemove: () {
            setState(() => _selectedLevel = 'ALL');
            _setFilter(filter.copyWith(level: () => null));
          },
        ),
      if (filter.intensity != null)
        RikiActiveFilterTag(
          key: const Key('cohort_filter_tag_intensity'),
          label: intensityLabel ?? filter.intensity!,
          onRemove: () => _setFilter(filter.copyWith(intensity: () => null)),
        ),
      if (filter.weekday != null)
        RikiActiveFilterTag(
          key: const Key('cohort_filter_tag_weekday'),
          label: weekdayLabel ?? '',
          onRemove: () => _setFilter(filter.copyWith(weekday: () => null)),
        ),
      if (filter.fromTime != null || filter.toTime != null)
        RikiActiveFilterTag(
          key: const Key('cohort_filter_tag_time'),
          label: timeLabel ?? 'Khung giờ',
          onRemove: () => _setFilter(
            filter.copyWith(fromTime: () => null, toTime: () => null),
          ),
        ),
      if (filter.mentorId != null)
        RikiActiveFilterTag(
          key: const Key('cohort_filter_tag_mentor'),
          label: mentorLabel ?? 'Giáo viên',
          onRemove: () => _setFilter(filter.copyWith(mentorId: () => null)),
        ),
    ];

    return RikiSearchFilterBar(
      key: const Key('learner_cohort_filters'),
      controller: _searchController,
      hintText: 'Tìm lớp, giáo viên hoặc lịch học',
      searchFieldKey: const Key('learner_cohorts_search_field'),
      filterButtonKey: const Key('cohort_filter_open_button'),
      onChanged: (_) => setState(() {}),
      onOpenFilters: () => _openFilterSheet(filter),
      activeFilterCount: tags.length,
      activeTags: tags,
    );
  }

  Future<void> _openFilterSheet(CohortDiscoveryFilter filter) async {
    final mentors = _knownMentors.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final result = await showRikiFilterSheet(
      context: context,
      title: 'Lọc lớp học',
      applyButtonKey: const Key('cohort_filter_apply_button'),
      resetButtonKey: const Key('cohort_filter_reset_button'),
      sections: <RikiFilterSection<Object?>>[
        RikiFilterSection<Object?>(
          id: 'level',
          title: 'Cấp độ',
          value: _selectedLevel,
          resetValue: 'ALL',
          options: [
            for (final level in ['ALL', 'N5', 'N4', 'N3', 'N2'])
              RikiFilterOption<Object?>(
                key: ValueKey('cohort_filter_level_$level'),
                value: level,
                label: level == 'ALL' ? 'Tất cả' : level,
              ),
          ],
        ),
        RikiFilterSection<Object?>(
          id: 'intensity',
          title: 'Cường độ',
          value: filter.intensity,
          resetValue: null,
          options: [
            for (final (value, label) in _intensityOptions)
              RikiFilterOption<Object?>(
                key: ValueKey('cohort_filter_intensity_${value ?? 'all'}'),
                value: value,
                label: label,
              ),
          ],
        ),
        RikiFilterSection<Object?>(
          id: 'weekday',
          title: 'Ngày học',
          value: filter.weekday,
          resetValue: null,
          options: [
            for (final (value, label) in _weekdayOptions)
              RikiFilterOption<Object?>(
                key: ValueKey(
                  'cohort_filter_weekday_${value?.toString() ?? 'all'}',
                ),
                value: value,
                label: label,
              ),
          ],
        ),
        RikiFilterSection<Object?>(
          id: 'time',
          title: 'Khung giờ',
          value: (filter.fromTime, filter.toTime),
          resetValue: (null, null),
          options: [
            for (final (from, to, label) in _timeOptions)
              RikiFilterOption<Object?>(
                key: ValueKey(
                  'cohort_filter_time_${from ?? 'all'}_${to ?? 'all'}',
                ),
                value: (from, to),
                label: label,
              ),
          ],
        ),
        if (mentors.isNotEmpty)
          RikiFilterSection<Object?>(
            id: 'mentor',
            title: 'Giáo viên',
            value: filter.mentorId,
            resetValue: null,
            options: [
              const RikiFilterOption<Object?>(
                key: ValueKey('cohort_filter_mentor_all'),
                value: null,
                label: 'Tất cả',
              ),
              for (final m in mentors)
                RikiFilterOption<Object?>(
                  key: ValueKey('cohort_filter_mentor_${m.key}'),
                  value: m.key,
                  label: m.value,
                ),
            ],
          ),
      ],
    );
    if (result == null || !mounted) return;
    final level = result['level'] as String? ?? 'ALL';
    final time = result['time'] as (String?, String?)? ?? (null, null);
    setState(() => _selectedLevel = level);
    _setFilter(
      filter.copyWith(
        level: () => level == 'ALL' ? null : level,
        intensity: () => result['intensity'] as String?,
        weekday: () => result['weekday'] as int?,
        fromTime: () => time.$1,
        toTime: () => time.$2,
        mentorId: () => result['mentor'] as int?,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = RikiBreakpoints.isCompact(context);
    final state = ref.watch(learnerCohortDiscoveryProvider);
    final filter = ref.watch(learnerCohortFilterProvider);
    final query = _searchController.text.trim().toLowerCase();
    final data = state.value;
    for (final c in data?.cohorts ?? const <StudyCohortSummary>[]) {
      if (c.mentorId > 0 && c.mentorName.isNotEmpty) {
        _knownMentors[c.mentorId] = c.mentorName;
      }
    }

    return Scaffold(
      key: const Key('learner_cohorts_screen'),
      backgroundColor: AppColors.learnerBackground,
      appBar: AppBar(
        title: const Text('Khám phá lớp học'),
        actions: [
          IconButton(
            key: const Key('learner_cohorts_to_mentors_btn'),
            tooltip: 'Tìm Giáo viên',
            onPressed: () => context.push(AppRoutes.learnerMentors),
            icon: const Icon(Icons.person_search_outlined),
          ),
          TextButton.icon(
            key: const Key('learner_cohorts_to_my_courses_btn'),
            onPressed: () => context.push(AppRoutes.learnerMyCourses),
            icon: const Icon(Icons.school_outlined, size: 18),
            label: const Text('Lớp của tôi'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: switch ((data, state)) {
          (null, AsyncError(:final error)) => Center(
            child: RikiErrorState(
              title: context.l10n.toastActionFailedTitle,
              message: appErrorMessage(error, context.l10n),
              actionLabel: context.l10n.retry,
              onAction: ref
                  .read(learnerCohortDiscoveryProvider.notifier)
                  .refresh,
              compact: true,
            ),
          ),
          (null, _) => const RikiSectionSkeleton(
            key: Key('learner_cohorts_loading'),
            itemCount: 3,
            cardHeight: 118,
            showSearch: false,
            showFilters: false,
          ),
          (final CohortDiscoveryData value, _) => RefreshIndicator(
            onRefresh: ref
                .read(learnerCohortDiscoveryProvider.notifier)
                .refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              children: [
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(
                      key: Key('learner_cohorts_reloading'),
                    ),
                  ),
                if (compact) ...[
                  _buildEntitlementBanner(value),
                  const SizedBox(height: RikiMobileMetrics.cardGap),
                  _buildMobileSearchBar(filter),
                  const SizedBox(height: AppSpacing.space4),
                ] else ...[
                RikiCard(
                  backgroundColor: AppColors.brandTint.withValues(alpha: 0.45),
                  borderColor: AppColors.brandPrimary.withValues(alpha: 0.2),
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quyền ghi danh lớp nhóm được cấp theo từng khóa (${value.entitlements.where((e) => e.isUsable).length} quyền khả dụng).',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (value.entitlements.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        for (final ent in value.entitlements)
                          Text(
                            '• ${StudentDisplayFormatters.humanizeEnrollmentRecord(ent.status, isUsable: ent.isUsable)}',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                _buildFilters(filter),
                const SizedBox(height: AppSpacing.space2),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên lớp, Giáo viên hoặc lịch học...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                ],
                Builder(
                  builder: (context) {
                    final filtered = value.cohorts.where((c) {
                      if (_selectedLevel != 'ALL' &&
                          c.level != _selectedLevel) {
                        return false;
                      }
                      if (query.isEmpty) return true;
                      return c.name.toLowerCase().contains(query) ||
                          c.mentorName.toLowerCase().contains(query) ||
                          _weekdayLabel(c).toLowerCase().contains(query);
                    }).toList();

                    if (filtered.isEmpty) {
                      final hasFilters = !filter.isEmpty || query.isNotEmpty;
                      return Column(
                        key: const Key('learner_cohorts_empty'),
                        children: [
                          RikiEmptyState(
                            icon: Icons.groups_outlined,
                            title: hasFilters
                                ? 'Không có lớp khớp bộ lọc'
                                : 'Chưa có lớp ôn phù hợp',
                            message: hasFilters
                                ? 'Thử bỏ bớt điều kiện cường độ, ngày học, khung giờ hoặc Giáo viên. Lớp mới được mở thường xuyên theo lịch khai giảng.'
                                : 'Hiện chưa có lớp nào mở ghi danh. Hãy quay lại kiểm tra lịch khai giảng mới.',
                          ),
                          if (hasFilters)
                            TextButton.icon(
                              key: const Key('learner_cohorts_clear_filters'),
                              onPressed: _resetAllFilters,
                              icon: const Icon(Icons.filter_alt_off_outlined),
                              label: Text(
                                compact ? 'Đặt lại bộ lọc' : 'Xóa bộ lọc',
                              ),
                            ),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        for (final cohort in filtered) ...[
                          RikiCard(
                            key: ValueKey('cohort_card_${cohort.id}'),
                            backgroundColor: AppColors.cardWarmWhite,
                            borderColor: AppColors.cardBorderMuted,
                            padding: const EdgeInsets.all(AppSpacing.space4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CohortSummaryFacts(
                                  cohort: cohort,
                                  reviewLine: _CohortReviewSummaryLine(
                                    key: ValueKey(
                                      'cohort_review_summary_${cohort.id}',
                                    ),
                                    mentorId: cohort.mentorId,
                                  ),
                                ),
                                if (!cohort.hasApprovedEntitlement &&
                                    cohort.entitlementStatusMessage !=
                                        null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    cohort.entitlementStatusMessage!,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                if (cohort.myEnrollmentCourseId != null)
                                  RikiSecondaryButton(
                                    label:
                                        cohort.myEnrollmentPaymentState ==
                                            'AwaitingPayment'
                                        ? 'Tiếp tục thanh toán'
                                        : 'Vào lớp đang học',
                                    onPressed: () => context.push(
                                      AppRoutes.learnerCohortDetail(
                                        cohort.myEnrollmentCourseId!,
                                      ),
                                    ),
                                  )
                                else
                                  RikiPrimaryButton(
                                    key: ValueKey('enroll_cohort_${cohort.id}'),
                                    label: cohort.enrollmentOpen
                                        ? 'Đăng ký vào lớp'
                                        : 'Chưa mở ghi danh',
                                    onPressed: cohort.enrollmentOpen
                                        ? () => _confirmAndEnroll(cohort)
                                        : null,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space3),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}

/// "★ 4.6 · 12 đánh giá" from the public cohort review summary, or
/// "Chưa có đánh giá" when the Mentor has none yet. Failures stay silent:
/// the summary is informative only and must not block enrollment.
class _CohortReviewSummaryLine extends ConsumerWidget {
  const _CohortReviewSummaryLine({required this.mentorId, super.key});

  final int mentorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (mentorId <= 0) return const SizedBox.shrink();
    final summary = ref.watch(learnerMentorReviewSummaryProvider(mentorId));
    final style = AppTypography.metadata.copyWith(
      color: AppColors.textSecondary,
    );
    return switch (summary) {
      AsyncData(:final value) when value.hasReviews => Row(
        children: [
          const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
          const SizedBox(width: 2),
          Expanded(
            child: Text(
              '${value.averageRating.toStringAsFixed(1)} · ${value.reviewCount} đánh giá lớp nhóm',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
      AsyncData() => Text('Chưa có đánh giá', style: style),
      _ => const SizedBox(height: 16),
    };
  }
}
