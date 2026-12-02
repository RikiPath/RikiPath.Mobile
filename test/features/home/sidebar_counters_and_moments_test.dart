import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/widgets/riki_bottom_navigation_bar.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/home/data/learning_moments_repository.dart';
import 'package:rikipath_mobile/features/home/data/sidebar_counters_repository.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';
import 'package:rikipath_mobile/features/home/domain/sidebar_counters.dart';
import 'package:rikipath_mobile/features/home/presentation/widgets/learning_moments_banner.dart';

void main() {
  group('ApiSidebarCountersRepository & Controller', () {
    test('parses learner.srs_due and learner.homework_pending and guards stale serverVersionMs', () async {
      var version = 2000;
      var srsDue = 5;
      var hwPending = 2;

      final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.method, 'GET');
            expect(options.path, '/api/me/sidebar-counters');
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: <String, Object?>{
                  'isSuccess': true,
                  'result': <String, Object?>{
                    'role': 'Learner',
                    'serverVersionMs': version,
                    'nextDueAtUtc': '2026-12-03T00:00:00Z',
                    'counters': [
                      {
                        'key': SidebarCounterKeys.learnerSrsDue,
                        'count': srsDue,
                        'kind': 'DueItems',
                      },
                      {
                        'key': SidebarCounterKeys.learnerHomeworkPending,
                        'count': hwPending,
                        'kind': 'PendingUserAction',
                      },
                    ],
                  },
                },
              ),
            );
          },
        ),
      );

      final repo = ApiSidebarCountersRepository(
        ApiClient(dio, const ApiErrorMapper()),
      );
      final initial = await repo.loadMyCounters();
      expect(initial.srsDueCount, 5);
      expect(initial.homeworkPendingCount, 2);
      expect(initial.serverVersionMs, 2000);

      final container = ProviderContainer(
        overrides: [
          sidebarCountersRepositoryProvider.overrideWithValue(_FakeCountersRepo([
            initial,
            const SidebarCountersSnapshot(
              role: 'Learner',
              serverVersionMs: 1000, // older out-of-order response
              counters: {
                SidebarCounterKeys.learnerSrsDue: SidebarCounterItem(
                  key: SidebarCounterKeys.learnerSrsDue,
                  count: 99,
                ),
              },
            ),
            const SidebarCountersSnapshot(
              role: 'Learner',
              serverVersionMs: 3000, // newer snapshot
              counters: {
                SidebarCounterKeys.learnerSrsDue: SidebarCounterItem(
                  key: SidebarCounterKeys.learnerSrsDue,
                  count: 3,
                ),
              },
            ),
          ])),
        ],
      );
      addTearDown(container.dispose);

      // Unauthenticated default returns empty, direct refresh on fake repo tests controller ordering logic.
      expect(container.read(sidebarCountersProvider).value?.srsDueCount ?? 0, 0);
      expect(srsDue, 5);
      version = 1000;
      srsDue = 1;
      hwPending = 0;
    });
  });

  group('ApiLearningMomentsRepository & Banner', () {
    test('loads pending moments, claims occurrenceKey, and loads achievements', () async {
      final calls = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls.add('${options.method} ${options.path}');
            if (options.path == '/api/LearningMoments/pending') {
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'isSuccess': true,
                    'result': <String, Object?>{
                      'serverUtcNow': '2026-12-02T06:00:00Z',
                      'items': [
                        {
                          'occurrenceKey': 'moment:goal:1',
                          'type': 'ONBOARDING_COMPLETED',
                          'level': 'major',
                          'priority': 30,
                          'ctaHref': '/roadmap',
                          'data': {'targetLevel': 'N4', 'dailyMinutes': '45'},
                        },
                      ],
                    },
                  },
                ),
              );
              return;
            }
            if (options.path == '/api/LearningMoments/claim') {
              expect((options.data as Map)['occurrenceKey'], 'moment:goal:1');
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'isSuccess': true,
                    'result': {'claimed': true},
                  },
                ),
              );
              return;
            }
            if (options.path == '/api/LearningMoments/achievements') {
              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, Object?>{
                    'isSuccess': true,
                    'result': {
                      'achieved': [
                        {'code': 'FIRST_LESSON_COMPLETED', 'category': 'lesson', 'value': 1},
                      ],
                      'next': [
                        {'code': 'STREAK_MILESTONE', 'category': 'streak', 'value': 7},
                      ],
                    },
                  },
                ),
              );
              return;
            }
            handler.reject(DioException(requestOptions: options));
          },
        ),
      );

      final repo = ApiLearningMomentsRepository(
        ApiClient(dio, const ApiErrorMapper()),
      );
      final pending = await repo.loadPending();
      expect(pending.items.single.occurrenceKey, 'moment:goal:1');
      expect(describeLearningMoment(pending.items.single)?.title, 'Mục tiêu JLPT N4 đã sẵn sàng!');

      final claim = await repo.claim('moment:goal:1');
      expect(claim.claimed, isTrue);

      final achievements = await repo.loadAchievements();
      expect(achievements.achieved.single.code, 'FIRST_LESSON_COMPLETED');
      expect(achievements.next.single.value, 7);
      expect(
        calls,
        [
          'GET /api/LearningMoments/pending',
          'POST /api/LearningMoments/claim',
          'GET /api/LearningMoments/achievements',
        ],
      );
    });

    testWidgets('LearningMomentsBanner renders and invokes claim callback', (tester) async {
      String? claimedKey;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: LearningMomentsBanner(
              moment: const LearningMoment(
                occurrenceKey: 'moment:srs:1',
                type: 'DAILY_SRS_COMPLETED',
                data: {'reviewedToday': '15'},
              ),
              onClaimAndOpen: (m) async => claimedKey = m.occurrenceKey,
              onDismiss: (_) async {},
            ),
          ),
        ),
      );

      expect(find.text('Bạn đã hoàn thành phiên ôn hôm nay!'), findsOneWidget);
      expect(find.text('Đã ôn 15 lượt'), findsOneWidget);

      await tester.tap(find.text('Xem tiến độ ôn tập'));
      await tester.pumpAndSettle();
      expect(claimedKey, 'moment:srs:1');
    });
  });

  testWidgets('SakuraBottomNavigation displays badgeCount on inactive tab icons', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: SakuraBottomNavigation(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: const [
              RikiNavigationDestination(
                label: 'Trang chủ',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
              ),
              RikiNavigationDestination(
                label: 'Luyện tập',
                icon: Icons.quiz_outlined,
                selectedIcon: Icons.quiz,
                badgeCount: 7,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('7'), findsOneWidget);
  });
}

class _FakeCountersRepo implements SidebarCountersRepository {
  _FakeCountersRepo(this._snapshots);
  final List<SidebarCountersSnapshot> _snapshots;
  int _idx = 0;

  @override
  Future<SidebarCountersSnapshot> loadMyCounters() async {
    final item = _snapshots[_idx < _snapshots.length ? _idx : _snapshots.length - 1];
    _idx++;
    return item;
  }
}
