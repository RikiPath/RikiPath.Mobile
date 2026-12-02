import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/notifications/application/push_notification_service.dart';
import 'package:rikipath_mobile/features/notifications/data/api_notification_repository.dart';
import 'package:rikipath_mobile/features/notifications/data/notification_api_paths.dart';
import 'package:rikipath_mobile/features/notifications/domain/notification_repository.dart';
import 'package:rikipath_mobile/features/notifications/domain/push_notification_payload.dart';
import 'package:rikipath_mobile/features/notifications/presentation/notifications_screen.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_auth_session.dart';

class _NotifApiCall {
  const _NotifApiCall(this.method, this.path, this.queryParameters);
  final String method;
  final String path;
  final Map<String, dynamic>? queryParameters;
}

class _RecordingNotificationApiClient extends ApiClient {
  _RecordingNotificationApiClient() : super(Dio(), const ApiErrorMapper());

  final List<_NotifApiCall> calls = <_NotifApiCall>[];

  Response<T> _ok<T>(String path, Object? result) => Response<T>(
    requestOptions: RequestOptions(path: path),
    statusCode: 200,
    data: <String, Object?>{'isSuccess': true, 'statusCode': 200, 'result': result}
        as T,
  );

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_NotifApiCall('GET', path, queryParameters));
    if (path == NotificationApiPaths.unreadCount) {
      return _ok(path, 2);
    }
    if (path == NotificationApiPaths.actionableCount) {
      return _ok(path, 1);
    }
    if (path == NotificationApiPaths.list) {
      final page = (queryParameters?['page'] as num?)?.toInt() ?? 1;
      final onlyUnread = queryParameters?['onlyUnread'] == true;
      final onlyActionable = queryParameters?['onlyActionable'] == true;
      if (page == 2) {
        return _ok(path, <String, Object?>{
          'items': <Object?>[
            <String, Object?>{
              'id': 103,
              'title': 'Trang 2 thông báo',
              'message': 'Thông báo cũ hơn đã đọc',
              'type': 'General',
              'isRead': true,
              'createdAt': '2026-11-18T08:00:00Z',
              'semanticCategory': 'achievement',
              'actionRequired': false,
            },
          ],
          'totalCount': 3,
          'page': 2,
          'pageSize': 20,
          'totalPages': 2,
        });
      }
      final allItems = <Map<String, Object?>>[
        <String, Object?>{
          'id': 101,
          'title': 'BTVN sắp đến hạn',
          'message': 'Nộp bài Kanji N3 trước 21:00',
          'type': 'HomeworkAssigned',
          'isRead': false,
          'createdAt': '2026-11-20T09:00:00Z',
          'linkUrl': '/homework?cohortId=10',
          'semanticCategory': 'warning',
          'actionRequired': true,
          'actionStatus': 'pending',
          'entityType': 'Homework',
          'entityId': 91,
          'entityStatus': 'Assigned',
          'entityStatusLabel': 'Cần nộp',
          'entityExists': true,
        },
        <String, Object?>{
          'id': 102,
          'title': 'Hoàn tất thanh toán',
          'message': 'Gói Tự học AI đã kích hoạt',
          'type': 'SubscriptionPaid',
          'isRead': true,
          'createdAt': '2026-11-19T10:00:00Z',
          'linkUrl': '/subscriptions',
          'semanticCategory': 'success',
          'actionRequired': false,
        },
      ];
      final filtered = allItems
          .where((item) {
            if (onlyUnread && item['isRead'] == true) return false;
            if (onlyActionable && item['actionRequired'] != true) return false;
            return true;
          })
          .toList(growable: false);
      return _ok(path, <String, Object?>{
        'items': filtered,
        'totalCount': onlyUnread || onlyActionable ? filtered.length : 3,
        'page': 1,
        'pageSize': 20,
        'totalPages': onlyUnread || onlyActionable ? 1 : 2,
      });
    }
    throw UnimplementedError('Unexpected GET $path');
  }

  @override
  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add(_NotifApiCall('PATCH', path, queryParameters));
    return _ok(path, true);
  }
}

class _CountingSidebarRepo implements SidebarCountersRepository {
  int calls = 0;

  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async {
    calls += 1;
    return const SidebarCountersSnapshot();
  }
}

