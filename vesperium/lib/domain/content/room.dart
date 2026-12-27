import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/condition.dart';

/// A rectangle on the 2000 x 900 scene canvas.
final class HitArea {
  const HitArea(this.x, this.y, this.width, this.height);

  final double x;
  final double y;
  final double width;
  final double height;

  double get right => x + width;
  double get bottom => y + height;
  double get centreX => x + width / 2;
  double get centreY => y + height / 2;

  bool overlaps(HitArea other) =>
      x < other.right &&
      other.x < right &&
      y < other.bottom &&
      other.y < bottom;
}

/// Something in a room that can be touched.
sealed class RoomObject {
  const RoomObject({required this.id, required this.label, required this.area});

  /// Unique within its room.
  final String id;

  /// What a screen reader says, and the heading when it is examined.
  final String label;
  final HitArea area;
}

/// An object that can be looked at. The first interaction that applies is used.
final class ExaminableObject extends RoomObject {
  const ExaminableObject({
    required super.id,
    required super.label,
    required super.area,
    required this.interactions,
  });

  final List<Interaction> interactions;
}

/// A way into another room.
final class RoomExit extends RoomObject {
  const RoomExit({
    required super.id,
    required super.label,
    required super.area,
    required this.to,
    this.opens = const Always(),
    this.closed = const [],
  });

  final RoomId to;

  /// What must be true before the door can be used.
  final Condition opens;

  /// What the player finds until then. The first that applies is used.
  final List<Interaction> closed;
}

final class Room {
  Room({
    required this.id,
    required this.title,
    required Iterable<RoomObject> objects,
    Iterable<Interaction> arrivals = const [],
  }) : objects = List.unmodifiable(objects),
       arrivals = List.unmodifiable(arrivals);

  final RoomId id;
  final String title;
  final List<RoomObject> objects;

  /// What may happen on walking in. The first that applies is used.
  final List<Interaction> arrivals;

  Iterable<RoomExit> get exits => objects.whereType<RoomExit>();
}
