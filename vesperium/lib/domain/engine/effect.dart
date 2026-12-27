/// A lasting result of something the player did.
sealed class Effect {
  const Effect(this.id);

  /// The item, clue, flag, puzzle, scene or decision concerned.
  final String id;
}

final class AddItem extends Effect {
  const AddItem(super.id);
}

final class AddClue extends Effect {
  const AddClue(super.id);
}

/// Puts a puzzle in front of the player.
final class OpenPuzzle extends Effect {
  const OpenPuzzle(super.id);
}

/// Marks a puzzle that is played with items as solved.
final class SolvePuzzle extends Effect {
  const SolvePuzzle(super.id);
}

/// Begins a scene.
final class PlayScene extends Effect {
  const PlayScene(super.id);
}

/// Settles a decision for good. The first [option] chosen stands.
final class Decide extends Effect {
  const Decide(super.id, this.option);
  final String option;
}

final class SetFlag extends Effect {
  const SetFlag(super.id);
}
