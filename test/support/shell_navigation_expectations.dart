import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rikipath_mobile/core/widgets/riki_bottom_navigation_bar.dart';

/// Asserts the learner stays inside shell branch [index].
///
/// Root tab routes show the bottom navigation with [index] selected; level-2
/// detail routes hide it (the detail screen owns a back button), so only the
/// shell branch is checked there.
void expectShellBranch(WidgetTester tester, int index) {
  final shell = tester.widget<StatefulNavigationShell>(
    find.byType(StatefulNavigationShell),
  );
  expect(shell.currentIndex, index);
  final navigation = find.byType(SakuraBottomNavigation);
  if (navigation.evaluate().isNotEmpty) {
    expect(tester.widget<SakuraBottomNavigation>(navigation).selectedIndex, index);
  }
}
