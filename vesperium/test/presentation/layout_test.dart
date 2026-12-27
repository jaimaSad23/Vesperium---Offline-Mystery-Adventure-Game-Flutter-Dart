import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_harness.dart';

void main() {
  const screens = {
    'a small 16:9 phone': Size(640, 360),
    'a 20:9 phone': Size(914, 411),
    'a tablet': Size(1280, 800),
  };
  const pages = ['The Invitation', 'Settings', 'Credits'];

  for (final MapEntry(key: name, value: size) in screens.entries) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('nothing overflows on $name at text scale $textScale', (
        tester,
      ) async {
        await openMenu(
          tester,
          FakeSettingsRepository(stillSettings),
          size: size,
          textScale: textScale,
        );
        expect(tester.takeException(), isNull);

        for (final page in pages) {
          await tapText(tester, page);
          expect(tester.takeException(), isNull, reason: page);
          await tester.tap(find.byTooltip('Back'));
          await tester.pumpAndSettle();
        }
      });
    }
  }

  testWidgets('everything touchable is labelled and at least 48 dp', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openMenu(
      tester,
      FakeSettingsRepository(stillSettings),
      size: const Size(1280, 1600),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    for (final page in pages) {
      await tapText(tester, page);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
    semantics.dispose();
  });

  testWidgets('the design gallery opens in debug builds', (tester) async {
    await openMenu(tester, FakeSettingsRepository(stillSettings));
    await tapText(tester, 'Settings');
    await tapText(tester, 'Design gallery');
    expect(find.text('A letter, unsigned.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
