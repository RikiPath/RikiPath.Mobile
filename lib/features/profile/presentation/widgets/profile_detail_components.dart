import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/navigation_helpers.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';
import 'package:rikipath_mobile/core/widgets/riki_design_system.dart';
import 'package:rikipath_mobile/core/widgets/sakura_colorful_icon.dart';
import 'package:rikipath_mobile/features/auth/application/auth_session_controller.dart';
import 'package:rikipath_mobile/features/notifications/application/push_notification_service.dart';

class ProfileDetailHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const ProfileDetailHeader({
    required this.title,
    this.subtitle,
    this.onBack,
    this.fallbackRoute,
    this.actions,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final String? fallbackRoute;
  final List<Widget>? actions;

  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? 64 : 76);

  @override
  Widget build(BuildContext context) {
    final effectiveOnBack =
        onBack ??
        (fallbackRoute != null && GoRouter.maybeOf(context) != null
            ? () => popOrGo(context, fallbackRoute!)
            : null);
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: preferredSize.height,
      leading: BackButton(onPressed: effectiveOnBack),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                (Theme.of(context).textTheme.titleLarge ??
                        AppTypography.compactPageTitle)
                    .copyWith(fontSize: 19),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 1),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.metadata,
            ),
          ],
        ],
      ),
      actions: actions,
    );
  }
}

