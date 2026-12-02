import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/errors/api_error_mapper.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/network/api_client.dart';
import 'package:rikipath_mobile/core/storage/token_storage.dart';
import 'package:rikipath_mobile/features/auth/data/auth_api_paths.dart';
import 'package:rikipath_mobile/features/auth/data/auth_dtos.dart';
import 'package:rikipath_mobile/features/auth/data/auth_repository.dart';
import 'package:rikipath_mobile/features/auth/presentation/reset_password_screen.dart';
import '../../support/test_auth_session.dart';

void main() {
  group('Auth Recovery & Unverified Email API contracts', () {
    test('ApiAuthRepository sends forgot-password, reset-password, change-unverified-email, set-password', () async {
      final calls = <({String method, String path, Object? data})>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://qa.example'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            calls.add((method: options.method, path: options.path, data: options.data));
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: const <String, Object?>{'isSuccess': true},
              ),
            );
          },
        ),
      );

      final repo = ApiAuthRepository(
        apiClient: ApiClient(dio, const ApiErrorMapper()),
        tokenStorage: TokenStorage(TestSecureKeyValueStore()),
      );

      await repo.requestPasswordReset(' learner@example.com ');
      await repo.resetPassword(
        const ResetPasswordRequestDto(
          token: 'reset-tok',
          newPassword: 'Password123!',
          confirmPassword: 'Password123!',
        ),
      );
      await repo.changeUnverifiedEmail(
        const ChangeUnverifiedEmailRequestDto(
          currentEmail: 'old@example.com',
          password: 'secret',
          newEmail: 'new@example.com',
        ),
      );
      await repo.setPassword(
        const SetPasswordRequestDto(
          newPassword: 'Password123!',
          confirmPassword: 'Password123!',
        ),
      );

      expect(calls.map((c) => '${c.method} ${c.path}').toList(), [
        'POST ${AuthApiPaths.forgotPassword}',
        'POST ${AuthApiPaths.resetPassword}',
        'POST ${AuthApiPaths.changeUnverifiedEmail}',
        'POST ${AuthApiPaths.setPassword}',
      ]);
      expect(calls[0].data, {'email': 'learner@example.com'});
      expect(calls[1].data, {
        'token': 'reset-tok',
        'newPassword': 'Password123!',
        'confirmPassword': 'Password123!',
      });
    });

    testWidgets('ResetPasswordScreen prefills token query param and submits', (
      tester,
    ) async {
      var resetCalled = false;
      final fakeRepo = _FakeRecoveryRepo(() => resetCalled = true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ResetPasswordScreen(initialToken: 'tok-abc'),
          ),
        ),
      );

      expect(find.text('tok-abc'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('reset_password_new_field')),
          matching: find.byType(TextField),
        ),
        'NewPass123',
      );
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('reset_password_confirm_field')),
          matching: find.byType(TextField),
        ),
        'NewPass123',
      );

      final submitBtn = find.byKey(const Key('reset_password_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(resetCalled, isTrue);
      expect(find.text('Đặt lại mật khẩu thành công'), findsOneWidget);
      expect(AppRoutes.resetPassword, '/auth/reset-password');
    });
  });
}

class _FakeRecoveryRepo implements AuthRepository {
  _FakeRecoveryRepo(this.onReset);
  final VoidCallback onReset;

  @override
  Future<void> resetPassword(ResetPasswordRequestDto request) async => onReset();

  @override
  Future<void> changePassword(int userId, ChangePasswordRequestDto request) async {}

  @override
  Future<void> changeUnverifiedEmail(ChangeUnverifiedEmailRequestDto request) async {}

  @override
  Future<LoginResponseDto> login(LoginRequestDto request, {required bool persistSession}) =>
      throw UnimplementedError();

  @override
  Future<RegisterResponseDto> register(RegisterRequestDto request) =>
      throw UnimplementedError();

  @override
  Future<void> requestPasswordReset(String email) async {}

  @override
  Future<void> resendVerificationEmail(ResendVerificationEmailRequestDto request) async {}

  @override
  Future<void> setPassword(SetPasswordRequestDto request) async {}

  @override
  Future<void> updateEmail(int userId, UpdateEmailRequestDto request) async {}

  @override
  Future<void> verifyEmail(VerifyEmailRequestDto request) async {}
}
