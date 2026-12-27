/// Where the current game is kept between launches, as text.
abstract interface class SaveRepository {
  /// Null when there is no saved game.
  Future<String?> read();
  Future<void> write(String save);
}