class ProfileDetailIntro extends StatelessWidget {
  const ProfileDetailIntro({
    required this.icon,
    required this.title,
    required this.description,
    this.iconColor = AppColors.brandPrimary,
    this.iconBackground = AppColors.brandTint,
    this.colorfulIcon,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color iconColor;
  final Color iconBackground;
  final SakuraColorfulIconType? colorfulIcon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ProfileSurface(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProfileIconBox(
            icon: icon,
            foreground: iconColor,
            background: iconBackground,
            size: 48,
            colorfulIcon: colorfulIcon,
            useEmoji: false,
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.sectionTitle),
                const SizedBox(height: AppSpacing.space1),
                Text(description, style: AppTypography.bodySmall),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.space2),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class ProfileSurface extends StatelessWidget {
  const ProfileSurface({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.space4),
    this.backgroundColor = AppColors.surface,
    this.shadow = AppShadows.profileCard,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final List<BoxShadow> shadow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(19),
        boxShadow: shadow,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class ProfileSectionLabel extends StatelessWidget {
  const ProfileSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.space1),
      child: Text(
        label,
        style: AppTypography.badgeText.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class ProfileSettingsGroup extends StatelessWidget {
  const ProfileSettingsGroup({required this.children, this.label, super.key});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          ProfileSectionLabel(label!),
          const SizedBox(height: 13),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(19),
            boxShadow: AppShadows.profileCard,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Column(
              children: [
                for (var index = 0; index < children.length; index++) ...[
                  children[index],
                  if (index < children.length - 1)
                    const Divider(
                      height: 0.7,
                      thickness: 0.7,
                      indent: 70,
                      endIndent: AppSpacing.space4,
                      color: Color(0xFFEFEDEE),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ProfileSettingsTile extends StatefulWidget {
  const ProfileSettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    required this.onTap,
    this.trailing,
    this.emphasized = false,
    this.destructive = false,
    this.colorfulIcon,
    super.key,
  }) : assert(
         subtitle != null || subtitleWidget != null,
         'Either subtitle or subtitleWidget must be provided',
       );

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool emphasized;
  final bool destructive;
  final SakuraColorfulIconType? colorfulIcon;

  @override
  State<ProfileSettingsTile> createState() => _ProfileSettingsTileState();
}

class _ProfileSettingsTileState extends State<ProfileSettingsTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.maybeOf(context);
    final reduceMotion =
        (mediaQuery?.disableAnimations ?? false) ||
        (mediaQuery?.accessibleNavigation ?? false);
    final foreground = widget.destructive
        ? AppColors.errorText
        : widget.emphasized
        ? AppColors.brandPrimary
        : AppColors.textSecondary;
    final background = widget.destructive
        ? AppColors.errorBackground
        : widget.emphasized
        ? AppColors.brandTint
        : AppColors.surfaceMuted;
    final pressedBackground = widget.destructive
        ? const Color(0xFFFFF2F3)
        : AppColors.sakura50;

    return Semantics(
      button: widget.onTap != null,
      enabled: widget.onTap != null,
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        color: _pressed ? pressedBackground : Colors.transparent,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            highlightColor: pressedBackground.withValues(alpha: 0.75),
            splashColor: AppColors.brandPrimary.withValues(alpha: 0.05),
            onHighlightChanged: widget.onTap == null
                ? null
                : (pressed) => setState(() => _pressed = pressed),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: 14,
              ),
              child: Row(
                children: [
                  _ProfileIconBox(
                    icon: widget.icon,
                    foreground: foreground,
                    background: background,
                    colorfulIcon: widget.colorfulIcon,
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppTypography.cardTitle.copyWith(
                            color: widget.destructive
                                ? AppColors.errorText
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        widget.subtitleWidget ??
                            Text(
                              widget.subtitle ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.metadata,
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  widget.trailing ??
                      (widget.onTap == null
                          ? const SizedBox.shrink()
                          : const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
                            )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileSecurityCard extends StatelessWidget {
  const ProfileSecurityCard({
    required this.email,
    required this.verified,
    required this.verifiedTitle,
    required this.unverifiedTitle,
    super.key,
  });

  final String email;
  final bool verified;
  final String verifiedTitle;
  final String unverifiedTitle;

  @override
  Widget build(BuildContext context) {
    final foreground = verified ? AppColors.success : AppColors.warningText;
    final background = verified
        ? AppColors.successBackgroundSoft
        : AppColors.warningBackground;
    return ProfileSurface(
      child: Row(
        children: [
          _ProfileIconBox(
            icon: verified
                ? Icons.verified_user_outlined
                : Icons.gpp_maybe_outlined,
            foreground: foreground,
            background: background,
            size: 50,
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  verified ? verifiedTitle : unverifiedTitle,
                  style: AppTypography.sectionTitle.copyWith(color: foreground),
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileFormSection extends StatelessWidget {
  const ProfileFormSection({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          ProfileSectionLabel(title!),
          const SizedBox(height: AppSpacing.space2),
        ],
        ProfileSurface(child: child),
      ],
    );
  }
}

class ProfileAnimatedEntrance extends StatelessWidget {
  const ProfileAnimatedEntrance({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.maybeOf(context);
    final reduceMotion =
        (mediaQuery?.disableAnimations ?? false) ||
        (mediaQuery?.accessibleNavigation ?? false);
    if (reduceMotion) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}

class ProfileDetailSkeleton extends StatelessWidget {
  const ProfileDetailSkeleton({
    this.groupCount = 2,
    this.rowsPerGroup = 2,
    super.key,
  });

  final int groupCount;
  final int rowsPerGroup;

  @override
  Widget build(BuildContext context) {
    return RikiShimmer(
      semanticsLabel: context.l10n.profileLoading,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space3,
          AppSpacing.space4,
          AppSpacing.space8,
        ),
        children: [
          const _ProfileIntroSkeleton(),
          const SizedBox(height: AppSpacing.space6),
          for (var group = 0; group < groupCount; group++) ...[
            const RikiSkeleton(width: 92, height: 12),
            const SizedBox(height: AppSpacing.space2),
            ProfileSurface(
              child: Column(
                children: [
                  for (var row = 0; row < rowsPerGroup; row++) ...[
                    const _ProfileRowSkeleton(),
                    if (row < rowsPerGroup - 1)
                      const SizedBox(height: AppSpacing.space4),
                  ],
                ],
              ),
            ),
            if (group < groupCount - 1)
              const SizedBox(height: AppSpacing.space6),
          ],
        ],
      ),
    );
  }
}

class _ProfileIntroSkeleton extends StatelessWidget {
  const _ProfileIntroSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ProfileSurface(
      child: Row(
        children: [
          RikiSkeleton(width: 48, height: 48),
          SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RikiSkeleton(width: 158, height: 16),
                SizedBox(height: AppSpacing.space2),
                RikiSkeleton(height: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileRowSkeleton extends StatelessWidget {
  const _ProfileRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        RikiSkeleton(width: 42, height: 42),
        SizedBox(width: AppSpacing.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RikiSkeleton(width: 132, height: 13),
              SizedBox(height: AppSpacing.space2),
              RikiSkeleton(height: 10),
            ],
          ),
        ),
      ],
    );
  }
}

Future<bool> showProfileConfirmationSheet({
  required BuildContext context,
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  Widget? preview,
  Key? confirmKey,
  Key? cancelKey,
  bool destructive = false,
  SakuraColorfulIconType? colorfulIcon,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    barrierColor: const Color(0x66000000),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.space5,
          AppSpacing.space3,
          AppSpacing.space5,
          AppSpacing.space6 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5D5DA),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space5),
            Center(
              child: Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFF0F4), Color(0xFFFFE5EB)],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFF8BBD0).withValues(alpha: 0.8),
                    width: 1.5,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1CE05A7A),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: colorfulIcon != null
                    ? SakuraColorfulIcon(
                        type: colorfulIcon,
                        size: 30,
                        fontSize: 30,
                        useEmoji: false,
                        vector: true,
                        color: AppColors.brandPrimary,
                      )
                    : Icon(
                        icon,
                        size: 30,
                        color: AppColors.brandPrimary,
                      ),
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: AppSpacing.space4),
              Center(child: preview),
            ],
            const SizedBox(height: AppSpacing.space4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.pageTitle.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.space5),
            FilledButton(
              key: confirmKey,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                elevation: 2,
                shadowColor: AppColors.brandShadow,
              ),
              onPressed: () => Navigator.of(sheetContext).pop(true),
              child: Text(
                confirmLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            OutlinedButton(
              key: cancelKey,
              onPressed: () => Navigator.of(sheetContext).pop(false),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: const Color(0xFFFFF7F9),
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(
                  color: Color(0xFFEBDDE1),
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                elevation: 0,
              ),
              child: Text(
                cancelLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Shared logout confirmation sheet, overlay, session sign-out, and Sakura
/// Glass toast feedback reused across Learner Profile, Onboarding Step 1, and
/// Mentor logout flows.
Future<bool> confirmAndPerformLogout({
  required BuildContext context,
  required WidgetRef ref,
  VoidCallback? onBeforeSignOut,
}) async {
  final l10n = context.l10n;
  final confirmed = await showProfileConfirmationSheet(
    context: context,
    icon: Icons.logout_rounded,
    colorfulIcon: SakuraColorfulIconType.logout,
    title: l10n.logoutConfirmationTitle,
    message: l10n.logoutConfirmationMessage,
    confirmLabel: l10n.logout,
    cancelLabel: l10n.logoutStay,
    confirmKey: const ValueKey<String>('profile_logout_confirm_button'),
    cancelKey: const ValueKey<String>('profile_logout_cancel_button'),
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;

  final toast = ref.read(rikiToastServiceProvider.notifier);
  final session = ref.read(authSessionControllerProvider);
  toast.clear();
  onBeforeSignOut?.call();

  try {
    await runWithAppLoadingOverlay(
      context,
      title: l10n.loadingOverlayLoggingOutTitle,
      subtitle: l10n.loadingOverlayWaitSubtitle,
      action: () => session.signOut(
        onBeforeClear: () => ref
            .read(pushNotificationServiceProvider)
            .unregisterDeviceToken()
            .timeout(const Duration(seconds: 3)),
      ),
    );
    toast.success(
      title: l10n.logoutSuccessTitle,
      description: l10n.logoutSuccessDescription,
    );
    return true;
  } catch (_) {
    toast.error(title: l10n.logoutFailureTitle);
    return false;
  }
}

class _ProfileIconBox extends StatelessWidget {
  const _ProfileIconBox({
    required this.icon,
    required this.foreground,
    required this.background,
    this.size = 42,
    this.colorfulIcon,
    this.useEmoji = false,
  });

  final IconData icon;
  final Color foreground;
  final Color background;
  final double size;
  final SakuraColorfulIconType? colorfulIcon;
  final bool useEmoji;

  @override
  Widget build(BuildContext context) {
    final glyphSize = size * 0.48;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: colorfulIcon != null
          ? SakuraColorfulIcon(
              type: colorfulIcon!,
              size: glyphSize,
              fontSize: glyphSize,
              useEmoji: false,
              vector: true,
              color: foreground,
            )
          : Icon(icon, size: glyphSize, color: foreground),
    );
  }
}
