import 'package:dio/dio.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/features/profile/data/user_profile_api_paths.dart';
import 'package:rikipath_mobile/features/profile/data/user_profile_dtos.dart';
import 'package:rikipath_mobile/features/profile/data/user_profile_mapper.dart';
import 'package:rikipath_mobile/features/profile/domain/learner_setup_state.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';

class ApiUserProfileRepository
    implements
        UserProfileRepository,
        TargetExamDateProfileRepository,
        ClearTargetExamDateProfileRepository,
        StudyLevelProfileRepository,
        AtomicLearningGoalProfileRepository,
        LearnerSetupStateRepository {
  const ApiUserProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserProfile> loadProfile() async {
    final response = await _apiClient.get<Object?>(UserProfileApiPaths.me);
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> updateProfile({required String fullName}) async {
    final request = UpdateProfileRequestDto(fullName: fullName);
    final response = await _apiClient.put<Object?>(
      UserProfileApiPaths.me,
      data: request.toJson(),
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> uploadAvatar(ProfileAvatarUpload upload) async {
    final formData = FormData.fromMap(<String, Object?>{
      'avatarFile': MultipartFile.fromBytes(
        upload.bytes,
        filename: upload.fileName,
        contentType: DioMediaType.parse(upload.contentType),
      ),
    });
    final response = await _apiClient.post<Object?>(
      UserProfileApiPaths.avatar,
      data: formData,
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> setJlptGoal({
    required int targetJlptLevelId,
    required int dailyStudyMinutes,
  }) async {
    final request = SetJlptGoalRequestDto(
      targetJlptLevelId: targetJlptLevelId,
      dailyStudyMinutes: dailyStudyMinutes,
    );
    final response = await _apiClient.post<Object?>(
      UserProfileApiPaths.jlptGoal,
      data: request.toJson(),
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> setJlptGoalWithExamDate({
    required int targetJlptLevelId,
    required int dailyStudyMinutes,
    required DateTime targetExamDate,
  }) async {
    final request = SetJlptGoalRequestDto(
      targetJlptLevelId: targetJlptLevelId,
      dailyStudyMinutes: dailyStudyMinutes,
      targetExamDate: targetExamDate,
    );
    final response = await _apiClient.post<Object?>(
      UserProfileApiPaths.jlptGoal,
      data: request.toJson(),
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> clearJlptGoalExamDate({
    required int targetJlptLevelId,
    required int dailyStudyMinutes,
  }) async {
    final request = SetJlptGoalRequestDto(
      targetJlptLevelId: targetJlptLevelId,
      dailyStudyMinutes: dailyStudyMinutes,
      clearTargetExamDate: true,
    );
    final response = await _apiClient.post<Object?>(
      UserProfileApiPaths.jlptGoal,
      data: request.toJson(),
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> switchStudyLevel({
    required int currentStudyLevelId,
  }) async {
    final response = await _apiClient.put<Object?>(
      UserProfileApiPaths.studyLevel,
      data: <String, Object?>{
        'currentStudyLevelId': currentStudyLevelId,
        'confirmed': true,
      },
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> saveLearningGoal({
    required int currentStudyLevelId,
    required int targetJlptLevelId,
    required int dailyStudyMinutes,
    required DateTime? targetExamDate,
    required int? certifiedJlptLevelId,
    required int expectedVersion,
  }) async {
    final request = SetLearningGoalRequestDto(
      currentStudyLevelId: currentStudyLevelId,
      targetJlptLevelId: targetJlptLevelId,
      dailyStudyMinutes: dailyStudyMinutes,
      targetExamDate: targetExamDate,
      certifiedJlptLevelId: certifiedJlptLevelId,
      expectedVersion: expectedVersion,
    );
    final response = await _apiClient.put<Object?>(
      UserProfileApiPaths.learningGoal,
      data: request.toJson(),
    );
    return _readProfile(response.data);
  }

  @override
  Future<UserProfile> updateNotificationSettings({
    required bool emailNotificationsEnabled,
    required bool systemNotificationsEnabled,
  }) async {
    final request = UpdateNotificationSettingsRequestDto(
      emailNotificationsEnabled: emailNotificationsEnabled,
      systemNotificationsEnabled: systemNotificationsEnabled,
    );
    final response = await _apiClient.put<Object?>(
      UserProfileApiPaths.notificationSettings,
      data: request.toJson(),
    );
    return _readProfile(response.data);
  }

  @override
  Future<LearnerSetupState> loadSetupState() async {
    final response = await _apiClient.get<Object?>(
      UserProfileApiPaths.setupState,
    );
    try {
      return readLearnerSetupStateEnvelope(response.data);
    } on FormatException {
      throw const UnknownError(
        message: 'The learner setup state response did not match the API contract.',
      );
    }
  }

  @override
  Future<void> setRoadmapMode({required LearningMode mode}) async {
    await _apiClient.put<Object?>(
      UserProfileApiPaths.roadmapMode,
      data: <String, Object?>{
        'mode': mode == LearningMode.aiPersonalized
            ? 'AI_PERSONALIZED'
            : 'STANDARD',
      },
    );
  }

  UserProfile _readProfile(Object? body) {
    try {
      return UserProfileMapper.fromRemote(UserProfileDto.fromEnvelope(body));
    } on FormatException {
      throw const UnknownError(
        message: 'The user profile response did not match the API contract.',
      );
    }
  }
}
