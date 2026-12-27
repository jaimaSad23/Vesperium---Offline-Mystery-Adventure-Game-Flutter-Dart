import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/solutions.dart';

/// Looks for a way to get stuck, by playing without a plan.
void main() {
  late GameContent content;
  late GameEngine engine;

  setUpAll(() async {
    content = await diskContent().load();
    engine = GameEngine(content);
  });

  /// Answers at random until the scene is over.
  GameState listen(GameState from, Random random) {
    var state = from;
    for (var step = 0; state.scene != null; step++) {
      expect(step, lessThan(800), reason: 'the scene must end');
      final moment = engine.momentIn(state)!;
      final GameAction action;
      if (moment.choices.isEmpty) {
        action = const AdvanceScene();
      } else {
        final choices = moment.choices;
        action = ChooseAnswer(choices[random.nextInt(choices.length)].id);
      }
      final result = engine.apply(state, action);
      expect(result.isAllowed, isTrue);
      state = result.state;
    }
    return state;
  }

  /// Does one thing at random. An opened puzzle is solved [will] of the time.
  GameState wander(GameState from, Random random, double will) {
    final objects = content.rooms[from.room].objects;
    final object = objects[random.nextInt(objects.length)];
    if (random.nextDouble() < 0.2) {
      final item = from.items[random.nextInt(from.items.length)];
      return listen(
        engine.apply(from, UseItemOnObject(item, object.id)).state,
        random,
      );
    }
    final result = engine.apply(from, Touch(object.id));
    var state = result.state;
    final opened = result.opened;
    if (opened != null &&
        !state.isSolved(opened) &&
        random.nextDouble() < will) {
      state = engine.apply(state, ResetPuzzle(opened)).state;
      for (final move in solutionOf(content.puzzles[opened]!)) {
        state = engine.apply(state, PlayMove(opened, move)).state;
      }
      expect(state.isSolved(opened), isTrue, reason: opened);
    }
    return listen(state, random);
  }

  test('whatever is done first, the chapter can always be finished', () {
    final endings = <String>{};
    for (var seed = 0; seed < 200; seed++) {
      final random = Random(seed);
      var state = engine.newGame;
      for (var i = random.nextInt(300); i > 0; i--) {
        state = wander(state, random, random.nextDouble());
      }
      for (var i = 0; state.ending == null; i++) {
        expect(i, lessThan(60000), reason: 'game $seed is stuck');
        state = wander(state, random, 1);
      }
      endings.add(state.ending!);
      expect(
        content.puzzles.keys.where((id) => !state.isSolved(id)),
        isEmpty,
        reason: 'game $seed ended too early',
      );
    }
    expect(endings, content.endings.keys.toSet());
  });
}
