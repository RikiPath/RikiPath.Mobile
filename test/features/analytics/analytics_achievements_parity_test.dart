import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/analytics/domain/analytics_repository.dart';
import 'package:rikipath_mobile/features/analytics/domain/learner_analytics.dart';
import 'package:rikipath_mobile/features/analytics/presentation/learner_analytics_screen.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/domain/learning_moment.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

import '../../support/test_auth_session.dart';

class _StubAnalyticsRepository implements AnalyticsRepository {
  const _StubAnalyticsRepository();

  @override
  Future<LearnerAnalytics> loadLearnerAnalytics() async =>
      const LearnerAnalytics(
        streakDays: 7,
        completedLessons: 14,
        totalLessons: 20,
        skills: <SkillBreakdown>[],
        unavailableSections: <AnalyticsSection>{},
      );
}

void main() {
  group('Analytics Learning Moments Achievements parity', () {
    testWidgets(
      'LearnerAnalyticsScreen renders achievements card when apiClientProvider and learnerAchievementsProvider are active',
      (tester) async {
        final dummyDio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionControllerProvider.overrideWith(
                (_) => createTestAuthSession(),
              ),
              analyticsRepositoryProvider.overrideWithValue(
                const _StubAnalyticsRepository(),
              ),
              apiClientProvider.overrideWithValue(
                ApiClient(dummyDio, const ApiErrorMapper()),
              ),
              learnerAchievementsProvider.overrideWith(
                (_) async => const LearnerAchievementsSnapshot(
                  achieved: <LearnerAchievement>[
                    LearnerAchievement(
                      code: 'streak_7',
                      category: 'streak',
                      value: 7,
                    ),
                  ],
                  next: <LearnerAchievement>[
                    LearnerAchievement(
                      code: 'streak_30',
                      category: 'streak',
                      value: 30,
                    ),
                  ],
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              home: const LearnerAnalyticsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final card = find.byKey(
          const ValueKey<String>('analytics_achievements_card'),
        );
        await tester.dragUntilVisible(
          card,
          find.byType(Scrollable).first,
          const Offset(0, -250),
        );
        await tester.pumpAndSettle();

        expect(card, findsOneWidget);
        expect(find.text('Thành tựu & Mục tiêu tiếp theo'), findsOneWidget);
        expect(find.text('Chuỗi 7 ngày học liên tục'), findsOneWidget);
        expect(find.textContaining('Chuỗi 30 ngày kiên trì'), findsOneWidget);
      },
    );

    testWidgets(
      'LearnerAnalyticsScreen degrades safely without throwing when apiClientProvider is un-overridden',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authSessionControllerProvider.overrideWith(
                (_) => createTestAuthSession(),
              ),
              analyticsRepositoryProvider.overrideWithValue(
                const _StubAnalyticsRepository(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('vi'),
              home: const LearnerAnalyticsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('analytics_achievements_card')),
          findsNothing,
        );
      },
    );
  });
}
