import 'package:flutter/foundation.dart';
import 'package:vesperium/data/settings/settings_repository.dart';
import 'package:vesperium/domain/settings/game_settings.dart';

/// Holds the current settings and keeps storage up to date.
///
/// A storage failure is logged and never stops the game: the player keeps
/// the settings for this session.
class SettingsController extends ChangeNotifier {
  SettingsController(this._repository);

  final SettingsRepository _repository;
  GameSettings _value = GameSettings();
  Future<void> _writes = Future<void>.value();

  GameSettings get value => _value;

  Future<void> load() async {
    try {
      _change(await _repository.load());
    } on Object catch (error) {
      debugPrint('Settings could not be loaded; using defaults. $error');
    }
  }

  /// Shows [next] at once without saving it, for use while dragging a slider.
  void preview(GameSettings next) => _change(next);

  /// Shows [next] at once and saves it. Saves run one at a time, in order.
  Future<void> update(GameSettings next) {
    _change(next);
    return _writes = _writes.then((_) => _save(next));
  }

  void _change(GameSettings next) {
    if (next == _value) return;
    _value = next;
    notifyListeners();
  }

  Future<void> _save(GameSettings settings) async {
    try {
      await _repository.save(settings);
    } on Object catch (error) {
      debugPrint('Settings could not be saved. $error');
    }
  }
}
