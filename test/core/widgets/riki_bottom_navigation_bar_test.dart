import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/router/navigation_configuration.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/localization/localization.dart';
import 'package:rikipath_mobile/core/widgets/riki_bottom_navigation_bar.dart';

const List<String> _learnerLabels = <String>[
  'Trang chủ',
  'Học tập',
  'Luyện tập',
  'Sổ tay',
  'Cá nhân',
];

void main() {
  testWidgets('renders all five approved learner destinations', (tester) async {
    await _pumpNavigation(tester, selectedIndex: 0);

    expect(LearnerNavigationConfiguration.tabCount, _learnerLabels.length);
    for (final label in _learnerLabels) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('flat bar: 60dp tall, white surface and hairline top border', (
    tester,
  ) async {
    await _pumpNavigation(tester, selectedIndex: 0);

    expect(
      tester.getSize(find.byType(RikiBottomNavigationBar)).height,
      SakuraBottomNavigation.contentHeight,
    );
    final surface = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(RikiBottomNavigationBar),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final decoration = surface.decoration as BoxDecoration;
    expect(decoration.color, AppColors.surface);
    expect(decoration.border, const Border(top: BorderSide(color: AppColors.border)));
    expect(decoration.boxShadow, isNull);
    // No raised circle or custom-painted notch over the content edge.
    expect(
      find.descendant(
        of: find.byType(RikiBottomNavigationBar),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('selected tab is a soft pill with brand label; others stay grey', (
    tester,
  ) async {
    await _pumpNavigation(tester, selectedIndex: 2);

    final semantics = tester.widget<Semantics>(
      find.byKey(const ValueKey<String>('bottom_navigation_item_Luyện tập')),
    );
    expect(semantics.properties.selected, isTrue);
    expect(find.byIcon(Icons.quiz), findsOneWidget);
    expect(find.byIcon(Icons.quiz_outlined), findsNothing);

    final pill = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey<String>('sakura_floating_active_indicator')),
    );
    final pillDecoration = pill.decoration! as BoxDecoration;
    expect(pillDecoration.color, AppColors.brandSoft);

    final activeLabel = tester.widget<Text>(find.text('Luyện tập'));
    expect(activeLabel.style!.color, AppColors.brandPrimaryPressed);
    expect(activeLabel.style!.fontWeight, FontWeight.w600);
    final inactiveLabel = tester.widget<Text>(find.text('Trang chủ'));
    expect(inactiveLabel.style!.color, AppColors.textSecondary);
    expect(
      find.byKey(const ValueKey<String>('sakura_floating_active_indicator')),
      findsOneWidget,
    );
  });

  testWidgets('destinations keep equal width and >= 48dp tap targets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpNavigation(tester, selectedIndex: 0);

    final sizes = _learnerLabels
        .map(
          (label) => tester.getSize(
            find.byKey(ValueKey<String>('bottom_navigation_item_$label')),
          ),
        )
        .toList();
    expect(sizes.map((s) => s.width).toSet(), hasLength(1));
    for (final size in sizes) {
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('bottom safe-area inset is added below the 60dp bar', (
    tester,
  ) async {
    await _pumpNavigation(tester, selectedIndex: 0, bottomInset: 24);
    expect(tester.getSize(find.byType(RikiBottomNavigationBar)).height, 84);
    expect(tester.takeException(), isNull);
  });

  for (final width in <double>[360, 393, 412]) {
    testWidgets('stays bounded at ${width}dp with 2x labels', (tester) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpNavigation(tester, selectedIndex: 4, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(RikiBottomNavigationBar)).height, 84);
      final pill = tester.getRect(
        find.byKey(const ValueKey<String>('sakura_floating_active_indicator')),
      );
      final bar = tester.getRect(find.byType(RikiBottomNavigationBar));
      expect(pill.right, lessThanOrEqualTo(width));
      expect(pill.top, greaterThanOrEqualTo(bar.top));
      expect(pill.bottom, lessThanOrEqualTo(bar.bottom));
    });
  }

  testWidgets('bar grows slightly before labels overflow at 1.3x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpNavigation(tester, selectedIndex: 3, textScale: 1.3);

    expect(
      tester.getSize(find.byType(RikiBottomNavigationBar)).height,
      greaterThan(SakuraBottomNavigation.contentHeight),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('destination tap reports its index', (tester) async {
    int? selected;
    await _pumpNavigation(
      tester,
      selectedIndex: 0,
      onDestinationSelected: (index) => selected = index,
    );

    await tester.tap(find.text('Cá nhân'));
    expect(selected, 4);
  });

  testWidgets('renders concise Japanese destination labels', (tester) async {
    await _pumpNavigation(tester, selectedIndex: 0, locale: const Locale('ja'));

    for (final label in <String>['ホーム', '学習', '練習', 'ノート', 'マイページ']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion switches the pill without animation', (
    tester,
  ) async {
    await _pumpNavigation(tester, selectedIndex: 0, disableAnimations: true);
    await _pumpNavigation(tester, selectedIndex: 4, disableAnimations: true);

    final pill = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey<String>('sakura_floating_active_indicator')),
    );
    expect(pill.duration, Duration.zero);
    expect(
      tester
          .widget<Semantics>(
            find.byKey(const ValueKey<String>('bottom_navigation_item_Cá nhân')),
          )
          .properties
          .selected,
      isTrue,
    );
  });

  testWidgets('each tab shows exactly one icon while switching quickly', (
    tester,
  ) async {
    const icons = <(IconData, IconData)>[
      (Icons.home_outlined, Icons.home),
      (Icons.menu_book_outlined, Icons.menu_book),
      (Icons.quiz_outlined, Icons.quiz),
      (Icons.style_outlined, Icons.style),
      (Icons.person_outline, Icons.person),
    ];

    void expectOneIconPerTab(int selected) {
      for (var i = 0; i < icons.length; i++) {
        final (outlined, filled) = icons[i];
        expect(
          find.byIcon(filled),
          i == selected ? findsOneWidget : findsNothing,
        );
        expect(
          find.byIcon(outlined),
          i == selected ? findsNothing : findsOneWidget,
        );
      }
    }

    for (final index in <int>[0, 2, 4, 1, 3, 0]) {
      await _pumpNavigation(tester, selectedIndex: index);
      await tester.pump(const Duration(milliseconds: 40));
      expectOneIconPerTab(index);
    }
    await tester.pumpAndSettle();
    expectOneIconPerTab(0);
  });

  testWidgets('badge counts render on inactive destinations', (tester) async {
    await _pumpNavigation(
      tester,
      selectedIndex: 0,
      destinationsBuilder: (context) =>
          LearnerNavigationConfiguration.buildDestinations(
            context.l10n,
            practiceBadgeCount: 3,
          ),
    );
    expect(find.text('3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpNavigation(
  WidgetTester tester, {
  required int selectedIndex,
  ValueChanged<int>? onDestinationSelected,
  List<RikiNavigationDestination> Function(BuildContext context)?
  destinationsBuilder,
  Locale locale = const Locale('vi'),
  double textScale = 1,
  bool disableAnimations = false,
  double bottomInset = 0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
            padding: EdgeInsets.only(bottom: bottomInset),
          ),
          child: Scaffold(
            bottomNavigationBar: RikiBottomNavigationBar(
              destinations:
                  destinationsBuilder?.call(context) ??
                  LearnerNavigationConfiguration.buildDestinations(
                    context.l10n,
                  ),
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected ?? (_) {},
            ),
          ),
        ),
      ),
    ),
  );
}
