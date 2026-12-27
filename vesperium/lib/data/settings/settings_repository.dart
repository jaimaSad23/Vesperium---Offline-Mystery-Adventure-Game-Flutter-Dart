import 'package:vesperium/domain/settings/game_settings.dart';

/// Where settings are kept between launches.
abstract interface class SettingsRepository {
  Future<GameSettings> load();
  Future<void> save(GameSettings settings);
}
