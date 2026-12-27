import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/puzzle_solver.dart';

void main() {
  late GameContent content;
  late GameEngine engine;

  setUpAll(() async {
    content = await diskContent().load();
    engine = GameEngine(content);
  });

  GameState play(GameState state, List<GameAction> actions) {
    for (final action in actions) {
      final result = engine.apply(state, action);
      expect(result.isAllowed, isTrue, reason: '$action');
      state = result.state;
    }
    return state;
  }

  /// Plays the shortest solution, and returns what the last move brought.
  Transition solve(GameState state, String puzzleId) {
    final map = PuzzleMap(content.puzzles[puzzleId]!.rules);
    late Transition result;
    for (final move in map.pathTo(map.solutions.single)) {
      result = engine.apply(state, PlayMove(puzzleId, move));
      expect(result.isAllowed, isTrue);
      state = result.state;
    }
    expect(result.solved, puzzleId);
    expect(result.text, content.puzzles[puzzleId]!.success);
    return result;
  }

  const toWarmLetter = [
    Touch('coat'),
    UseItemOnObject('matches', 'desk_lamp'),
    UseItemOnObject('invitation', 'desk_lamp'),
  ];

  test('the first act can be played from the letter to the last word', () {
    var state = play(engine.newGame, toWarmLetter);

    // The clock waits for the card.
    expect(engine.apply(state, const Touch('clock')).opened, isNull);
    state = play(state, const [Touch('lamp_card')]);
    final clock = engine.apply(state, const Touch('clock'));
    expect(clock.opened, 'P02');

    // The doors wait for the clock.
    final shut = engine.apply(clock.state, const Touch('reading_room'));
    expect(shut.state.room, RoomId.vestibule);
    expect(shut.text, contains('not ticking'));
    state = play(solve(clock.state, 'P02').state, const [
      Touch('reading_room'),
    ]);
    expect(state.room, RoomId.readingRoom);

    // The lamps wait for the painting; case and panel wait for the lamps.
    expect(engine.apply(state, const Touch('desks')).opened, isNull);
    state = play(state, const [Touch('painting'), Touch('case')]);
    expect(state.clues, isNot(contains('C12')));
    expect(
      play(state, const [Touch('catalogue_room')]).room,
      RoomId.readingRoom,
    );
    final lamps = engine.apply(state, const Touch('desks'));
    expect(lamps.opened, 'P03');
    state = solve(lamps.state, 'P03').state;
    state = play(state, const [Touch('case')]);
    expect(state.clues, contains('C12'));

    // The page changes once the lamps burn.
    state = play(state, const [Touch('lectern')]);
    expect(state.clues, contains('C11'));
    final page = engine.apply(state, const Touch('lectern'));
    expect(page.opened, 'P04');
    final end = solve(page.state, 'P04');
    expect(end.noted, ['C13']);
    expect(
      play(end.state, const [Touch('catalogue_room')]).room,
      RoomId.catalogueRoom,
    );
  });

  group('in any puzzle', () {
    late GameState state;
    const half = PlayMove('P02', PuzzleMove(0, 3));

    setUp(() {
      state = play(engine.newGame, const [
        ...toWarmLetter,
        Touch('lamp_card'),
        Touch('clock'),
      ]);
    });

    test('leaving and coming back keeps the board', () {
      final later = play(state, const [half, Touch('coat'), Touch('clock')]);
      expect(later.puzzles['P02']!.board, [3, 0, 0]);
    });

    test('starting over clears the board and keeps the hints', () {
      final later = play(state, const [
        half,
        AskHint('P02'),
        ResetPuzzle('P02'),
      ]);
      expect(later.puzzles['P02']!.board, [8, 0, 0]);
      expect(later.puzzles['P02']!.hintsRead, 1);
    });

    test('there are three hints, and asking again changes nothing', () {
      final all = play(state, List.filled(3, const AskHint('P02')));
      expect(all.puzzles['P02']!.hintsRead, 3);
      expect(play(all, const [AskHint('P02')]), all);
    });

    test('a wrong answer is answered and costs nothing', () {
      final result = engine.apply(state, const PlayMove('P02', PuzzleMove(2)));
      expect(result.text, content.puzzles['P02']!.replies['wrong']);
      expect(result.state, state);
    });

    test('nothing can be done once it is solved, or before it is met', () {
      final solved = solve(state, 'P02').state;
      for (final (from, action) in [
        (solved, half),
        (solved, const ResetPuzzle('P02')),
        (solved, const AskHint('P02')),
        (state, const PlayMove('P03', PuzzleMove(1))),
        (state, const AskHint('P04')),
        (state, const AskHint('P99')),
      ]) {
        final result = engine.apply(from, action);
        expect(result.isAllowed, isFalse, reason: '$action');
        expect(result.state, from);
      }
    });
  });
}
