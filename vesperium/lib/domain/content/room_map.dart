import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_id.dart';

/// All the rooms of the chapter, checked when created.
///
/// Throws an [ArgumentError] naming the fault if a room is missing, an ID
/// repeats, an object is off the visible scene, objects overlap, or a room
/// cannot be reached or left.
final class RoomMap {
  RoomMap(Iterable<Room> rooms)
    : _rooms = {for (final room in rooms) room.id: room} {
    for (final id in RoomId.values) {
      if (!_rooms.containsKey(id)) _fail('${id.key} is missing');
    }
    _rooms.values.forEach(_checkObjects);
    _checkPaths();
  }

  static const RoomId start = RoomId.vestibule;

  /// The part of the scene that every screen shows.
  static const HitArea alwaysVisible = HitArea(200, 0, 1600, 900);

  final Map<RoomId, Room> _rooms;

  Room operator [](RoomId id) => _rooms[id]!;

  Iterable<Room> get rooms => _rooms.values;

  void _checkObjects(Room room) {
    final seen = <RoomObject>[];
    for (final object in room.objects) {
      final name = '${room.id.key}.${object.id}';
      final area = object.area;
      if (area.width <= 0 ||
          area.height <= 0 ||
          area.x < alwaysVisible.x ||
          area.right > alwaysVisible.right ||
          area.y < alwaysVisible.y ||
          area.bottom > alwaysVisible.bottom) {
        _fail('$name is outside the part of the scene every screen shows');
      }
      for (final other in seen) {
        if (other.id == object.id) _fail('$name appears twice');
        if (other.area.overlaps(area)) _fail('$name overlaps ${other.id}');
      }
      seen.add(object);
    }
  }

  void _checkPaths() {
    for (final id in RoomId.values) {
      final reached = _reachableFrom(id);
      for (final other in RoomId.values) {
        if (!reached.contains(other)) {
          _fail('${other.key} cannot be reached from ${id.key}');
        }
      }
    }
  }

  Set<RoomId> _reachableFrom(RoomId id) {
    final reached = {id};
    final waiting = [id];
    while (waiting.isNotEmpty) {
      for (final exit in this[waiting.removeLast()].exits) {
        if (reached.add(exit.to)) waiting.add(exit.to);
      }
    }
    return reached;
  }

  static Never _fail(String fault) => throw ArgumentError('Rooms: $fault.');
}
