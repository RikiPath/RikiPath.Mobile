import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/notifications/riki_toast_service.dart';

/// Unified semantic type for [SakuraGlassNotification].
typedef SakuraGlassNotificationType = RikiToastType;

/// Shared design tokens for the unified compact toast surface (aligned with Web
/// `SakuraToast` / react-hot-toast styling).
abstract final class SakuraGlassNotificationTokens {
  static const double borderRadius = 12.0;
  static const double celebrationBorderRadius = 16.0;
  static const double borderWidth = 1.0;
  static const double emblemSize = 24.0;

  static const Color glassFill = Color(0xFFFFFFFF);
  static const Color glassBorder = Color(0xFFEAE3E4);
  static const Color titleColor = Color(0xFF1F1619);
  static const Color descriptionColor = Color(0xFF5D4D53);
  static const Color closeIconColor = Color(0xFF7B6B70);

  static const Color successBadge = Color(0xFF10B981);
  static const Color errorBadge = Color(0xFFF43F5E);
  static const Color warningBadge = Color(0xFFF59E0B);
  static const Color infoBadge = Color(0xFF0EA5E9);
  static const Color loadingColor = Color(0xFFE05A7A);
  static const Color loadingTrack = Color(0xFFF6D3DD);
  static const Color glyphColor = Color(0xFFFFFFFF);
}

/// Shared compact notification card rendered across Learner and Mentor
/// experiences, matching the clean Web `react-hot-toast` surface.
class SakuraGlassNotification extends StatelessWidget {
  const SakuraGlassNotification({
    required this.type,
    required this.title,
    this.description,
    this.onClose,
    this.showCloseButton = true,
    this.cardKey,
    this.surfaceKey,
    this.iconKey,
    this.closeButtonKey,
    this.borderRadius = SakuraGlassNotificationTokens.borderRadius,
    this.centered = false,
    super.key,
  });

  final SakuraGlassNotificationType type;
  final String title;
  final String? description;
  final VoidCallback? onClose;
  final bool showCloseButton;
  final Key? cardKey;
  final Key? surfaceKey;
  final Key? iconKey;
  final Key? closeButtonKey;
  final double borderRadius;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final trimmedDescription = description?.trim();
    final hasDescription =
        trimmedDescription != null && trimmedDescription.isNotEmpty;
    final effectiveSurfaceKey =
        surfaceKey ?? const ValueKey<String>('sakura_glass_surface');
    final effectiveIconKey =
        iconKey ?? ValueKey<String>('riki_toast_icon_${type.name}');
    final radius = BorderRadius.circular(borderRadius);

    return Material(
      key: cardKey,
      color: Colors.transparent,
      child: DecoratedBox(
        key: effectiveSurfaceKey,
        decoration: BoxDecoration(
          color: SakuraGlassNotificationTokens.glassFill,
          borderRadius: radius,
          border: Border.all(
            color: SakuraGlassNotificationTokens.glassBorder,
            width: SakuraGlassNotificationTokens.borderWidth,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x161F1318),
              blurRadius: 16,
              spreadRadius: -2,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x0B1F1318),
              blurRadius: 4,
              spreadRadius: 0,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: centered
            ? _buildCenteredContent(
                hasDescription: hasDescription,
                description: trimmedDescription,
                effectiveIconKey: effectiveIconKey,
              )
            : _buildStandardContent(
                context,
                hasDescription: hasDescription,
                description: trimmedDescription,
                effectiveIconKey: effectiveIconKey,
              ),
      ),
    );
  }

  Widget _buildLeadingBadge(Key effectiveIconKey, {double size = 24}) {
    if (type == RikiToastType.loading) {
      return SizedBox(
        key: effectiveIconKey,
        width: size,
        height: size,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            valueColor: const AlwaysStoppedAnimation<Color>(
              SakuraGlassNotificationTokens.loadingColor,
            ),
            backgroundColor: SakuraGlassNotificationTokens.loadingTrack,
          ),
        ),
      );
    }

    final Color bg;
    final Widget glyph;
    switch (type) {
      case RikiToastType.success:
      case RikiToastType.celebration:
        bg = SakuraGlassNotificationTokens.successBadge;
        glyph = Icon(
          Icons.check_rounded,
          size: size * 0.64,
          color: SakuraGlassNotificationTokens.glyphColor,
        );
      case RikiToastType.error:
        bg = SakuraGlassNotificationTokens.errorBadge;
        glyph = Icon(
          Icons.close_rounded,
          size: size * 0.62,
          color: SakuraGlassNotificationTokens.glyphColor,
        );
      case RikiToastType.warning:
        bg = SakuraGlassNotificationTokens.warningBadge;
        glyph = Text(
          '!',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SakuraGlassNotificationTokens.glyphColor,
            fontSize: size * 0.58,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        );
      case RikiToastType.info:
        bg = SakuraGlassNotificationTokens.infoBadge;
        glyph = Text(
          'i',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SakuraGlassNotificationTokens.glyphColor,
            fontSize: size * 0.58,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        );
      case RikiToastType.confirmation:
        bg = SakuraGlassNotificationTokens.infoBadge;
        glyph = Text(
          '?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: SakuraGlassNotificationTokens.glyphColor,
            fontSize: size * 0.58,
            fontWeight: FontWeight.w800,
            height: 1.0,
          ),
        );
      case RikiToastType.loading:
        bg = SakuraGlassNotificationTokens.loadingColor;
        glyph = const SizedBox.shrink();
    }

    return Container(
      key: effectiveIconKey,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: glyph,
    );
  }

  Widget _buildStandardContent(
    BuildContext context, {
    required bool hasDescription,
    required String? description,
    required Key effectiveIconKey,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        11,
        showCloseButton ? 8 : 14,
        11,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: hasDescription
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: hasDescription ? 1 : 0),
            child: ExcludeSemantics(
              child: _buildLeadingBadge(
                effectiveIconKey,
                size: SakuraGlassNotificationTokens.emblemSize,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Flexible(
            fit: FlexFit.loose,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(
                      color: SakuraGlassNotificationTokens.titleColor,
                      fontWeight: hasDescription
                          ? FontWeight.w600
                          : FontWeight.w500,
                      fontSize: 14.5,
                      height: 1.35,
                      letterSpacing: -0.1,
                    ),
                  ),
                  if (hasDescription) ...[
                    const SizedBox(height: 3),
                    Text(
                      description!,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: SakuraGlassNotificationTokens.descriptionColor,
                        fontWeight: FontWeight.w400,
                        fontSize: 13.0,
                        height: 1.38,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (showCloseButton) ...[
            const SizedBox(width: 4),
            Semantics(
              button: true,
              label: context.l10n.close,
              child: IconButton(
                key: closeButtonKey,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(
                  minWidth: 28,
                  minHeight: 28,
                ),
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, size: 17),
                color: SakuraGlassNotificationTokens.closeIconColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCenteredContent({
    required bool hasDescription,
    required String? description,
    required Key effectiveIconKey,
  }) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.space5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: _buildLeadingBadge(effectiveIconKey, size: 40),
          ),
          const SizedBox(height: AppSpacing.space3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.sectionTitle.copyWith(
              color: SakuraGlassNotificationTokens.titleColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (hasDescription) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: SakuraGlassNotificationTokens.descriptionColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
