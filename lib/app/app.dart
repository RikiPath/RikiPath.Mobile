import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/app/router/app_router.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/storage/session_reset_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_toast_host.dart';
import 'package:rikipath_mobile/features/analytics/application/analytics_controller.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/cohorts/application/cohort_controller.dart';
import 'package:rikipath_mobile/features/home/application/home_controller.dart';
import 'package:rikipath_mobile/features/home/application/learning_moments_controller.dart';
import 'package:rikipath_mobile/features/home/application/sidebar_counters_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learner_journey_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_controller.dart';
import 'package:rikipath_mobile/features/learning/application/learning_path_controller.dart';
import 'package:rikipath_mobile/features/learning/application/standard_roadmap_controller.dart';
import 'package:rikipath_mobile/features/mock_test/application/mock_test_library_controller.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_controller.dart';
import 'package:rikipath_mobile/features/notebook/application/notebook_v3_controller.dart';
import 'package:rikipath_mobile/features/notifications/application/notification_controller.dart';
import 'package:rikipath_mobile/features/notifications/application/push_notification_service.dart';
import 'package:rikipath_mobile/features/notifications/domain/legacy_notification_normalizer.dart';
import 'package:rikipath_mobile/features/notifications/domain/push_notification_payload.dart';
import 'package:rikipath_mobile/features/onboarding/application/learner_startup_controller.dart';
import 'package:rikipath_mobile/features/placement_test/application/placement_test_controller.dart';
import 'package:rikipath_mobile/features/practice/application/daily_review_controller.dart';
import 'package:rikipath_mobile/features/practice/application/srs_v2_controller.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/subscriptions/application/subscription_controller.dart';

class RikiPathApp extends ConsumerStatefulWidget {
  const RikiPathApp({super.key});

  @override
  ConsumerState<RikiPathApp> createState() => _RikiPathAppState();
}

class _RikiPathAppState extends ConsumerState<RikiPathApp>
    with WidgetsBindingObserver {
  int? _bootstrappedPushUserId;
  DateTime? _lastForegroundSyncAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (ref.read(authenticatedUserIdProvider) == null) return;
    final now = DateTime.now();
    if (_lastForegroundSyncAt != null &&
        now.difference(_lastForegroundSyncAt!) < const Duration(seconds: 10)) {
      return;
    }
    _lastForegroundSyncAt = now;
    _refreshCrossDeviceState();
  }

  void _refreshCrossDeviceState() {
    ref.invalidate(userProfileControllerProvider);
    ref.invalidate(learnerSetupStateProvider);
    ref.invalidate(standardRoadmapProvider);
    ref.invalidate(activeLearningPathProvider);
    ref.invalidate(learningPathControllerProvider);
    ref.invalidate(studyAccessProvider);
    ref.invalidate(srsV2ControllerProvider);
    ref.invalidate(dailyReviewControllerProvider);
    ref.invalidate(sidebarCountersProvider);
    ref.invalidate(homeControllerProvider);
    ref.invalidate(pendingLearningMomentsProvider);
  }

  void _invalidateUserScopedProviders() {
    ref.invalidate(userProfileControllerProvider);
    ref.invalidate(learnerSetupStateProvider);
    ref.invalidate(learnerStartupDestinationProvider);
    ref.invalidate(homeControllerProvider);
    ref.invalidate(sidebarCountersProvider);
    ref.invalidate(pendingLearningMomentsProvider);
    ref.invalidate(learnerAchievementsProvider);
    ref.invalidate(learnerJourneyControllerProvider);
    ref.invalidate(learningControllerProvider);
    ref.invalidate(learningPathControllerProvider);
    ref.invalidate(activeLearningPathProvider);
    ref.invalidate(standardRoadmapProvider);
    ref.invalidate(dailyReviewControllerProvider);
    ref.invalidate(srsV2ControllerProvider);
    ref.invalidate(notebookControllerProvider);
    ref.invalidate(notebookV3ControllerProvider);
    ref.invalidate(learnerAnalyticsControllerProvider);
    ref.invalidate(learnerSkillMonthlyProvider);
    ref.invalidate(learnerStudyHistoryProvider);
    ref.invalidate(learnerMyCoursesProvider);
    ref.invalidate(learnerTransferRequestsProvider);
    ref.invalidate(learnerComplaintsProvider);
    ref.invalidate(notificationControllerProvider);
    ref.invalidate(studyAccessProvider);
    ref.invalidate(placementTestControllerProvider);
    ref.invalidate(placementTestStatusProvider);
    ref.invalidate(mockTestLibraryProvider);
    ref.invalidate(mockTestLibraryHistoryProvider);
    ref.invalidate(mockTestWrongQuestionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeControllerProvider);

    final authenticatedUserId = ref.watch(authenticatedUserIdProvider);

    void onForegroundNotification(PushNotificationPayload payload) {
      ref
          .read(notificationBellTriggerProvider.notifier)
          .onRealtimeNotification(payload);
      if (payload.title.isNotEmpty || payload.body.isNotEmpty) {
        final normalizedTitle = normalizeLegacyNotificationText(payload.title);
        final normalizedBody = normalizeLegacyNotificationText(payload.body);
        ref
            .read(rikiToastServiceProvider.notifier)
            .info(
              title: normalizedTitle.isNotEmpty
                  ? normalizedTitle
                  : 'Thông báo mới',
              description: normalizedBody,
            );
      }
      ref.invalidate(notificationControllerProvider);
      ref.invalidate(sidebarCountersProvider);
      ref.invalidate(pendingLearningMomentsProvider);
      ref.invalidate(learnerMyCoursesProvider);
      ref.invalidate(learnerTransferRequestsProvider);
      ref.invalidate(learnerComplaintsProvider);
    }

    ref.listen<int?>(authenticatedUserIdProvider, (previous, next) {
      if (previous != next) {
        ref.read(rikiToastServiceProvider.notifier).clear();
        if (previous != null) {
          unawaited(ref.read(sessionResetServiceProvider).clearAllCaches());
        }
        _invalidateUserScopedProviders();
      }
      if (next != null) {
        ref
            .read(pushNotificationServiceProvider)
            .connectForegroundNotifications(
              onNotification: onForegroundNotification,
            );
        ref
            .read(pushNotificationServiceProvider)
            .initializeFirebaseMessaging(
              router: router,
              onForegroundNotification: onForegroundNotification,
            );
      } else {
        ref
            .read(pushNotificationServiceProvider)
            .disconnectForegroundNotifications();
      }
    });

    if (authenticatedUserId == null) {
      _bootstrappedPushUserId = null;
    } else if (_bootstrappedPushUserId != authenticatedUserId) {
      _bootstrappedPushUserId = authenticatedUserId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(pushNotificationServiceProvider)
            .connectForegroundNotifications(
              onNotification: onForegroundNotification,
            );
        ref
            .read(pushNotificationServiceProvider)
            .initializeFirebaseMessaging(
              router: router,
              onForegroundNotification: onForegroundNotification,
            );
      });
    }

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedAppLocales,
      routerConfig: router,
      builder: (context, child) =>
          RikiToastHost(child: child ?? const SizedBox.shrink()),
    );
  }
}
