import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:vesperium/data/settings/preferences_settings_repository.dart';
import 'package:vesperium/domain/settings/game_settings.dart';

void main() {
  void storeHolds(Map<String, Object> data) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(data);
  }

  test('gives defaults on first launch', () async {
    storeHolds({});
    expect(await PreferencesSettingsRepository().load(), GameSettings());
  });

  test('every setting survives a restart', () async {
    storeHolds({});
    final saved = GameSettings(
      ambienceVolume: 0.25,
      effectsVolume: 0.5,
      muted: true,
      textSize: TextSize.extraLarge,
      reduceMotion: true,
      showObjects: true,
      instantText: true,
      highContrast: true,
      vibration: false,
    );
    await PreferencesSettingsRepository().save(saved);

    // A new repository stands in for a new launch.
    expect(await PreferencesSettingsRepository().load(), saved);
  });

  test('out-of-range and unknown values are made safe', () async {
    storeHolds({
      'settings.ambience_volume': 40.0,
      'settings.text_size': 'gigantic',
    });
    final settings = await PreferencesSettingsRepository().load();
    expect(settings.ambienceVolume, 1);
    expect(settings.textSize, TextSize.standard);
  });
}
