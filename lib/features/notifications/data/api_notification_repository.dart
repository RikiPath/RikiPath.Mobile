import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/notifications/data/notification_api_paths.dart';
import 'package:rikipath_mobile/features/notifications/domain/app_notification.dart';
import 'package:rikipath_mobile/features/notifications/domain/legacy_notification_normalizer.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';

class ApiNotificationRepository
    implements NotificationRepository, NotificationV2Repository {
  const ApiNotificationRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<AppNotification>> loadNotifications({
    bool unreadOnly = false,
  }) async {
    final page = await loadPagedNotifications(
      onlyUnread: unreadOnly,
      page: 1,
      pageSize: 20,
    );
    return page.items;
  }

  @override
  Future<NotificationPageResult> loadPagedNotifications({
    bool onlyUnread = false,
    bool onlyActionable = false,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.get<Object?>(
      NotificationApiPaths.list,
      queryParameters: <String, Object?>{
        if (onlyUnread) 'onlyUnread': true,
        if (onlyActionable) 'onlyActionable': true,
        if (page > 1 || onlyActionable || pageSize != 20) 'page': page,
        if (page > 1 || onlyActionable || pageSize != 20) 'pageSize': pageSize,
      }..removeWhere((_, _) => false),
    );
    final body = _unwrap(response.data);
    final rawItems = body is Map ? body['items'] : null;
    if (rawItems is! List) throw _malformedNotifications;
    final notifications = <AppNotification>[];
    for (final item in rawItems) {
      try {
        if (item is! Map<Object?, Object?>) throw _malformedNotifications;
        notifications.add(_notificationFromMap(item));
      } catch (_) {
        // A corrupt record is ignored without inventing an ID for mutations.
      }
    }
    if (rawItems.isNotEmpty && notifications.isEmpty) {
      throw _malformedNotifications;
    }

    final totalCount = body is Map && body['totalCount'] is num
        ? (body['totalCount'] as num).toInt()
        : notifications.length;
    final resolvedPage = body is Map && body['page'] is num
        ? (body['page'] as num).toInt()
        : page;
    final resolvedSize = body is Map && body['pageSize'] is num
        ? (body['pageSize'] as num).toInt()
        : pageSize;
    final totalPages = body is Map && body['totalPages'] is num
        ? (body['totalPages'] as num).toInt()
        : 1;
    final hasMore = resolvedPage < totalPages ||
        (notifications.isNotEmpty &&
            resolvedPage * resolvedSize < totalCount);

    return NotificationPageResult(
      items: List<AppNotification>.unmodifiable(notifications),
      totalCount: totalCount,
      page: resolvedPage,
      pageSize: resolvedSize,
      hasMore: hasMore,
    );
  }

  @override
  Future<int> loadUnreadCount() => _loadIntCount(NotificationApiPaths.unreadCount);

  @override
  Future<int> loadActionableCount() =>
      _loadIntCount(NotificationApiPaths.actionableCount);

  Future<int> _loadIntCount(String path) async {
    final response = await _apiClient.get<Object?>(path);
    final body = _unwrap(response.data);
    final count = switch (body) {
      int value => value,
      num value when value.isFinite && value == value.roundToDouble() =>
        value.toInt(),
      _ => null,
    };
    if (count == null || count < 0) throw _malformedNotifications;
    return count;
  }

  @override
  Future<void> markRead(int notificationId) async {
    await _apiClient.patch<Object?>(
      NotificationApiPaths.markRead(notificationId),
    );
  }

  @override
  Future<void> markUnread(int notificationId) async {
    await _apiClient.patch<Object?>(
      NotificationApiPaths.markUnread(notificationId),
    );
  }

  @override
  Future<void> markAllRead() async {
    await _apiClient.patch<Object?>(NotificationApiPaths.markAllRead);
  }

  AppNotification _notificationFromMap(Map<Object?, Object?> item) {
    final map = item.map((key, value) => MapEntry(key.toString(), value));
    final id = map['id'];
    final title = map['title'];
    final message = map['message'];
    final type = map['type'];
    final isRead = map['isRead'];
    final createdAt = map['createdAt'];
    final parsedDate = createdAt is String
        ? DateTime.tryParse(createdAt)
        : null;
    if (id is! int ||
        id <= 0 ||
        title is! String ||
        message is! String ||
        type is! String ||
        isRead is! bool ||
        parsedDate == null) {
      throw _malformedNotifications;
    }
    return AppNotification(
      id: id,
      title: normalizeLegacyNotificationText(title),
      message: normalizeLegacyNotificationText(message),
      type: type,
      isRead: isRead,
      createdAt: parsedDate,
      linkUrl: map['linkUrl'] is String ? map['linkUrl'] as String : null,
      semanticCategory: map['semanticCategory']?.toString() ?? 'info',
      actionRequired: map['actionRequired'] == true,
      actionStatus: map['actionStatus']?.toString(),
      entityType: map['entityType']?.toString(),
      entityId: (map['entityId'] as num?)?.toInt(),
      entityStatus: map['entityStatus']?.toString(),
      entityStatusLabel: map['entityStatusLabel']?.toString(),
      entityExists: map['entityExists'] as bool?,
    );
  }

  Object? _unwrap(Object? body) {
    if (body is Map && body.containsKey('result')) return body['result'];
    return body;
  }
}

const UnknownError _malformedNotifications = UnknownError(
  message: 'The notifications response did not match the API contract.',
);
