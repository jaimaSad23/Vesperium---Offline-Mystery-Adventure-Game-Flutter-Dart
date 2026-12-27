import 'package:vesperium/domain/engine/game_state.dart';

/// A question about the state of the game. Later phases add more kinds.
sealed class Condition {
  const Condition();

  bool isMet(GameState state) => switch (this) {
    Always() => true,
    HasItem(:final id) => state.items.contains(id),
    HasClue(:final id) => state.clues.contains(id),
    HasFlag(:final id) => state.flags.contains(id),
    HasLink(:final id) => state.links.contains(id),
    HasSolved(:final id) => state.isSolved(id),
    HasSeen(:final id) => state.seenScenes.contains(id),
    HasDecided(:final id, option: null) => state.decisions.containsKey(id),
    HasDecided(:final id, :final option) => state.decisions[id] == option,
    Not(:final condition) => !condition.isMet(state),
    AllOf(:final conditions) => conditions.every((it) => it.isMet(state)),
    AnyOf(:final conditions) => conditions.any((it) => it.isMet(state)),
  };

  /// This condition and all those inside it.
  Iterable<Condition> get parts sync* {
    yield this;
    switch (this) {
      case Not(:final condition):
        yield* condition.parts;
      case AllOf(:final conditions) || AnyOf(:final conditions):
        for (final condition in conditions) {
          yield* condition.parts;
        }
      case Always() ||
          HasItem() ||
          HasClue() ||
          HasFlag() ||
          HasLink() ||
          HasSolved() ||
          HasSeen() ||
          HasDecided():
        break;
    }
  }
}

final class Always extends Condition {
  const Always();
}

final class HasItem extends Condition {
  const HasItem(this.id);
  final String id;
}

final class HasClue extends Condition {
  const HasClue(this.id);
  final String id;
}

final class HasFlag extends Condition {
  const HasFlag(this.id);
  final String id;
}

/// Whether the player has made a connection in the journal.
final class HasLink extends Condition {
  const HasLink(this.id);
  final String id;
}

final class HasSolved extends Condition {
  const HasSolved(this.id);
  final String id;
}

/// Whether a scene has been played to its end.
final class HasSeen extends Condition {
  const HasSeen(this.id);
  final String id;
}

/// Whether a decision has been made, and as [option] if one is given.
final class HasDecided extends Condition {
  const HasDecided(this.id, [this.option]);
  final String id;
  final String? option;
}

final class Not extends Condition {
  const Not(this.condition);
  final Condition condition;
}

final class AllOf extends Condition {
  const AllOf(this.conditions);
  final List<Condition> conditions;
}

final class AnyOf extends Condition {
  const AnyOf(this.conditions);
  final List<Condition> conditions;
}
