/// The six rooms of chapter one.
///
/// [key] is written to content and save files, so a key must never change
/// after release. The Dart names can be renamed freely.
enum RoomId {
  vestibule('vestibule'),
  readingRoom('reading_room'),
  catalogueRoom('catalogue_room'),
  bindery('bindery'),
  study('study'),
  seventhFloor('seventh_floor');

  const RoomId(this.key);

  final String key;

  /// Returns the room for [key], or null if no such room exists.
  static RoomId? tryParse(String key) {
    for (final room in values) {
      if (room.key == key) return room;
    }
    return null;
  }
}
