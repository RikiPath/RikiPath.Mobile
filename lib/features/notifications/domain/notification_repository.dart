import 'package:flutter/foundation.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';

enum NotificationFilter { all, unread, actionable }

@immutable
class NotificationPageResult {
  const NotificationPageResult({
    this.items = const <AppNotification>[],
    this.totalCount = 0,
    this.page = 1,
    this.pageSize = 20,
    this.hasMore = false,
  });

  final List<AppNotification> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;
}

abstract interface class NotificationRepository {
  Future<List<AppNotification>> loadNotifications({bool unreadOnly = false});

  Future<int> loadUnreadCount();

  Future<void> markRead(int notificationId);

  Future<void> markAllRead();
}

/// Sibling V2 capability interface implemented by [ApiNotificationRepository].
abstract interface class NotificationV2Repository {
  Future<NotificationPageResult> loadPagedNotifications({
    bool onlyUnread = false,
    bool onlyActionable = false,
    int page = 1,
    int pageSize = 20,
  });

  Future<int> loadActionableCount();

  Future<void> markUnread(int notificationId);
}
