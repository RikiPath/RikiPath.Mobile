import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/app_routes.dart';
import 'package:rikipath_mobile/app/router/navigation_configuration.dart';

void main() {
  test('learner bottom navigation shows only on the five root tab routes', () {
    const configuration = LearnerNavigationConfiguration.instance;

    expect(configuration.showsNavigationOnlyOnRootRoutes, isTrue);
    for (final route in LearnerNavigationConfiguration.tabRoutes) {
      expect(configuration.showsNavigationAt(route), isTrue, reason: route);
      expect(
        configuration.showsNavigationAt('$route/'),
        isTrue,
        reason: '$route/',
      );
    }

    // Level-2 detail screens own a back button and the full height.
    expect(configuration.showsNavigationAt(AppRoutes.learnRoadmap), isFalse);
    expect(
      configuration.showsNavigationAt(AppRoutes.profileSubscriptions),
      isFalse,
    );

    // Unknown location keeps the bar rather than stranding the learner.
    expect(configuration.showsNavigationAt(null), isTrue);
  });
}
