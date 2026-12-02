import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/onboarding/application/onboarding_controller.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_controller.dart';
import 'package:rikipath_mobile/features/profile/data/api_user_profile_repository.dart';
import 'package:rikipath_mobile/features/profile/data/user_profile_api_paths.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';

import '../../support/test_auth_session.dart';

void main() {
  test('loadSetupState parses full setup-state contract and setRoadmapMode calls PUT', () async {
    final client = _RecordingSetupApiClient();
    final repo = ApiUserProfileRepository(client);

    final setupState = await repo.loadSetupState();
    expect(client.calls, contains('GET ${UserProfileApiPaths.setupState}'));
    expect(setupState.onboardingCompleted, isTrue);
    expect(setupState.hasConfirmedGoal, isTrue);
    expect(setupState.targetJlptLevelName, 'N3');
    expect(setupState.placementAttemptLimit, 2);
    expect(setupState.placementAttemptsRemaining, 1);
    expect(setupState.activeRoadmapType, 'STANDARD');
    expect(setupState.setupStage, 'READY');
    expect(setupState.roadmapCompletionPercent, 40.0);

    await repo.setRoadmapMode(mode: LearningMode.aiPersonalized);
    expect(client.calls, contains('PUT ${UserProfileApiPaths.roadmapMode}'));
    expect(client.lastData, <String, Object?>{'mode': 'AI_PERSONALIZED'});
  });

  test('learnerSetupStateProvider loads setup state for authenticated user', () async {
    final client = _RecordingSetupApiClient();
    final session = createTestAuthSession();
    final container = ProviderContainer(
      overrides: [
        authSessionControllerProvider.overrideWithValue(session),
        userProfileRepositoryProvider.overrideWithValue(
          ApiUserProfileRepository(client),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(session.dispose);

    final result = await container.read(learnerSetupStateProvider.future);
    expect(result, isNotNull);
    expect(result!.targetJlptLevelName, 'N3');
    expect(result.aiRoadmapEligible, isTrue);
  });

  test('OnboardingController enforces 15..480 custom daily study minutes', () {
    final session = createTestAuthSession();
    final container = ProviderContainer(
      overrides: [authSessionControllerProvider.overrideWithValue(session)],
    );
    addTearDown(container.dispose);
    addTearDown(session.dispose);

    final controller = container.read(onboardingControllerProvider.notifier);
    controller.selectCustomStudyMinutes(14);
    expect(container.read(onboardingControllerProvider).dailyStudyMinutes, isNull);

    controller.selectCustomStudyMinutes(15);
    expect(container.read(onboardingControllerProvider).dailyStudyMinutes, 15);

    controller.selectCustomStudyMinutes(480);
    expect(container.read(onboardingControllerProvider).dailyStudyMinutes, 480);

    controller.selectCustomStudyMinutes(481);
    expect(container.read(onboardingControllerProvider).dailyStudyMinutes, isNull);
  });
}

class _RecordingSetupApiClient extends ApiClient {
  _RecordingSetupApiClient() : super(Dio(), const ApiErrorMapper());

  final List<String> calls = <String>[];
  Object? lastData;

  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('GET $path');
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{
        'statusCode': 200,
        'isSuccess': true,
        'result': <String, Object?>{
          'onboardingCompleted': true,
          'hasConfirmedGoal': true,
          'certificateTypeId': 1,
          'certificateTypeCode': 'JLPT',
          'targetJlptLevelId': 3,
          'targetJlptLevelName': 'N3',
          'startingJlptLevelId': 1,
          'startingJlptLevelName': 'N5',
          'dailyStudyMinutes': 45,
          'hasValidExamDate': true,
          'learningGoalVersion': 2,
          'placementStatus': 'COMPLETED',
          'placementDecision': 'COMPLETED',
          'hasActivePlacementAttempt': false,
          'hasPendingPlacementSubmission': false,
          'hasValidCompletedPlacement': true,
          'latestValidPlacementAttemptId': 77,
          'latestPlacementScorePercent': 78.0,
          'assessedJlptLevelId': 2,
          'assessedJlptLevelName': 'N4',
          'latestPlacementIsComprehensive': false,
          'placementCompatibilityStatus': 'COMPATIBLE',
          'isPlacementExplicitlySkipped': false,
          'placementQuotaInitialized': true,
          'placementAttemptLimit': 2,
          'placementAttemptsStarted': 1,
          'placementAttemptsRemaining': 1,
          'placementCanStart': true,
          'standardRoadmapEligible': true,
          'aiRoadmapEligible': true,
          'hasInitializedRoadmap': true,
          'aiRoadmapState': 'NONE',
          'hasActiveAiRoadmap': false,
          'activeAiRoadmapMatchesGoal': false,
          'hasDraftAiRoadmapPreview': false,
          'activeRoadmapType': 'STANDARD',
          'hasAnyValidRoadmap': true,
          'setupStage': 'READY',
          'nextAction': 'STUDY_ROADMAP',
          'hasValidRoadmapProgress': true,
          'roadmapCompletedLessons': 4,
          'roadmapTotalLessons': 10,
          'roadmapCompletionPercent': 40.0,
        },
      } as T,
    );
  }

  @override
  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    calls.add('PUT $path');
    lastData = data;
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: <String, Object?>{'statusCode': 200, 'isSuccess': true} as T,
    );
  }
}
