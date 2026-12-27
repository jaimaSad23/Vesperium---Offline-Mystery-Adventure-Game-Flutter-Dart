import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';

/// Plays the scene in [state] to its end, if there is one. Gives the answers
/// in [answers] where they are offered, each once, and otherwise the last.
GameState endScene(
  GameEngine engine,
  GameState state, [
  List<String> answers = const [],
]) {
  final wanted = [...answers];
  var now = state;
  for (var step = 0; now.scene != null; step++) {
    if (step > 500) throw StateError('The scene does not end.');
    final choices = engine.momentIn(now)!.choices;
    if (choices.isEmpty) {
      now = engine.apply(now, const AdvanceScene()).state;
      continue;
    }
    final next = choices.firstWhere(
      (it) => wanted.contains(it.id),
      orElse: () => choices.last,
    );
    wanted.remove(next.id);
    now = engine.apply(now, ChooseAnswer(next.id)).state;
  }
  return now;
}
