import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/app.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/data/settings/settings_repository.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Keeps settings in memory. Set [broken] to make every call fail.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([GameSettings? stored])
    : stored = stored ?? GameSettings();

  GameSettings stored;
  bool broken = false;
  int saves = 0;

  @override
  Future<GameSettings> load() async {
    if (broken) throw StateError('storage unavailable');
    return stored;
  }

  @override
  Future<void> save(GameSettings settings) async {
    if (broken) throw StateError('storage unavailable');
    saves++;
    stored = settings;
  }
}

/// Settings that keep the scene still, so tests can wait for it to settle.
GameSettings get stillSettings => GameSettings(reduceMotion: true);

/// Starts the app at [size]. It begins on the loading screen.
Future<void> startApp(
  WidgetTester tester,
  FakeSettingsRepository repository, {
  Size size = const Size(914, 411),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final settings = SettingsController(repository);
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    VesperiumApp(settings: settings, prepareArt: () async {}),
  );
}

/// Starts the app and waits for the main menu. Needs [stillSettings].
Future<void> openMenu(
  WidgetTester tester,
  FakeSettingsRepository repository, {
  Size size = const Size(914, 411),
  double textScale = 1,
}) async {
  await startApp(tester, repository, size: size, textScale: textScale);
  await tester.pump(VesperiumMotion.titleCard);
  await tester.pumpAndSettle();
}

/// Scrolls [label] into view, taps it and waits.
Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}
