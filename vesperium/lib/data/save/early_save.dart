import 'package:shared_preferences/shared_preferences.dart';

/// Where versions before 0.9 kept the game. Read once, so that nobody loses
/// their place, and removed as soon as the game is safe in a file.
class EarlySave {
  static const String key = 'save.current';

  final SharedPreferencesAsync _store = SharedPreferencesAsync();

  Future<String?> read() => _store.getString(key);

  Future<void> remove() => _store.remove(key);
}
