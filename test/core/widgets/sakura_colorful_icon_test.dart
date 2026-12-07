import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/core/widgets/sakura_colorful_icon.dart';

void main() {
  test('all 25 SakuraColorfulIconType values map to unified vector icons', () {
    expect(SakuraColorfulIconType.values.length, 25);
    expect(
      SakuraColorfulIconType.streak.vectorIcon,
      Icons.local_fire_department_rounded,
    );
    expect(
      SakuraColorfulIconType.trophy.vectorIcon,
      Icons.emoji_events_outlined,
    );
    expect(
      SakuraColorfulIconType.learningGoal.vectorIcon,
      Icons.track_changes_outlined,
    );
    expect(
      SakuraColorfulIconType.placementTest.vectorIcon,
      Icons.assignment_turned_in_outlined,
    );
    expect(
      SakuraColorfulIconType.learningProgress.vectorIcon,
      Icons.insights_outlined,
    );
    expect(
      SakuraColorfulIconType.consultation.vectorIcon,
      Icons.school_outlined,
    );
    expect(
      SakuraColorfulIconType.mentorApplication.vectorIcon,
      Icons.workspace_premium_outlined,
    );
    expect(
      SakuraColorfulIconType.editProfile.vectorIcon,
      Icons.person_outline_rounded,
    );
    expect(
      SakuraColorfulIconType.settings.vectorIcon,
      Icons.settings_outlined,
    );
    expect(SakuraColorfulIconType.logout.vectorIcon, Icons.logout_rounded);
    expect(SakuraColorfulIconType.security.vectorIcon, Icons.shield_outlined);
    expect(
      SakuraColorfulIconType.password.vectorIcon,
      Icons.lock_outline_rounded,
    );
    expect(SakuraColorfulIconType.language.vectorIcon, Icons.language_rounded);
    expect(
      SakuraColorfulIconType.notifications.vectorIcon,
      Icons.notifications_none_rounded,
    );
    for (final type in SakuraColorfulIconType.values) {
      expect(type.vectorIcon, isNot(Icons.circle_outlined));
    }
  });

  testWidgets('SakuraColorfulIcon renders vector icons even if useEmoji is true', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Wrap(
          children: [
            for (final type in SakuraColorfulIconType.values)
              SakuraColorfulIcon(type: type, useEmoji: true),
          ],
        ),
      ),
    );

    expect(find.byType(Icon), findsNWidgets(25));
    expect(find.byType(Text), findsNothing);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsNWidgets(2));
  });

  testWidgets('decorative glyph remains fixed-size at large text scales', (
    tester,
  ) async {
    for (final scale in [1.0, 1.3, 2.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const Scaffold(
              body: Center(
                child: SakuraColorfulIcon(
                  type: SakuraColorfulIconType.learningGoal,
                  size: 34,
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(SakuraColorfulIcon)),
        const Size(34, 34),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
