import 'package:vesperium/domain/content/interaction.dart';

/// Something the player can carry.
final class Item {
  const Item({
    required this.id,
    required this.name,
    required this.looks,
    required this.refusal,
  });

  final String id;
  final String name;

  /// What the player sees on inspecting it. The first that applies is used.
  final List<Interaction> looks;

  /// What is said when it is used on something it has nothing to do with.
  final String refusal;
}

/// What happens when an item is used on an object or with another item.
final class ItemUse {
  const ItemUse({
    required this.item,
    required this.on,
    required this.interactions,
  });

  final String item;

  /// An object, as `room.object`, or the ID of another item.
  final String on;
  final List<Interaction> interactions;

  /// Items can be combined in either order.
  bool concerns(String usedItem, String target) =>
      (usedItem == item && target == on) ||
      (usedItem == on && target == item);
}
