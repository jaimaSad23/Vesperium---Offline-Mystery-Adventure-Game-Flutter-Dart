import 'package:shared_preferences/shared_preferences.dart';
import 'package:vesperium/data/save/save_repository.dart';

/// A simple save, so that progress survives while the game is being built.
///
/// Phase 8 replaces this class with verified files and a backup.
final class PreferencesSaveRepository implements SaveRepository {
  static const String _key = 'save.current';

  final SharedPreferencesAsync _store = SharedPreferencesAsync();

  @override
  Future<String?> read() => _store.getString(_key);

  @override
  Future<void> write(String save) => _store.setString(_key, save);
}
