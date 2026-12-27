/// Where the current game is kept between launches, as text.
///
/// It knows nothing of what a save means. Whether one can be used is decided
/// by whoever reads it.
abstract interface class SaveRepository {
  /// The latest save, or null when there is none.
  Future<String?> read();

  /// The save before the latest, or null when there is none.
  Future<String?> readBackup();

  /// Keeps [save] as the latest. The one it replaces becomes the backup.
  Future<void> write(String save);

  /// Moves saves that cannot be used out of the way without deleting them:
  /// the latest, and also the backup if [backupToo]. [reason] becomes part
  /// of their names.
  Future<void> setAside(String reason, {required bool backupToo});
}
