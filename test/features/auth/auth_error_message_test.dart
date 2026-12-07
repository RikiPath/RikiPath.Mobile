import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/errors/api_error.dart';
import 'package:rikipath_mobile/features/auth/application/auth_error_message.dart';
import 'package:rikipath_mobile/features/auth/data/auth_repository.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations_vi.dart';

void main() {
  test('invalid credentials are mapped without exposing a raw exception', () {
    final message = authErrorMessage(
      const UnauthorizedError(),
      AuthOperation.login,
    );

    expect(message, contains('Email hoặc mật khẩu không đúng'));
    expect(message, isNot(contains('UnauthorizedError')));
  });

  test('network failures map cleanly by reason in learner-friendly Vietnamese', () {
    expect(
      authErrorMessage(
        const NetworkError(reason: NetworkFailureReason.noInternet),
        AuthOperation.login,
      ),
      'Vui lòng kiểm tra kết nối Internet.',
    );
    expect(
      authErrorMessage(
        const NetworkError(reason: NetworkFailureReason.serverUnreachable),
        AuthOperation.login,
      ),
      'Hệ thống đang tạm thời không thể kết nối.',
    );
    expect(
      authErrorMessage(
        const NetworkError(reason: NetworkFailureReason.timeout),
        AuthOperation.login,
      ),
      'Kết nối quá thời gian, vui lòng thử lại.',
    );
  });

  test('source-backed unverified-email response is safely classified', () {
    final message = authErrorMessage(
      const ValidationError(
        message: 'Vui lòng xác thực email trước khi đăng nhập.',
      ),
      AuthOperation.login,
    );

    expect(message, 'Vui lòng xác thực email trước khi đăng nhập.');
  });

  test('server failure is mapped without an HTTP body or stack trace', () {
    final message = authErrorMessage(
      const ServerError(statusCode: 500),
      AuthOperation.register,
    );

    expect(message, contains('RikiPath đang gặp sự cố'));
    expect(message, isNot(contains('500')));
  });

  test('resend validation uses dedicated safe feedback', () {
    final message = authErrorMessage(
      const ValidationError(message: 'raw backend resend detail'),
      AuthOperation.resendVerification,
    );

    expect(message, AppLocalizationsVi().authErrorResendValidation);
    expect(message, isNot(contains('raw backend')));
  });

  test('resend hourly limit uses dedicated localized feedback', () {
    final message = authErrorMessage(
      const ValidationError(
        message: 'Bạn đã vượt quá số lần gửi lại email trong 1 giờ.',
      ),
      AuthOperation.resendVerification,
    );

    expect(message, AppLocalizationsVi().authErrorResendRateLimited);
    expect(message, isNot(contains('1 giờ')));
  });

  test('unavailable password recovery has a learner-facing message', () {
    final message = authErrorMessage(
      const PasswordRecoveryUnavailableException(),
      AuthOperation.passwordRecovery,
    );

    expect(message, contains('chưa khả dụng trong ứng dụng'));
  });

  test('unsupported backend roles get a learner-app message', () {
    final message = authErrorMessage(
      const UnsupportedUserRoleException('Admin'),
      AuthOperation.login,
    );

    expect(
      message,
      'Ứng dụng di động hiện chỉ hỗ trợ tài khoản Học viên.',
    );
    expect(message, isNot(contains('Admin')));
  });

  test('unknown failures do not expose exception details', () {
    final message = authErrorMessage(
      Exception('DioException: raw body'),
      AuthOperation.login,
    );

    expect(message, 'Đã có lỗi ngoài dự kiến. Vui lòng thử lại.');
  });
}
