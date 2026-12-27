import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/domain/settings/game_settings.dart';

import '../helpers/app_harness.dart';

void main() {
  test('loads what was stored', () async {
    final stored = GameSettings(muted: true);
    final controller = SettingsController(FakeSettingsRepository(stored));
    await controller.load();
    expect(controller.value, stored);
  });

  test('update notifies once and saves', () async {
    final repository = FakeSettingsRepository();
    final controller = SettingsController(repository);
    var notices = 0;
    controller.addListener(() => notices++);

    final next = GameSettings(textSize: TextSize.large);
    await controller.update(next);

    expect(notices, 1);
    expect(repository.stored, next);
  });

  test('preview shows a value without saving it', () {
    final repository = FakeSettingsRepository();
    final controller = SettingsController(repository);
    controller.preview(GameSettings(ambienceVolume: 0.1));
    expect(controller.value.ambienceVolume, 0.1);
    expect(repository.saves, 0);
  });

  test('quick changes are saved in order', () async {
    final repository = FakeSettingsRepository();
    final controller = SettingsController(repository);
    await Future.wait([
      controller.update(GameSettings(ambienceVolume: 0.2)),
      controller.update(GameSettings(ambienceVolume: 0.9)),
    ]);
    expect(repository.saves, 2);
    expect(repository.stored.ambienceVolume, 0.9);
  });

  test('a storage failure keeps the game usable', () async {
    final repository = FakeSettingsRepository()..broken = true;
    final controller = SettingsController(repository);
    await controller.load();
    expect(controller.value, GameSettings());

    await controller.update(GameSettings(muted: true));
    expect(controller.value.muted, isTrue);
  });
}
