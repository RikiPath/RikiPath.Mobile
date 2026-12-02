import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/locale_controller.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/features/auth/application/auth_error_message.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/auth/application/auth_validators.dart';
import 'package:rikipath_mobile/features/auth/application/verify_email_controller.dart';
import 'package:rikipath_mobile/features/auth/data/auth_dtos.dart';
import 'package:rikipath_mobile/features/auth/data/auth_repository.dart';
import 'package:rikipath_mobile/features/auth/presentation/widgets/auth_page.dart';
import 'package:rikipath_mobile/features/auth/presentation/widgets/auth_success_illustration.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({this.userId, this.email, super.key});

  final int? userId;
  final String? email;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with WidgetsBindingObserver {
  final _codeController = TextEditingController();
  late String? _activeEmail = widget.email;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startInitialCooldown();
  }

  @override
  void didUpdateWidget(covariant VerifyEmailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.email != widget.email || oldWidget.userId != widget.userId) {
      _activeEmail = widget.email;
      _startInitialCooldown();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(verifyEmailControllerProvider.notifier).refreshCooldown();
    }
  }

  void _startInitialCooldown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(verifyEmailControllerProvider.notifier)
          .startInitialCooldown(email: _activeEmail);
    });
  }

  Future<void> _changeUnverifiedEmail() async {
    final currentEmailCtrl = TextEditingController(text: _activeEmail ?? '');
    final passwordCtrl = TextEditingController();
    final newEmailCtrl = TextEditingController();
    String? error;
    var busy = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfacePrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.space5,
            AppSpacing.space5,
            AppSpacing.space5,
            MediaQuery.viewInsetsOf(sheetCtx).bottom + AppSpacing.space5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Đổi email chưa xác thực', style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.space3),
              RikiTextField(
                key: const Key('change_unverified_current_email_field'),
                label: 'Email hiện tại',
                controller: currentEmailCtrl,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSpacing.space3),
              RikiPasswordField(
                key: const Key('change_unverified_password_field'),
                label: context.l10n.password,
                controller: passwordCtrl,
                enabled: !busy,
              ),
              const SizedBox(height: AppSpacing.space3),
              RikiTextField(
                key: const Key('change_unverified_new_email_field'),
                label: 'Email mới',
                controller: newEmailCtrl,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.space3),
                RikiErrorBanner(
                  title: context.l10n.toastActionFailedTitle,
                  message: error!,
                ),
              ],
              const SizedBox(height: AppSpacing.space4),
              RikiPrimaryButton(
                key: const Key('change_unverified_submit_button'),
                label: 'Gửi mã tới email mới',
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        final cur = currentEmailCtrl.text.trim();
                        final pw = passwordCtrl.text;
                        final next = newEmailCtrl.text.trim();
                        final emailErr = AuthValidators.email(next, context.l10n);
                        if (cur.isEmpty || pw.isEmpty || emailErr != null) {
                          setSheetState(
                            () => error =
                                emailErr ?? 'Vui lòng nhập đầy đủ thông tin.',
                          );
                          return;
                        }
                        setSheetState(() {
                          busy = true;
                          error = null;
                        });
                        try {
                          await ref
                              .read(authRepositoryProvider)
                              .changeUnverifiedEmail(
                                ChangeUnverifiedEmailRequestDto(
                                  currentEmail: cur,
                                  password: pw,
                                  newEmail: next,
                                ),
                              );
                          if (!mounted) return;
                          setState(() => _activeEmail = next);
                          _startInitialCooldown();
                          if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                          ref.read(rikiToastServiceProvider.notifier).success(
                                title: 'Đã đổi email xác thực',
                                description: 'Mã xác thực mới đã được gửi tới $next.',
                              );
                        } catch (e) {
                          if (!sheetCtx.mounted) return;
                          setSheetState(() {
                            busy = false;
                            error = authErrorMessage(
                              e,
                              AuthOperation.updateEmail,
                              context.l10n,
                            );
                          });
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
    currentEmailCtrl.dispose();
    passwordCtrl.dispose();
    newEmailCtrl.dispose();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await ref
        .read(verifyEmailControllerProvider.notifier)
        .submit(userId: widget.userId, verificationCode: _codeController.text);
  }

  Future<void> _resend() async {
    FocusScope.of(context).unfocus();
    await ref
        .read(verifyEmailControllerProvider.notifier)
        .resend(email: _activeEmail);
  }

  void _finish() {
    final session = ref.read(authSessionControllerProvider);
    final l10n = ref.read(appLocalizationsProvider);
    ref
        .read(rikiToastServiceProvider.notifier)
        .success(
          title: l10n.toastVerifyEmailSuccessTitle,
          description: session.value == AuthSessionState.authenticated
              ? l10n.emailVerifiedMessage
              : l10n.toastVerifyEmailSuccessDescription,
        );
    ref.read(verifyEmailControllerProvider.notifier).reset();
    if (session.value == AuthSessionState.authenticated) {
      context.go(AppRoutes.profileAccount);
      return;
    }
    popOrGo(context, AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Locale>(localeControllerProvider, (previous, next) {
      if (previous?.languageCode != next.languageCode) {
        ref.read(verifyEmailControllerProvider.notifier).clearFeedback();
      }
    });
    final l10n = context.l10n;
    final state = ref.watch(verifyEmailControllerProvider);
    final session = ref.watch(authSessionControllerProvider);
    final maskedEmail = _maskEmail(_activeEmail);
    if (state.succeeded) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _finish();
          }
        },
        child: AuthPage(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RikiAuthHeader(statusLabel: l10n.emailVerifiedStatus),
                const SizedBox(height: AppSpacing.space10),
                const Center(
                  child: AuthSuccessIllustration(
                    icon: Icons.mark_email_read_outlined,
                  ),
                ),
                const SizedBox(height: AppSpacing.space6),
                Text(
                  l10n.verifyEmailSuccessTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.heroTitle,
                ),
                const SizedBox(height: AppSpacing.space4),
                RikiSuccessBanner(message: l10n.emailVerifiedMessage),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space8),
              child: RikiPrimaryButton(
                key: const Key('verify_email_finish_button'),
                label: l10n.continueLabel,
                trailingIcon: Icons.arrow_forward,
                onPressed: _finish,
              ),
            ),
          ],
        ),
        ),
      );
    }

    final isBlocked = widget.userId == null || widget.userId! <= 0;
    final isAuthenticated = session.value == AuthSessionState.authenticated;
    final backFallback =
        isAuthenticated ? AppRoutes.profileAccount : AppRoutes.login;
    final canPopRoute =
        GoRouter.maybeOf(context)?.canPop() ??
        (ModalRoute.of(context)?.canPop ?? true);
    return PopScope(
      canPop: canPopRoute,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          popOrGo(context, backFallback);
        }
      },
      child: Stack(
      fit: StackFit.expand,
      children: [
        AuthPage(
      compact: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RikiAuthHeader(statusLabel: l10n.verifyEmailStatus),
              const SizedBox(height: AppSpacing.space8),
              Text(l10n.verifyEmailTitle, style: AppTypography.pageTitle),
              const SizedBox(height: AppSpacing.space2),
              Text(
                maskedEmail == null
                    ? l10n.verificationCodeSentToYourEmail
                    : l10n.verificationCodeSentTo,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (maskedEmail != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  maskedEmail,
                  key: const Key('verify_email_masked_email'),
                  style: AppTypography.sectionTitle.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.space6),
              if (isBlocked) ...[
                RikiWarningBanner(
                  title: l10n.verifyEmailBlockedTitle,
                  message: l10n.verifyEmailBlockedMessage,
                ),
                const SizedBox(height: AppSpacing.space4),
              ],
              RikiTextField(
                key: const Key('verify_email_code_field'),
                label: l10n.verificationCode,
                hintText: l10n.verificationCodeHint,
                controller: _codeController,
                prefixIcon: Icons.pin_outlined,
                errorText: state.codeError,
                enabled: !isBlocked && !state.isBusy,
                keyboardType: const TextInputType.numberWithOptions(),
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                autofocus: !isBlocked,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => ref
                    .read(verifyEmailControllerProvider.notifier)
                    .clearFeedback(),
                onSubmitted: (_) {
                  if (!isBlocked && !state.isBusy) _submit();
                },
              ),
              const SizedBox(height: AppSpacing.space2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.schedule_outlined,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  Expanded(
                    child: Text(
                      l10n.verificationCodeValidity,
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                l10n.didNotReceiveVerificationCode,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(
                height: 48,
                child: Center(
                  child: state.isResending
                      ? Semantics(
                          liveRegion: true,
                          label: l10n.resendingVerificationCode,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RikiInlineLoader(
                                size: 16,
                                color: AppColors.brandPrimary,
                                semanticsLabel: l10n.resendingVerificationCode,
                              ),
                              const SizedBox(width: AppSpacing.space2),
                              Text(
                                l10n.resendingVerificationCode,
                                style: AppTypography.buttonLabel.copyWith(
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Semantics(
                          liveRegion: state.resendCooldownSeconds == 0,
                          child: RikiTextButton(
                            key: const Key('verify_email_resend_button'),
                            label: state.resendCooldownSeconds > 0
                                ? l10n.resendVerificationCodeIn(
                                    _formatCountdown(
                                      state.resendCooldownSeconds,
                                    ),
                                  )
                                : l10n.resendVerificationCode,
                            leadingIcon: Icons.refresh,
                            onPressed:
                                isBlocked ||
                                    state.isBusy ||
                                    state.resendCooldownSeconds > 0
                                ? null
                                : _resend,
                          ),
                        ),
                ),
              ),
              if (state.resendSucceeded) ...[
                const SizedBox(height: AppSpacing.space2),
                RikiSuccessBanner(
                  key: const Key('verify_email_resend_success'),
                  message: l10n.verificationCodeResentMessage,
                ),
              ],
              if (state.resendError != null) ...[
                const SizedBox(height: AppSpacing.space2),
                RikiErrorBanner(
                  key: const Key('verify_email_resend_error'),
                  title: l10n.resendVerificationFailedTitle,
                  message: state.resendError!,
                ),
              ],
              if (state.serverError != null) ...[
                const SizedBox(height: AppSpacing.space4),
                RikiErrorBanner(
                  title: l10n.verifyEmailFailedTitle,
                  message: state.serverError!,
                ),
              ],
              const SizedBox(height: AppSpacing.space5),
              RikiPrimaryButton(
                key: const Key('verify_email_submit_button'),
                label: l10n.verify,
                loadingLabel: l10n.verifying,
                isLoading: state.isLoading,
                onPressed: isBlocked || state.isResending ? null : _submit,
              ),
            ],
          ),
          if (!isAuthenticated)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space8),
              child: Column(
                children: [
                  RikiTextButton(
                    key: const Key('verify_email_change_address_button'),
                    label: 'Nhập sai email? Đổi email khác',
                    onPressed: state.isBusy ? null : _changeUnverifiedEmail,
                  ),
                  AuthNavigationPrompt(
                    message: l10n.verifiedPrompt,
                    actionLabel: l10n.login,
                    onPressed: state.isBusy
                        ? null
                        : () => popOrGo(context, AppRoutes.login),
                  ),
                ],
              ),
            ),
        ],
      ),
        ),
        AppLoadingOverlay(
          visible: state.isLoading,
          title: l10n.verifying,
          subtitle: l10n.loadingOverlayCompletingSubtitle,
        ),
      ],
      ),
    );
  }
}

String? _maskEmail(String? email) {
  final normalized = email?.trim();
  if (normalized == null || normalized.isEmpty) return null;
  final separator = normalized.lastIndexOf('@');
  if (separator <= 0 || separator == normalized.length - 1) return null;
  final firstCharacter = String.fromCharCode(normalized.runes.first);
  return '$firstCharacter***${normalized.substring(separator)}';
}

String _formatCountdown(int totalSeconds) {
  final safeSeconds = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = safeSeconds ~/ 60;
  final seconds = safeSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}
