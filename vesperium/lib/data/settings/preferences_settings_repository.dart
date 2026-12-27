import 'package:shared_preferences/shared_preferences.dart';
import 'package:vesperium/data/settings/settings_repository.dart';
import 'package:vesperium/domain/settings/game_settings.dart';

/// Stores settings on the device with the shared_preferences plugin.
final class PreferencesSettingsRepository implements SettingsRepository {
  static const _ambience = 'settings.ambience_volume';
  static const _effects = 'settings.effects_volume';
  static const _muted = 'settings.muted';
  static const _textSize = 'settings.text_size';
  static const _reduceMotion = 'settings.reduce_motion';
  static const _showObjects = 'settings.show_objects';
  static const _instantText = 'settings.instant_text';
  static const _highContrast = 'settings.high_contrast';
  static const _vibration = 'settings.vibration';

  Future<SharedPreferencesWithCache>? _store;

  Future<SharedPreferencesWithCache> _open() =>
      _store ??= SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {
            _ambience,
            _effects,
            _muted,
            _textSize,
            _reduceMotion,
            _showObjects,
            _instantText,
            _highContrast,
            _vibration,
          },
        ),
      );

  @override
  Future<GameSettings> load() async {
    final store = await _open();
    final defaults = GameSettings();
    return GameSettings(
      ambienceVolume: store.getDouble(_ambience) ?? defaults.ambienceVolume,
      effectsVolume: store.getDouble(_effects) ?? defaults.effectsVolume,
      muted: store.getBool(_muted) ?? defaults.muted,
      textSize: TextSize.fromKey(store.getString(_textSize)),
      reduceMotion: store.getBool(_reduceMotion) ?? defaults.reduceMotion,
      showObjects: store.getBool(_showObjects) ?? defaults.showObjects,
      instantText: store.getBool(_instantText) ?? defaults.instantText,
      highContrast: store.getBool(_highContrast) ?? defaults.highContrast,
      vibration: store.getBool(_vibration) ?? defaults.vibration,
    );
  }

  @override
  Future<void> save(GameSettings settings) async {
    final store = await _open();
    await store.setDouble(_ambience, settings.ambienceVolume);
    await store.setDouble(_effects, settings.effectsVolume);
    await store.setBool(_muted, settings.muted);
    await store.setString(_textSize, settings.textSize.key);
    await store.setBool(_reduceMotion, settings.reduceMotion);
    await store.setBool(_showObjects, settings.showObjects);
    await store.setBool(_instantText, settings.instantText);
    await store.setBool(_highContrast, settings.highContrast);
    await store.setBool(_vibration, settings.vibration);
  }
}
