import 'package:flutter/material.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/core/widgets/riki_bottom_navigation_bar.dart';
import 'package:rikipath_mobile/l10n/generated/app_localizations.dart';

/// Role-specific bottom navigation specification consumed by [RikiPathAppShell]
/// and [SakuraBottomNavigation].
abstract class RikiPathNavigationConfiguration {
  const RikiPathNavigationConfiguration();

  /// Ordered shell branch routes corresponding 1:1 with the destinations.
  List<String> get routes;

  /// Optional test/automation key applied to [SakuraBottomNavigation].
  Key? get bottomNavigationKey;

  /// Localized destinations for the active role.
  List<RikiNavigationDestination> destinations(AppLocalizations l10n);

  bool containsRoute(String location) => routes.contains(location);

  /// When `true`, the bottom navigation is shown only on the root tab routes
  /// and hidden on every nested detail route (which owns a back button).
  bool get showsNavigationOnlyOnRootRoutes => false;

  /// Whether the bottom navigation should be visible at [location].
  bool showsNavigationAt(String? location) {
    if (!showsNavigationOnlyOnRootRoutes || location == null) return true;
    var normalized = location;
    while (normalized.length > 1 && normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return routes.contains(normalized);
  }
}

/// Learner 5-tab navigation configuration (Trang chủ, Học tập, Luyện tập, Sổ tay, Cá nhân).
class LearnerNavigationConfiguration extends RikiPathNavigationConfiguration {
  const LearnerNavigationConfiguration();

  static const instance = LearnerNavigationConfiguration();

  static const int tabCount = 5;

  static const List<String> tabRoutes = <String>[
    AppRoutes.home,
    AppRoutes.learn,
    AppRoutes.practice,
    AppRoutes.notebook,
    AppRoutes.profile,
  ];

  static List<RikiNavigationDestination> buildDestinations(
    AppLocalizations l10n, {
    int learnBadgeCount = 0,
    int practiceBadgeCount = 0,
  }) => <RikiNavigationDestination>[
    RikiNavigationDestination(
      label: l10n.navigationHome,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    RikiNavigationDestination(
      label: l10n.navigationLearn,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      badgeCount: learnBadgeCount,
    ),
    RikiNavigationDestination(
      label: l10n.navigationPractice,
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz,
      badgeCount: practiceBadgeCount,
    ),
    RikiNavigationDestination(
      label: l10n.navigationNotebook,
      icon: Icons.style_outlined,
      selectedIcon: Icons.style,
    ),
    RikiNavigationDestination(
      label: l10n.navigationProfile,
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  List<String> get routes => tabRoutes;

  @override
  Key? get bottomNavigationKey => const Key('learner_bottom_navigation_bar');

  @override
  bool get showsNavigationOnlyOnRootRoutes => true;

  @override
  List<RikiNavigationDestination> destinations(AppLocalizations l10n) =>
      buildDestinations(l10n);
}
