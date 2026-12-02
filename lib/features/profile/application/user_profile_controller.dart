import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/profile/application/user_profile_error_message.dart';
import 'package:rikipath_mobile/features/profile/data/api_user_profile_repository.dart';
import 'package:rikipath_mobile/features/profile/domain/learner_setup_state.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile.dart';
import 'package:rikipath_mobile/features/profile/domain/user_profile_repository.dart';

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return ApiUserProfileRepository(ref.watch(apiClientProvider));
});

final learnerSetupStateProvider =
    FutureProvider.autoDispose<LearnerSetupState?>((ref) async {
      final session = ref.watch(authSessionControllerProvider);
      if (session.value != AuthSessionState.authenticated ||
          session.currentUserId == null) {
        return null;
      }
      final repository = ref.watch(userProfileRepositoryProvider);
      if (repository is! LearnerSetupStateRepository) {
        return null;
      }
      return (repository as LearnerSetupStateRepository).loadSetupState();
    });

final userProfileControllerProvider =
    AsyncNotifierProvider.autoDispose<UserProfileController, UserProfileState>(
      UserProfileController.new,
      retry: (_, _) => null,
    );

class UserProfileController extends AsyncNotifier<UserProfileState> {
  UserProfileRepository get _repository =>
      ref.read(userProfileRepositoryProvider);

  @override
  Future<UserProfileState> build() async {
    final session = ref.watch(authSessionControllerProvider);
    final initialUserId = session.currentUserId;
    void handleIdentityChange() {
      if (session.currentUserId != initialUserId) {
        ref.invalidateSelf();
      }
    }

    session.addListener(handleIdentityChange);
    ref.onDispose(() => session.removeListener(handleIdentityChange));

    try {
      final profile = await ref
          .watch(userProfileRepositoryProvider)
          .loadProfile();
      return UserProfileState(profile: profile);
    } catch (error) {
      await _signOutExpiredSession(error);
      rethrow;
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading<UserProfileState>();
    state = await AsyncValue.guard(() async {
      try {
        final profile = await _repository.loadProfile();
        return UserProfileState(profile: profile);
      } catch (error) {
        await _signOutExpiredSession(error);
        rethrow;
      }
    });
  }

  Future<bool> updateName({required String fullName}) {
    return _mutate(
      flag: ProfileMutation.profile,
      request: () => _repository.updateProfile(fullName: fullName.trim()),
    );
  }

  Future<bool> uploadAvatar(ProfileAvatarUpload upload) {
    return _mutate(
      flag: ProfileMutation.avatar,
      request: () => _repository.uploadAvatar(upload),
    );
  }

  Future<bool> setJlptGoal({
    required int targetJlptLevelId,
    required int dailyStudyMinutes,
    DateTime? targetExamDate,
    bool clearTargetExamDate = false,
  }) {
    return _mutate(
      flag: ProfileMutation.jlptGoal,
      request: () {
        final repository = _repository;
        if (clearTargetExamDate) {
          if (repository is! ClearTargetExamDateProfileRepository) {
            throw UnsupportedError('Target exam date cannot be cleared.');
          }
          return (repository as ClearTargetExamDateProfileRepository)
              .clearJlptGoalExamDate(
                targetJlptLevelId: targetJlptLevelId,
                dailyStudyMinutes: dailyStudyMinutes,
              );
        }
        if (targetExamDate != null &&
            repository is TargetExamDateProfileRepository) {
          return (repository as TargetExamDateProfileRepository)
              .setJlptGoalWithExamDate(
                targetJlptLevelId: targetJlptLevelId,
                dailyStudyMinutes: dailyStudyMinutes,
                targetExamDate: targetExamDate,
              );
        }
        return repository.setJlptGoal(
          targetJlptLevelId: targetJlptLevelId,
          dailyStudyMinutes: dailyStudyMinutes,
        );
      },
    );
  }

  Future<bool> updateNotificationSettings({
    required bool emailNotificationsEnabled,
    required bool systemNotificationsEnabled,
  }) {
    return _mutate(
      flag: ProfileMutation.notifications,
      request: () => _repository.updateNotificationSettings(
        emailNotificationsEnabled: emailNotificationsEnabled,
        systemNotificationsEnabled: systemNotificationsEnabled,
      ),
    );
  }

  void clearMutationError() {
    final current = state.value;
    if (current == null || current.mutationError == null) return;
    state = AsyncData(current.copyWith(clearMutationError: true));
  }

  Future<bool> _mutate({
    required ProfileMutation flag,
    required Future<UserProfile> Function() request,
  }) async {
    final current = state.value;
    if (current == null || current.activeMutation != null) return false;

    state = AsyncData(
      current.copyWith(activeMutation: flag, clearMutationError: true),
    );
    try {
      final profile = await request();
      state = AsyncData(UserProfileState(profile: profile));
      ref.invalidate(learnerSetupStateProvider);
      final l10n = ref.read(appLocalizationsProvider);
      ref
          .read(rikiToastServiceProvider.notifier)
          .success(
            title: switch (flag) {
              ProfileMutation.profile => l10n.toastProfileUpdateSuccessTitle,
              ProfileMutation.avatar => l10n.toastAvatarUploadSuccessTitle,
              ProfileMutation.jlptGoal => l10n.toastJlptGoalUpdateSuccessTitle,
              ProfileMutation.notifications =>
                l10n.toastNotificationUpdateSuccessTitle,
            },
          );
      return true;
    } catch (error) {
      if (error is UnauthorizedError) {
        await _signOutExpiredSession(error);
        return false;
      }
      state = AsyncData(
        current.copyWith(mutationError: error, clearActiveMutation: true),
      );
      final l10n = ref.read(appLocalizationsProvider);
      ref
          .read(rikiToastServiceProvider.notifier)
          .error(
            title: l10n.toastActionFailedTitle,
            description: userProfileErrorMessage(error, l10n),
          );
      return false;
    }
  }

  Future<void> _signOutExpiredSession(Object error) async {
    if (error is! UnauthorizedError) return;
    final session = ref.read(authSessionControllerProvider);
    if (session.value == AuthSessionState.authenticated) {
      await session.signOut();
    }
  }
}

enum ProfileMutation { profile, avatar, jlptGoal, notifications }

class UserProfileState {
  const UserProfileState({
    required this.profile,
    this.activeMutation,
    this.mutationError,
  });

  final UserProfile profile;
  final ProfileMutation? activeMutation;
  final Object? mutationError;

  UserProfileState copyWith({
    ProfileMutation? activeMutation,
    Object? mutationError,
    bool clearActiveMutation = false,
    bool clearMutationError = false,
  }) {
    return UserProfileState(
      profile: profile,
      activeMutation: clearActiveMutation
          ? null
          : activeMutation ?? this.activeMutation,
      mutationError: clearMutationError
          ? null
          : mutationError ?? this.mutationError,
    );
  }
}
