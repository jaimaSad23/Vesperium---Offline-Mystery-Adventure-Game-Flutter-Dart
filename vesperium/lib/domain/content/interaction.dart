import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/engine/game_state.dart';

/// One thing that can be said, when it applies, and what follows from it.
final class Interaction {
  const Interaction({
    required this.text,
    this.when = const Always(),
    this.effects = const [],
  });

  final String text;
  final Condition when;
  final List<Effect> effects;
}

extension FirstThatApplies on List<Interaction> {
  Interaction? firstFor(GameState state) {
    for (final interaction in this) {
      if (interaction.when.isMet(state)) return interaction;
    }
    return null;
  }
}
