import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/room_id.dart';

void main() {
  test('keys match the approved design and stay stable', () {
    expect(RoomId.values.map((room) => room.key), [
      'vestibule',
      'reading_room',
      'catalogue_room',
      'bindery',
      'study',
      'seventh_floor',
    ]);
  });

  test('every key parses back to its room', () {
    for (final room in RoomId.values) {
      expect(RoomId.tryParse(room.key), room);
    }
  });

  test('an unknown key gives null', () {
    expect(RoomId.tryParse('eighth_floor'), isNull);
  });
}
