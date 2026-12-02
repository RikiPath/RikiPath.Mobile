import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/notifications/data/api_notification_repository.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';
import 'package:rikipath_mobile/features/notifications/domain/push_notification_payload.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => ApiNotificationRepository(ref.watch(apiClientProvider)),
);

final notificationV2RepositoryProvider = Provider<NotificationV2Repository?>(
  (ref) {
    final repo = ref.watch(notificationRepositoryProvider);
    return repo is NotificationV2Repository
        ? repo as NotificationV2Repository
        : null;
  },
);

final notificationBellClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, NotificationState>(
      NotificationController.new,
      retry: (_, _) => null,
    );

final notificationBellTriggerProvider =
    NotifierProvider<
      NotificationBellTriggerController,
      NotificationBellTriggerState
    >(NotificationBellTriggerController.new);

class NotificationController extends AsyncNotifier<NotificationState> {
  int? _previousUserId;

  NotificationRepository get _repository =>
      ref.read(notificationRepositoryProvider);

  NotificationV2Repository? get _v2Repository =>
      ref.read(notificationV2RepositoryProvider);

  NotificationFilter _activeFilter = NotificationFilter.all;

  @override
  Future<NotificationState> build() async {
    final currentUserId = ref.watch(authenticatedUserIdProvider);
    final wasAuthenticated = _previousUserId != null;
    _previousUserId = currentUserId;

    if (wasAuthenticated && currentUserId == null) {
      _activeFilter = NotificationFilter.all;
      return const NotificationState(
        items: <AppNotification>[],
        unreadCount: 0,
      );
    }

    return _fetchState(filter: _activeFilter);
  }

  Future<NotificationState> _fetchState({
    required NotificationFilter filter,
    int page = 1,
  }) async {
    final v2 = _v2Repository;
    if (v2 != null) {
      final (pageResult, unreadResult, actionableResult) = await (
        _capture(
          () => v2.loadPagedNotifications(
            onlyUnread: filter == NotificationFilter.unread,
            onlyActionable: filter == NotificationFilter.actionable,
            page: page,
          ),
        ),
        _capture(_repository.loadUnreadCount),
        _capture(v2.loadActionableCount),
      ).wait;
      if (pageResult.error != null && unreadResult.error != null) {
        throw pageResult.error!;
      }
      final loaded = pageResult.data;
      return NotificationState(
        items: loaded?.items ?? const <AppNotification>[],
        unreadCount: unreadResult.data,
        actionableCount: actionableResult.data ?? 0,
        filter: filter,
        page: loaded?.page ?? page,
        hasMore: loaded?.hasMore ?? false,
        isListUnavailable: pageResult.error != null,
        isUnreadCountUnavailable: unreadResult.error != null,
      );
    }

    final (listResult, countResult) = await (
      _capture(
        () => _repository.loadNotifications(
          unreadOnly: filter == NotificationFilter.unread,
        ),
      ),
      _capture(_repository.loadUnreadCount),
    ).wait;
    if (listResult.error != null && countResult.error != null) {
      throw listResult.error!;
    }
    var items = listResult.data ?? const <AppNotification>[];
    if (filter == NotificationFilter.actionable) {
      items = items
          .where((item) => item.actionRequired)
          .toList(growable: false);
    }
    return NotificationState(
      items: items,
      unreadCount: countResult.data,
      actionableCount: items.where((i) => i.isActionPending).length,
      filter: filter,
      isListUnavailable: listResult.error != null,
      isUnreadCountUnavailable: countResult.error != null,
    );
  }

  Future<_ReadResult<T>> _capture<T>(Future<T> Function() read) async {
    try {
      return _ReadResult<T>.success(await read());
    } catch (error) {
      return _ReadResult<T>.failure(error);
    }
  }

  Future<void> setFilter(NotificationFilter filter) async {
    if (_activeFilter == filter && state.hasValue) return;
    _activeFilter = filter;
    state = const AsyncLoading<NotificationState>();
    state = await AsyncValue.guard(() => _fetchState(filter: filter));
  }

