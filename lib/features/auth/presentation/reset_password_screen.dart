import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/auth/application/auth_error_message.dart';
import 'package:rikipath_mobile/features/auth/application/auth_validators.dart';
import 'package:rikipath_mobile/features/auth/data/auth_dtos.dart';
import 'package:rikipath_mobile/features/auth/data/auth_repository.dart';
import 'package:rikipath_mobile/features/auth/presentation/widgets/auth_page.dart';
import 'package:rikipath_mobile/features/auth/presentation/widgets/auth_success_illustration.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({this.initialToken, super.key});

  final String? initialToken;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  late final TextEditingController _tokenController = TextEditingController(
    text: widget.initialToken ?? '',
  );
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _submitting = false;
  bool _succeeded = false;
  String? _tokenError;
  String? _passwordError;
  String? _confirmError;
  String? _serverError;

  @override
  void dispose() {
    _tokenController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final token = _tokenController.text.trim();
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    String? tokenError;
    if (token.isEmpty) {
      tokenError = 'Vui lòng nhập mã đặt lại mật khẩu.';
    }
    final passwordError = AuthValidators.registrationPassword(
      newPassword,
      l10n,
    );
    final confirmError = AuthValidators.passwordConfirmation(
      confirmPassword,
      newPassword,
      l10n,
    );

    if (tokenError != null || passwordError != null || confirmError != null) {
      setState(() {
        _tokenError = tokenError;
        _passwordError = passwordError;
        _confirmError = confirmError;
        _serverError = null;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _tokenError = null;
      _passwordError = null;
      _confirmError = null;
      _serverError = null;
    });

    try {
      await ref.read(authRepositoryProvider).resetPassword(
            ResetPasswordRequestDto(
              token: token,
              newPassword: newPassword,
              confirmPassword: confirmPassword,
            ),
          );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _succeeded = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _serverError = authErrorMessage(
          error,
          AuthOperation.passwordRecovery,
          l10n,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_succeeded) {
      return AuthPage(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RikiAuthHeader(),
                SizedBox(height: AppSpacing.space10),
                Center(
                  child: AuthSuccessIllustration(
                    icon: Icons.lock_open_rounded,
                  ),
                ),
                SizedBox(height: AppSpacing.space6),
                Text(
                  'Đặt lại mật khẩu thành công',
                  textAlign: TextAlign.center,
                  style: AppTypography.heroTitle,
                ),
                SizedBox(height: AppSpacing.space4),
                RikiSuccessBanner(
                  message: 'Mật khẩu của bạn đã được cập nhật. Hãy đăng nhập lại bằng mật khẩu mới.',
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space8),
              child: RikiPrimaryButton(
                key: const Key('reset_password_done_button'),
                label: l10n.login,
                trailingIcon: Icons.arrow_forward,
                onPressed: () => context.go(AppRoutes.login),
              ),
            ),
          ],
        ),
      );
    }

    final canPopRoute =
        GoRouter.maybeOf(context)?.canPop() ??
        (ModalRoute.of(context)?.canPop ?? true);

    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          popOrGo(context, AppRoutes.login);
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          AuthPage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RikiAuthHeader(
                  onBack: () => popOrGo(context, AppRoutes.login),
                  backSemanticLabel: l10n.returnToLogin,
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  'Đặt lại mật khẩu',
                  textAlign: TextAlign.center,
                  style: AppTypography.pageTitle,
                ),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  'Nhập mã từ email đặt lại mật khẩu và tạo mật khẩu mới.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.space6),
                RikiTextField(
                  key: const Key('reset_password_token_field'),
                  label: 'Mã đặt lại mật khẩu',
                  hintText: 'Dán mã từ email',
                  controller: _tokenController,
                  prefixIcon: Icons.vpn_key_outlined,
                  errorText: _tokenError,
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {
                    _tokenError = null;
                    _serverError = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                RikiPasswordField(
                  key: const Key('reset_password_new_field'),
                  label: 'Mật khẩu mới',
                  hintText: l10n.passwordHint,
                  controller: _newPasswordController,
                  errorText: _passwordError,
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {
                    _passwordError = null;
                    _serverError = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.fieldGap),
                RikiPasswordField(
                  key: const Key('reset_password_confirm_field'),
                  label: 'Xác nhận mật khẩu mới',
                  hintText: l10n.passwordHint,
                  controller: _confirmPasswordController,
                  errorText: _confirmError,
                  enabled: !_submitting,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) => setState(() {
                    _confirmError = null;
                    _serverError = null;
                  }),
                ),
                if (_serverError != null) ...[
                  const SizedBox(height: AppSpacing.space4),
                  RikiErrorBanner(
                    title: l10n.toastActionFailedTitle,
                    message: _serverError!,
                  ),
                ],
                const SizedBox(height: AppSpacing.space6),
                RikiPrimaryButton(
                  key: const Key('reset_password_submit_button'),
                  label: 'Cập nhật mật khẩu',
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
          AppLoadingOverlay(
            visible: _submitting,
            title: l10n.loadingOverlayProcessingTitle,
            subtitle: l10n.loadingOverlayWaitSubtitle,
          ),
        ],
      ),
    );
  }
}
