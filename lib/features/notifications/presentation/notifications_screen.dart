import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/notifications/application/push_notification_service.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';
import 'package:rikipath_mobile/features/notifications/domain/push_notification_payload.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationControllerProvider);
    final v2Repo = ref.watch(notificationV2RepositoryProvider);
    const fallbackRoute = AppRoutes.home;
    final canPopRoute =
        GoRouter.maybeOf(context)?.canPop() ?? Navigator.of(context).canPop();

    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          popOrGo(context, fallbackRoute);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.learnerBackground,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => popOrGo(context, fallbackRoute),
          ),
          title: Text(context.l10n.notifications),
          actions: [
            TextButton(
              onPressed:
                  state.value != null &&
                      !state.value!.isMutating &&
                      !state.value!.isListUnavailable &&
                      state.value!.items.any((item) => !item.isRead)
                  ? () => _markAllRead(context, ref)
                  : null,
              child: Text(context.l10n.markAllNotificationsRead),
            ),
          ],
        ),
        body: state.when(
          loading: () => RikiFullScreenLoader(
            title: context.l10n.loading,
            subtitle: context.l10n.notifications,
          ),
          error: (_, _) => _ErrorView(
            onRetry: ref.read(notificationControllerProvider.notifier).retry,
          ),
          data: (data) {
            if (data.isListUnavailable) {
              return _ErrorView(
                onRetry: ref.read(notificationControllerProvider.notifier).retry,
              );
            }
            if (data.items.isEmpty &&
                v2Repo == null &&
                data.filter == NotificationFilter.all) {
              return const _EmptyView();
            }

            final showFilters =
                v2Repo != null ||
                data.items.isNotEmpty ||
                data.filter != NotificationFilter.all;

            return Column(
              children: [
                if (showFilters)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space4,
                      AppSpacing.space3,
                      AppSpacing.space4,
                      AppSpacing.space1,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              chipKey: const ValueKey<String>(
                                'notif_filter_all',
                              ),
                              label: 'Tất cả',
                              selected: data.filter == NotificationFilter.all,
                              onSelected: () => ref
                                  .read(notificationControllerProvider.notifier)
                                  .setFilter(NotificationFilter.all),
                            ),
                            const SizedBox(width: AppSpacing.space2),
                            _FilterChip(
                              chipKey: const ValueKey<String>(
                                'notif_filter_unread',
                              ),
                              label: data.unreadCount != null
                                  ? 'Chưa đọc (${data.unreadCount})'
                                  : 'Chưa đọc',
                              selected: data.filter == NotificationFilter.unread,
                              onSelected: () => ref
                                  .read(notificationControllerProvider.notifier)
                                  .setFilter(NotificationFilter.unread),
                            ),
                            const SizedBox(width: AppSpacing.space2),
                            _FilterChip(
                              chipKey: const ValueKey<String>(
                                'notif_filter_actionable',
                              ),
                              label: data.actionableCount > 0
                                  ? 'Cần xử lý (${data.actionableCount})'
                                  : 'Cần xử lý',
                              selected:
                                  data.filter == NotificationFilter.actionable,
                              onSelected: () => ref
                                  .read(notificationControllerProvider.notifier)
                                  .setFilter(NotificationFilter.actionable),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (data.isUnreadCountUnavailable)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space4,
                      AppSpacing.space3,
                      AppSpacing.space4,
                      0,
                    ),
                    child: RikiInfoBanner(
                      message: context.l10n.notificationsCountUnavailable,
                    ),
                  ),
                Expanded(
                  child: data.items.isEmpty
                      ? const _EmptyView()
                      : RefreshIndicator(
                          color: AppColors.brandPrimary,
                          onRefresh: () => ref
                              .read(notificationControllerProvider.notifier)
                              .retry(),
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(AppSpacing.space4),
                            itemCount:
                                data.items.length + (data.hasMore ? 1 : 0),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.space3),
                            itemBuilder: (context, index) {
                              if (data.hasMore && index == data.items.length) {
                                return Center(
                                  child: RikiSecondaryButton(
                                    key: const ValueKey<String>(
                                      'notifications_load_more_btn',
                                    ),
                                    label: data.isLoadingMore
                                        ? 'Đang tải...'
                                        : 'Tải thêm',
                                    onPressed: data.isLoadingMore
                                        ? null
                                        : () => ref
                                            .read(
                                              notificationControllerProvider
                                                  .notifier,
                                            )
                                            .loadMore(),
                                  ),
                                );
                              }
                              final item = data.items[index];
                              return _NotificationTile(
                                notification: item,
                                supportsToggleRead: v2Repo != null,
                                onToggleRead: data.isMutating
                                    ? null
                                    : () => _toggleRead(context, ref, item),
                                onTap: data.isMutating
                                    ? null
                                    : () =>
                                        _openNotification(context, ref, item),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _toggleRead(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    final notifier = ref.read(notificationControllerProvider.notifier);
    final ok = notification.isRead
        ? await notifier.markUnread(notification)
        : await notifier.markRead(notification);
    if (!ok && context.mounted) {
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(title: context.l10n.notificationsUpdateFailed);
    }
  }

  Future<void> _openNotification(
    BuildContext context,
    WidgetRef ref,
    AppNotification notification,
  ) async {
    if (!notification.isRead) {
      final success = await ref
          .read(notificationControllerProvider.notifier)
          .markRead(notification);
      if (!context.mounted) return;
      if (!success) {
        ref
            .read(rikiToastServiceProvider.notifier)
            .error(title: context.l10n.notificationsUpdateFailed);
        return;
      }
    }
    if (!context.mounted) return;
    final role = ref.read(authSessionControllerProvider).currentRole?.apiValue;
    final destination = ref
        .read(pushNotificationServiceProvider)
        .resolveDeepLink(
          PushNotificationPayload(
            notificationId: notification.id.toString(),
            title: notification.title,
            body: notification.message,
            type: notification.type,
            linkUrl: notification.linkUrl,
          ),
          role: role,
        );
    if (destination != AppRoutes.notifications) {
      navigateContextAware(context, destination);
    }
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final success = await ref
        .read(notificationControllerProvider.notifier)
        .markAllRead();
    if (success || !context.mounted) return;
    ref
        .read(rikiToastServiceProvider.notifier)
        .error(title: context.l10n.notificationsUpdateFailed);
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final ValueKey<String> chipKey;
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.supportsToggleRead,
    required this.onTap,
    this.onToggleRead,
  });

  final AppNotification notification;
  final bool supportsToggleRead;
  final VoidCallback? onTap;
  final VoidCallback? onToggleRead;

  static ({Color color, IconData icon}) _semanticStyle(
    String category,
    bool isRead,
  ) {
    switch (category.trim().toLowerCase()) {
      case 'success':
        return (
          color: AppColors.success,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'warning':
        return (
          color: AppColors.warningText,
          icon: Icons.warning_amber_rounded,
        );
      case 'error':
      case 'danger':
        return (
          color: AppColors.error,
          icon: Icons.error_outline_rounded,
        );
      case 'brand':
      case 'action':
        return (
          color: AppColors.brandPrimary,
          icon: Icons.bolt_rounded,
        );
      case 'achievement':
      case 'milestone':
        return (
          color: AppColors.brandSecondary,
          icon: Icons.emoji_events_outlined,
        );
      case 'neutral':
      case 'muted':
        return (
          color: AppColors.textSecondary,
          icon: Icons.notifications_none_outlined,
        );
      default:
        return (
          color: isRead ? AppColors.textSecondary : AppColors.info,
          icon: isRead
              ? Icons.notifications_none_outlined
              : Icons.notifications_active_outlined,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = _semanticStyle(
      notification.semanticCategory,
      notification.isRead,
    );

    return Semantics(
      button: onTap != null,
      label: '${notification.title}. ${notification.message}',
      excludeSemantics: true,
      child: RikiCard(
        backgroundColor: notification.isRead
            ? AppColors.cardWarmWhite
            : AppColors.brandTint,
        borderColor: notification.isRead
            ? AppColors.cardBorderMuted
            : AppColors.brandSelectedBorder,
        boxShadow: notification.isRead
            ? const <BoxShadow>[]
            : AppShadows.sakuraSubtle,
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: notification.isRead
                    ? AppColors.surfaceSubtle
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              child: Icon(tone.icon, color: tone.color, size: 22),
            ),
            title: Text(
              notification.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardTitle,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall,
                  ),
                  if (notification.isActionPending) ...[
                    const SizedBox(height: 6),
                    const RikiStatusBadge(
                      label: 'Cần xử lý',
                      tone: RikiStatusTone.warning,
                    ),
                  ],
                  if (notification.createdAt != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy · HH:mm')
                          .format(notification.createdAt!.toLocal()),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing: supportsToggleRead
                ? IconButton(
                    key: ValueKey<String>(
                      'notification_toggle_read_${notification.id}',
                    ),
                    tooltip: notification.isRead
                        ? 'Đánh dấu chưa đọc'
                        : 'Đánh dấu đã đọc',
                    onPressed: onToggleRead,
                    icon: Icon(
                      notification.isRead
                          ? Icons.mark_email_unread_outlined
                          : Icons.mark_email_read_outlined,
                      size: 20,
                      color: notification.isRead
                          ? AppColors.textMuted
                          : AppColors.brandPrimary,
                    ),
                  )
                : (notification.isRead
                      ? null
                      : const ExcludeSemantics(
                          child: Icon(
                            Icons.circle,
                            key: ValueKey<String>(
                              'notification_unread_indicator',
                            ),
                            size: 9,
                            color: AppColors.brandPrimary,
                          ),
                        )),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return RikiEmptyState(
      icon: Icons.notifications_none_outlined,
      title: context.l10n.notifications,
      message: context.l10n.notificationsEmpty,
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return RikiErrorState(
      title: context.l10n.notificationsLoadFailed,
      message: context.l10n.checkConnectionRetry,
      actionLabel: context.l10n.retry,
      onAction: onRetry,
    );
  }
}
