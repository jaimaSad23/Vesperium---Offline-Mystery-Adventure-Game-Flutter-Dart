import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

import '../helpers/app_harness.dart';

void main() {
  double textScaleOf(WidgetTester tester, String text) {
    final context = tester.element(find.text(text));
    return MediaQuery.textScalerOf(context).scale(10) / 10;
  }

  testWidgets('text size changes at once and is saved', (tester) async {
    final repository = FakeSettingsRepository(stillSettings);
    await openMenu(tester, repository);
    await tapText(tester, 'Settings');
    expect(textScaleOf(tester, 'Ambience'), closeTo(1, 0.001));

    await tapText(tester, 'Extra large');
    expect(textScaleOf(tester, 'Ambience'), closeTo(1.4, 0.001));
    expect(repository.stored.textSize, TextSize.extraLarge);
  });

  testWidgets('phone and game text sizes combine, up to double', (
    tester,
  ) async {
    final repository = FakeSettingsRepository(
      stillSettings.copyWith(textSize: TextSize.extraLarge),
    );
    await openMenu(tester, repository, textScale: 1.8);
    expect(textScaleOf(tester, 'Settings'), closeTo(2, 0.001));
  });

  testWidgets('switches save', (tester) async {
    final repository = FakeSettingsRepository(stillSettings);
    await openMenu(tester, repository);
    await tapText(tester, 'Settings');
    await tapText(tester, 'Mute all sound');
    await tapText(tester, 'Show objects');
    expect(repository.stored.muted, isTrue);
    expect(repository.stored.showObjects, isTrue);
    expect(repository.stored.reduceMotion, isTrue);
  });

  testWidgets('dragging a volume slider saves once, at the end', (
    tester,
  ) async {
    final repository = FakeSettingsRepository(stillSettings);
    await openMenu(tester, repository);
    await tapText(tester, 'Settings');

    await tester.drag(find.byType(Slider).first, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(repository.stored.ambienceVolume, 0);
    expect(repository.saves, 1);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('turning on reduced motion stops the dust', (tester) async {
    final repository = FakeSettingsRepository();
    await startApp(tester, repository);
    await tester.pump(VesperiumMotion.titleCard);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('Reduce motion'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Reduce motion'));

    // Times out if anything is still moving.
    await tester.pumpAndSettle();
    expect(repository.stored.reduceMotion, isTrue);
  });
}
