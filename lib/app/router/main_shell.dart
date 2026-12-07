import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/app/router/navigation_configuration.dart';
import 'package:rikipath_mobile/app/router/riki_path_app_shell.dart';

class MainShell extends StatelessWidget {
  const MainShell({
    required this.navigationShell,
    this.currentLocation,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  /// Current matched location; nested detail routes hide the bottom bar.
  final String? currentLocation;

  @override
  Widget build(BuildContext context) {
    return RikiPathAppShell(
      navigationShell: navigationShell,
      currentLocation: currentLocation,
      configuration: LearnerNavigationConfiguration.instance,
    );
  }
}