void main() {
  group('Notifications V2 API, Controller, UI & DeepLink parity', () {
    test(
      'ApiNotificationRepository implements NotificationV2Repository paged queries, actionable-count, and markUnread',
      () async {
        final client = _RecordingNotificationApiClient();
        final repo = ApiNotificationRepository(client);

        final page1 = await repo.loadPagedNotifications(
          onlyUnread: false,
          onlyActionable: false,
          page: 1,
          pageSize: 20,
        );
        expect(page1.hasMore, isTrue);
        expect(page1.items, hasLength(2));
        final first = page1.items.first;
        expect(first.semanticCategory, 'warning');
        expect(first.actionRequired, isTrue);
        expect(first.actionStatus, 'pending');
        expect(first.isActionPending, isTrue);
        expect(first.entityType, 'Homework');
        expect(first.entityId, 91);

        final filteredPage = await repo.loadPagedNotifications(
          onlyUnread: true,
          onlyActionable: true,
          page: 2,
          pageSize: 10,
        );
        final filteredCall = client.calls.last;
        expect(filteredCall.path, NotificationApiPaths.list);
        expect(filteredCall.queryParameters?['onlyUnread'], isTrue);
        expect(filteredCall.queryParameters?['onlyActionable'], isTrue);
        expect(filteredCall.queryParameters?['page'], 2);
        expect(filteredCall.queryParameters?['pageSize'], 10);
        expect(filteredPage.hasMore, isFalse);

        final actionable = await repo.loadActionableCount();
        expect(actionable, 1);
        expect(client.calls.last.path, NotificationApiPaths.actionableCount);

        await repo.markUnread(102);
        expect(client.calls.last.method, 'PATCH');
        expect(client.calls.last.path, NotificationApiPaths.markUnread(102));
      },
    );

    test(
      'NotificationController supports filters, loadMore, markUnread, and invalidates sidebarCountersProvider',
      () async {
        final client = _RecordingNotificationApiClient();
        final sidebarRepo = _CountingSidebarRepo();
        final container = ProviderContainer(
          overrides: [
            authSessionControllerProvider.overrideWith(
              (_) => createTestAuthSession(),
            ),
            apiClientProvider.overrideWithValue(client),
            sidebarCountersRepositoryProvider.overrideWithValue(sidebarRepo),
          ],
        );
        addTearDown(container.dispose);

        final sub = container.listen(sidebarCountersProvider, (_, _) {});
        addTearDown(sub.close);
        await container.read(sidebarCountersProvider.future);
        final baselineSidebarCalls = sidebarRepo.calls;

        final initial = await container.read(notificationControllerProvider.future);
        expect(initial.items, hasLength(2));
        expect(initial.hasMore, isTrue);
        expect(initial.actionableCount, 1);

        final notifier = container.read(notificationControllerProvider.notifier);
        await notifier.loadMore();
        final afterMore = container.read(notificationControllerProvider).requireValue;
        expect(afterMore.items, hasLength(3));
        expect(afterMore.items.last.id, 103);

        await notifier.markUnread(afterMore.items[1]);
        await container.read(sidebarCountersProvider.future);
        expect(sidebarRepo.calls, greaterThan(baselineSidebarCalls));

        await notifier.setFilter(NotificationFilter.actionable);
        final actionableOnly =
            container.read(notificationControllerProvider).requireValue;
        expect(actionableOnly.filter, NotificationFilter.actionable);
        expect(actionableOnly.items, hasLength(1));
        expect(actionableOnly.items.single.id, 101);
      },
    );

    testWidgets(
      'NotificationsScreen renders V2 filters, Cần xử lý badge, read/unread toggle, and Tải thêm button',
      (tester) async {
        final client = _RecordingNotificationApiClient();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionControllerProvider.overrideWith(
                (_) => createTestAuthSession(),
              ),
              apiClientProvider.overrideWithValue(client),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              home: const NotificationsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('notif_filter_all')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notif_filter_unread')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notif_filter_actionable')),
          findsOneWidget,
        );
        expect(find.text('Cần xử lý'), findsWidgets);
        expect(
          find.byKey(const ValueKey<String>('notification_toggle_read_101')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('notification_toggle_read_102')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('notifications_load_more_btn')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Trang 2 thông báo'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('notification_toggle_read_101')),
        );
        await tester.pumpAndSettle();
        expect(
          client.calls.any(
            (c) =>
                c.method == 'PATCH' &&
                c.path == NotificationApiPaths.markRead(101),
          ),
          isTrue,
        );

        await tester.tap(
          find.byKey(const ValueKey<String>('notif_filter_unread')),
        );
        await tester.pumpAndSettle();
        expect(
          client.calls.any(
            (c) =>
                c.path == NotificationApiPaths.list &&
                c.queryParameters?['onlyUnread'] == true,
          ),
          isTrue,
        );
      },
    );

    test(
      'PushNotificationService.resolveDeepLink covers Learner routes and blocks Mentor/Admin/Author paths',
      () {
        final service = PushNotificationService(
          apiClient: _RecordingNotificationApiClient(),
        );
        String resolve(String url) => service.resolveDeepLink(
          PushNotificationPayload.fromMap(<String, Object?>{
            'data': <String, Object?>{'linkUrl': url},
          }),
          role: 'Learner',
        );

        expect(resolve('/my-courses/55'), AppRoutes.learnerCohortDetail(55));
        expect(resolve('/cohorts'), AppRoutes.learnerCohorts);
        expect(resolve('/homework'), AppRoutes.homework);
        expect(
          resolve('/homework?cohortId=10'),
          AppRoutes.learnerCohortDetail(10),
        );
        expect(resolve('/daily-srs'), AppRoutes.dailyReview);
        expect(resolve('/practice-sets'), AppRoutes.practiceSets);
        expect(resolve('/mock-test'), AppRoutes.mockTestLibrary);
        expect(resolve('/notebook'), AppRoutes.notebook);
        expect(resolve('/subscriptions'), AppRoutes.profileSubscriptions);
        expect(resolve('/analytics'), AppRoutes.analytics);
        expect(resolve('/calendar'), AppRoutes.calendar);
        expect(resolve('/placement'), AppRoutes.placementTest);
        expect(resolve('/roadmap'), AppRoutes.learnRoadmap);
        expect(resolve('/profile'), AppRoutes.profile);

        expect(resolve('/mentor/dashboard'), AppRoutes.home);
        expect(resolve('/admin/users'), AppRoutes.home);
        expect(resolve('/content-author/decks'), AppRoutes.home);
        expect(resolve('/author/review'), AppRoutes.home);
      },
    );
  });
}
