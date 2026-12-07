import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_status_badge.dart';

/// Backward-compatible alias preserved for existing Learner call sites/tests.
typedef RikiBottomNavigationBar = SakuraBottomNavigation;

/// Semantic alias matching the shared [SakuraBottomNavigation] component name.
typedef SakuraNavigationDestination = RikiNavigationDestination;

/// Flat Sakura bottom navigation shared across Learner and Mentor roles.
///
/// Role destinations, icons, and labels are injected via [destinations] (e.g.
/// `LearnerNavigationConfiguration` / `MentorNavigationConfiguration`) so this
/// shared presentation component holds zero role-specific route tables.
///
/// - Flat white bar, [contentHeight] (60dp) + bottom safe-area inset, hairline
///   top border — no raised circle overlapping the content edge.
/// - The selected tab is a soft Sakura pill wrapping icon + label; other tabs
///   stay neutral grey.
/// - Equal-width >= 48dp tap targets, reduced-motion snap and large-text growth.
class SakuraBottomNavigation extends StatelessWidget {
  const SakuraBottomNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.activeIconColor = AppColors.brandPrimaryPressed,
    this.inactiveIconColor = AppColors.textSecondary,
    this.activeLabelColor = AppColors.brandPrimaryPressed,
    this.inactiveLabelColor = AppColors.textSecondary,
    this.activePillColor = AppColors.brandSoft,
    this.backgroundColor = AppColors.surface,
    this.borderColor = AppColors.border,
    super.key,
  }) : assert(destinations.length >= 2),
       assert(selectedIndex >= 0 && selectedIndex < destinations.length);

  /// Visible bar height above the bottom safe-area inset.
  static const double contentHeight = 60;

  final List<RikiNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Color activeIconColor;
  final Color inactiveIconColor;
  final Color activeLabelColor;
  final Color inactiveLabelColor;
  final Color activePillColor;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scaledLabelSize = textScaler.scale(11);
    final largeText = scaledLabelSize >= 17;
    final navigationHeight = largeText
        ? 84.0
        : contentHeight + (scaledLabelSize - 11).clamp(0.0, 6.0) * 2;
    final safeAreaBottom = MediaQuery.paddingOf(context).bottom;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: safeAreaBottom),
        child: SizedBox(
          height: navigationHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List<Widget>.generate(destinations.length, (index) {
              return Expanded(
                child: _NavigationTabItem(
                  destination: destinations[index],
                  isSelected: index == selectedIndex,
                  largeText: largeText,
                  reduceMotion: reduceMotion,
                  activeIconColor: activeIconColor,
                  inactiveIconColor: inactiveIconColor,
                  activeLabelColor: activeLabelColor,
                  inactiveLabelColor: inactiveLabelColor,
                  activePillColor: activePillColor,
                  onPressed: () => onDestinationSelected(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Destination metadata container consumed by [SakuraBottomNavigation].
class RikiNavigationDestination {
  const RikiNavigationDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.tooltip,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? tooltip;
  final int badgeCount;
}

class _NavigationTabItem extends StatelessWidget {
  const _NavigationTabItem({
    required this.destination,
    required this.isSelected,
    required this.largeText,
    required this.reduceMotion,
    required this.activeIconColor,
    required this.inactiveIconColor,
    required this.activeLabelColor,
    required this.inactiveLabelColor,
    required this.activePillColor,
    required this.onPressed,
  });

  final RikiNavigationDestination destination;
  final bool isSelected;
  final bool largeText;
  final bool reduceMotion;
  final Color activeIconColor;
  final Color inactiveIconColor;
  final Color activeLabelColor;
  final Color inactiveLabelColor;
  final Color activePillColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final iconColor = isSelected ? activeIconColor : inactiveIconColor;
    final labelColor = isSelected ? activeLabelColor : inactiveLabelColor;

    return Semantics(
      key: ValueKey<String>('bottom_navigation_item_${destination.label}'),
      button: true,
      selected: isSelected,
      label: destination.tooltip ?? destination.label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onPressed,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          splashColor: AppColors.brandTint.withValues(alpha: 0.4),
          child: Center(
            child: AnimatedContainer(
              key: isSelected
                  ? const ValueKey<String>('sakura_floating_active_indicator')
                  : null,
              duration: duration,
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: largeText ? 2 : 4,
              ),
              constraints: const BoxConstraints(minWidth: 56),
              decoration: BoxDecoration(
                color: isSelected
                    ? activePillColor
                    : activePillColor.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        isSelected ? destination.selectedIcon : destination.icon,
                        color: iconColor,
                        size: largeText ? 20 : 22,
                      ),
                      if (destination.badgeCount > 0)
                        Positioned(
                          top: -5,
                          right: -12,
                          child: Transform.scale(
                            scale: 0.78,
                            child: RikiCountBadge(count: destination.badgeCount),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTypography.badgeText.copyWith(
                      color: labelColor,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