  Future<void> loadMore() async {
    final v2 = _v2Repository;
    final current = state.value;
    if (v2 == null ||
        current == null ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = await v2.loadPagedNotifications(
        onlyUnread: current.filter == NotificationFilter.unread,
        onlyActionable: current.filter == NotificationFilter.actionable,
        page: current.page + 1,
      );
      state = AsyncData(
        current.copyWith(
          items: <AppNotification>[...current.items, ...nextPage.items],
          page: nextPage.page,
          hasMore: nextPage.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading<NotificationState>();
    state = await AsyncValue.guard(() => _fetchState(filter: _activeFilter));
  }

  Future<bool> markRead(AppNotification notification) async {
    if (notification.isRead) return true;
    final current = state.value;
    if (current == null || current.isMutating) return false;
    final optimistic = current.optimisticRead(notification.id);
    state = AsyncData(optimistic);
    try {
      await _repository.markRead(notification.id);
      state = AsyncData(optimistic.finishMutation());
      ref.invalidate(sidebarCountersProvider);
      return true;
    } catch (_) {
      state = AsyncData(current);
      return false;
    }
  }

  Future<bool> markUnread(AppNotification notification) async {
    if (!notification.isRead) return true;
    final v2 = _v2Repository;
    final current = state.value;
    if (v2 == null || current == null || current.isMutating) return false;
    final optimistic = current.optimisticUnread(notification.id);
    state = AsyncData(optimistic);
    try {
      await v2.markUnread(notification.id);
      state = AsyncData(optimistic.finishMutation());
      ref.invalidate(sidebarCountersProvider);
      return true;
    } catch (_) {
      state = AsyncData(current);
      return false;
    }
  }

  Future<bool> markAllRead() async {
    final current = state.value;
    if (current == null || current.isMutating) return false;
    if (current.items.every((item) => item.isRead)) return true;
    final optimistic = current.allRead();
    state = AsyncData(optimistic);
    try {
      await _repository.markAllRead();
      state = AsyncData(optimistic.finishMutation());
      ref.invalidate(sidebarCountersProvider);
      return true;
    } catch (_) {
      state = AsyncData(current);
      return false;
    }
  }
}

/// Tracks notification identities across the active user session and emits a
/// monotonic [ringSequence] only when genuinely new unread notifications arrive
/// after the initial baseline load.
class NotificationBellTriggerState {
  const NotificationBellTriggerState({
    this.ringSequence = 0,
    this.consumedSequence = 0,
    this.lastRingAt,
    this.hasBaseline = false,
  });

  final int ringSequence;
  final int consumedSequence;
  final DateTime? lastRingAt;
  final bool hasBaseline;

  bool get hasPendingRing => ringSequence > consumedSequence;

  NotificationBellTriggerState copyWith({
    int? ringSequence,
    int? consumedSequence,
    DateTime? lastRingAt,
    bool? hasBaseline,
  }) {
    return NotificationBellTriggerState(
      ringSequence: ringSequence ?? this.ringSequence,
      consumedSequence: consumedSequence ?? this.consumedSequence,
      lastRingAt: lastRingAt ?? this.lastRingAt,
      hasBaseline: hasBaseline ?? this.hasBaseline,
    );
  }
}

class NotificationBellTriggerController
    extends Notifier<NotificationBellTriggerState> {
  static const Duration ringCooldown = Duration(milliseconds: 1200);

  final Set<int> _knownNotificationIds = <int>{};
  final Set<String> _knownRealtimeKeys = <String>{};
  bool _hasBaseline = false;

  DateTime Function() get _clock => ref.read(notificationBellClockProvider);

  @override
  NotificationBellTriggerState build() {
    ref.watch(authenticatedUserIdProvider);
    _knownNotificationIds.clear();
    _knownRealtimeKeys.clear();
    _hasBaseline = false;

    final currentSnapshot = ref.read(notificationControllerProvider).value;
    if (currentSnapshot != null && !currentSnapshot.isListUnavailable) {
      for (final item in currentSnapshot.items) {
        _knownNotificationIds.add(item.id);
      }
      _hasBaseline = true;
    }

    ref.listen<AsyncValue<NotificationState>>(
      notificationControllerProvider,
      _handleNotificationSnapshot,
    );

    return NotificationBellTriggerState(hasBaseline: _hasBaseline);
  }

  void _handleNotificationSnapshot(
    AsyncValue<NotificationState>? previous,
    AsyncValue<NotificationState> next,
  ) {
    final snapshot = next.value;
    if (snapshot == null) return;

    // If the list endpoint failed, we cannot establish or diff notification IDs
    // from this snapshot alone.
    if (snapshot.isListUnavailable) return;

    if (!_hasBaseline) {
      for (final item in snapshot.items) {
        _knownNotificationIds.add(item.id);
      }
      _hasBaseline = true;
      state = state.copyWith(hasBaseline: true);
      return;
    }

    var foundNewUnread = false;
    for (final item in snapshot.items) {
      final isNew = _knownNotificationIds.add(item.id);
      if (isNew && !item.isRead) {
        foundNewUnread = true;
      }
    }

    if (foundNewUnread) {
      _emitRingWithCooldown();
    }
  }

  /// Triggered when a foreground SignalR / FCM push event arrives.
  void onRealtimeNotification(PushNotificationPayload payload) {
    final rawId = payload.notificationId?.trim();
    if (rawId != null && rawId.isNotEmpty) {
      final parsedId = int.tryParse(rawId);
      if (parsedId != null && parsedId > 0) {
        final isNew = _knownNotificationIds.add(parsedId);
        if (!isNew) return;
        _hasBaseline = true;
        state = state.copyWith(hasBaseline: true);
        _emitRingWithCooldown();
        return;
      }
      final isNewKey = _knownRealtimeKeys.add(rawId);
      if (!isNewKey) return;
      _hasBaseline = true;
      state = state.copyWith(hasBaseline: true);
      _emitRingWithCooldown();
      return;
    }

    // Ignore empty sync signals (e.g. SignalR reconnect with empty title/body).
    if (payload.title.trim().isEmpty && payload.body.trim().isEmpty) {
      return;
    }

    _emitRingWithCooldown();
  }

  void consumeRing(int sequence) {
    if (sequence <= state.consumedSequence) return;
    final clamped = sequence > state.ringSequence
        ? state.ringSequence
        : sequence;
    state = state.copyWith(consumedSequence: clamped);
  }

  void resetSession() {
    _knownNotificationIds.clear();
    _knownRealtimeKeys.clear();
    _hasBaseline = false;
    state = const NotificationBellTriggerState();
  }

  void _emitRingWithCooldown() {
    final now = _clock();
    final last = state.lastRingAt;
    if (last != null && now.difference(last) < ringCooldown) {
      return;
    }
    state = state.copyWith(
      ringSequence: state.ringSequence + 1,
      lastRingAt: now,
    );
  }
}

class NotificationState {
  const NotificationState({
    required this.items,
    required this.unreadCount,
    this.actionableCount = 0,
    this.filter = NotificationFilter.all,
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isListUnavailable = false,
    this.isUnreadCountUnavailable = false,
    this.isMutating = false,
  });

  final List<AppNotification> items;
  final int? unreadCount;
  final int actionableCount;
  final NotificationFilter filter;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isListUnavailable;
  final bool isUnreadCountUnavailable;
  final bool isMutating;

  NotificationState copyWith({
    List<AppNotification>? items,
    int? unreadCount,
    int? actionableCount,
    NotificationFilter? filter,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isListUnavailable,
    bool? isUnreadCountUnavailable,
    bool? isMutating,
  }) {
    return NotificationState(
      items: items ?? this.items,
      unreadCount: unreadCount ?? this.unreadCount,
      actionableCount: actionableCount ?? this.actionableCount,
      filter: filter ?? this.filter,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isListUnavailable: isListUnavailable ?? this.isListUnavailable,
      isUnreadCountUnavailable:
          isUnreadCountUnavailable ?? this.isUnreadCountUnavailable,
      isMutating: isMutating ?? this.isMutating,
    );
  }

  NotificationState optimisticRead(int id) {
    return copyWith(
      items: items
          .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
          .toList(growable: false),
      unreadCount: unreadCount == null
          ? null
          : (unreadCount! - 1).clamp(0, 1 << 31),
      isMutating: true,
    );
  }

  NotificationState optimisticUnread(int id) {
    return copyWith(
      items: items
          .map((item) => item.id == id ? item.copyWith(isRead: false) : item)
          .toList(growable: false),
      unreadCount: unreadCount == null ? null : unreadCount! + 1,
      isMutating: true,
    );
  }

  NotificationState allRead() {
    return copyWith(
      items: items
          .map((item) => item.copyWith(isRead: true))
          .toList(growable: false),
      unreadCount: unreadCount == null ? null : 0,
      isMutating: true,
    );
  }

  NotificationState finishMutation() => copyWith(isMutating: false);
}

class _ReadResult<T> {
  const _ReadResult.success(this.data) : error = null;

  const _ReadResult.failure(this.error) : data = null;

  final T? data;
  final Object? error;
}
