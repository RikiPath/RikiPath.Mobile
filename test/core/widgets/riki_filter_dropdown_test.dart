import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rikipath_mobile/app/theme/app_theme.dart';
import 'package:rikipath_mobile/core/widgets/riki_filter_dropdown.dart';

void main() {
  group('RikiFilterDropdown & RikiFilterGrid', () {
    testWidgets(
      'supports nullable selection & reset back to null without overflow at 320px',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        String? selected;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: RikiFilterGrid(
                    children: [
                      RikiFilterDropdown<String?>(
                        key: const Key('test_intensity_dropdown'),
                        label: 'Cường độ',
                        value: selected,
                        isActive: selected != null,
                        options: const [
                          RikiFilterOption<String?>(
                            key: Key('opt_all'),
                            value: null,
                            label: 'Tất cả',
                          ),
                          RikiFilterOption<String?>(
                            key: Key('opt_light'),
                            value: 'Light',
                            label: 'Nhẹ',
                          ),
                          RikiFilterOption<String?>(
                            key: Key('opt_adv'),
                            value: 'Advanced',
                            label: 'Nâng cao',
                          ),
                        ],
                        onChanged: (next) => setState(() => selected = next),
                      ),
                      RikiFilterDropdown<String?>(
                        key: const Key('test_time_dropdown'),
                        label: 'Khung giờ',
                        value: null,
                        options: const [
                          RikiFilterOption<String?>(
                            value: null,
                            label: 'Mọi giờ',
                          ),
                        ],
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('test_intensity_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('opt_light')).last);
        await tester.pumpAndSettle();
        expect(selected, 'Light');

        await tester.tap(find.byKey(const Key('test_intensity_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('opt_all')).last);
        await tester.pumpAndSettle();
        expect(selected, isNull);
      },
    );
  });
}
