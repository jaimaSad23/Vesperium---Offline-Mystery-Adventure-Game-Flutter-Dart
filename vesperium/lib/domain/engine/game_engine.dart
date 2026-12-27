import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/item_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/domain/story/scene.dart';

/// Something the player does.
sealed class GameAction {
  const GameAction();
}

/// Accepts the invitation.
final class EnterLibrary extends GameAction {
  const EnterLibrary([this.name = '']);

  /// The name on the letter, as typed.
  final String name;
}

/// Looks at an object, or walks through a door, in the current room.
final class Touch extends GameAction {
  const Touch(this.objectId);
  final String objectId;
}

final class InspectItem extends GameAction {
  const InspectItem(this.itemId);
  final String itemId;
}

final class UseItemOnObject extends GameAction {
  const UseItemOnObject(this.itemId, this.objectId);
  final String itemId;
  final String objectId;
}

final class CombineItems extends GameAction {
  const CombineItems(this.itemId, this.otherItemId);
  final String itemId;
  final String otherItemId;
}

/// Holds two clues against each other in the journal.
final class ConnectClues extends GameAction {
  const ConnectClues(this.clueId, this.otherClueId);
  final String clueId;
  final String otherClueId;
}

/// Opens a clue in the journal.
final class ReadClue extends GameAction {
  const ReadClue(this.clueId);
  final String clueId;
}

/// Makes a move in a puzzle the player has met.
final class PlayMove extends GameAction {
  const PlayMove(this.puzzleId, this.move);
  final String puzzleId;
  final PuzzleMove move;
}

/// Puts a puzzle back as it was found. Hints already read are kept.
final class ResetPuzzle extends GameAction {
  const ResetPuzzle(this.puzzleId);
  final String puzzleId;
}

/// Reads the next hint of a puzzle. Hints are free.
final class AskHint extends GameAction {
  const AskHint(this.puzzleId);
  final String puzzleId;
}

/// Goes on to the next line of the scene.
final class AdvanceScene extends GameAction {
  const AdvanceScene();
}

/// Gives one of the answers offered in the scene.
final class ChooseAnswer extends GameAction {
  const ChooseAnswer(this.choiceId);
  final String choiceId;
}

/// Takes back the last decision, to see how else the chapter can end.
final class ChooseAgain extends GameAction {
  const ChooseAgain();
}

/// The result of an action.
final class Transition {
  const Transition(
    this.state, {
    this.text,
    this.found = const [],
    this.noted = const [],
    this.link,
    this.opened,
    this.solved,
    this.isAllowed = true,
  });

  final GameState state;

  /// What the player is told, if anything.
  final String? text;

  /// Items gained by this action.
  final List<String> found;

  /// Clues gained by this action.
  final List<String> noted;

  /// The connection that was made, if any.
  final String? link;

  /// The puzzle now in front of the player, if any.
  final String? opened;

  /// The puzzle this action solved, if any.
  final String? solved;

  /// False when the action made no sense; the state is then unchanged.
  final bool isAllowed;
}

/// The rules of the game. Holds no state of its own.
final class GameEngine {
  const GameEngine(this.content);

  final GameContent content;

  GameState get newGame => GameState(
    room: RoomMap.start,
    items: content.startItems,
    clues: content.startClues,
    puzzles: {
      for (final puzzle in content.puzzles.values)
        if (puzzle.isOpenAtStart)
          puzzle.id: PuzzleProgress(board: puzzle.rules.start),
    },
  );

  /// Never throws: an action that makes no sense changes nothing.
  Transition apply(GameState state, GameAction action) {
    // While someone is speaking, nothing else can be done.
    final isStory = action is AdvanceScene || action is ChooseAnswer;
    return (state.scene != null) == isStory
        ? _apply(state, action)
        : _refuse(state);
  }

  /// What is being said in [state], if a scene is being played.
  SceneMoment? momentIn(GameState state) {
    final place = state.scene;
    if (place == null) return null;
    final scene = content.scenes[place.scene]!;
    return SceneMoment(scene, scene.parts[place.part]!, place.line, state);
  }

  Transition _apply(GameState state, GameAction action) => switch (action) {
    EnterLibrary(:final name) => Transition(
      state.copyWith(hasEntered: true, player: GameState.signed(name)),
    ),
    Touch(:final objectId) => _touch(state, objectId),
    InspectItem(:final itemId) => _inspect(state, itemId),
    UseItemOnObject(:final itemId, :final objectId) =>
      _object(state, objectId) == null
          ? _refuse(state)
          : _use(state, itemId, '${state.room.key}.$objectId'),
    CombineItems(:final itemId, :final otherItemId) =>
      itemId == otherItemId || !state.items.contains(otherItemId)
          ? _refuse(state)
          : _use(state, itemId, otherItemId),
    ConnectClues(:final clueId, :final otherClueId) => _connect(
      state,
      clueId,
      otherClueId,
    ),
    ReadClue(:final clueId) =>
      state.clues.contains(clueId)
          ? Transition(
              state.copyWith(readClues: {...state.readClues, clueId}),
            )
          : _refuse(state),
    PlayMove(:final puzzleId, :final move) => _play(state, puzzleId, move),
    ResetPuzzle(:final puzzleId) => _change(
      state,
      puzzleId,
      (puzzle, progress) => progress.copyWith(board: puzzle.rules.start),
    ),
    AskHint(:final puzzleId) => _change(
      state,
      puzzleId,
      (puzzle, progress) => progress.hintsRead < puzzle.hints.length
          ? progress.copyWith(hintsRead: progress.hintsRead + 1)
          : progress,
    ),
    AdvanceScene() => _advance(state, state.scene!),
    ChooseAnswer(:final choiceId) => _choose(state, state.scene!, choiceId),
    ChooseAgain() => _chooseAgain(state),
  };

  Transition _advance(GameState state, ScenePlace place) {
    final part = content.scenes[place.scene]!.parts[place.part]!;
    final line = part.lineFrom(place.line + 1, state);
    if (line != null) {
      return Transition(
        state.inScene((scene: place.scene, part: place.part, line: line)),
      );
    }
    return part.choices.isEmpty
        ? _goTo(state, place.scene, part.next)
        : _refuse(state);
  }

  Transition _choose(GameState state, ScenePlace place, String choiceId) {
    final scene = content.scenes[place.scene]!;
    for (final choice in momentIn(state)!.choices) {
      if (choice.id != choiceId) continue;
      final answered = _follow(
        choice.isOnce
            ? state.copyWith(flags: {...state.flags, scene.flagFor(choice)})
            : state,
        '',
        choice.effects,
      );
      return _goTo(
        answered.state,
        place.scene,
        choice.next,
        found: answered.found,
        noted: answered.noted,
      );
    }
    return _refuse(state);
  }

  /// Begins [part] of a scene, or ends the scene when it is null.
  Transition _goTo(
    GameState state,
    String sceneId,
    String? part, {
    List<String> found = const [],
    List<String> noted = const [],
    String? text,
    String? solved,
  }) {
    if (part == null) {
      return Transition(
        state
            .copyWith(seenScenes: {...state.seenScenes, sceneId})
            .inScene(null),
        found: found,
        noted: noted,
      );
    }
    final next = content.scenes[sceneId]!.parts[part]!;
    final begun = _follow(state, '', next.effects);
    return Transition(
      begun.state.inScene((
        scene: sceneId,
        part: part,
        line: next.lineFrom(0, begun.state)!,
      )),
      text: text,
      solved: solved,
      found: [...found, ...begun.found],
      noted: [...noted, ...begun.noted],
    );
  }

  Transition _chooseAgain(GameState state) {
    if (state.ending == null) return _refuse(state);
    return _goTo(
      state.copyWith(
        decisions: {
          for (final MapEntry(:key, :value) in state.decisions.entries)
            if (key != Ending.decision) key: value,
        },
      ),
      Ending.scene,
      Ending.part,
    );
  }

  Transition _play(GameState state, String puzzleId, PuzzleMove move) {
    final puzzle = content.puzzles[puzzleId];
    final progress = state.puzzles[puzzleId];
    if (puzzle == null || progress == null || progress.isSolved) {
      return _refuse(state);
    }
    final result = puzzle.rules.play(progress.board, move);
    final isSolved = puzzle.rules.isSolved(result.board);
    final next = state.withPuzzle(
      puzzleId,
      progress.copyWith(board: result.board, isSolved: isSolved),
    );
    return isSolved
        ? _follow(next, puzzle.success, puzzle.effects, solved: puzzleId)
        : Transition(next, text: puzzle.replies[result.reply]);
  }

  /// Changes how an unsolved puzzle stands, without making a move in it.
  Transition _change(
    GameState state,
    String puzzleId,
    PuzzleProgress Function(Puzzle puzzle, PuzzleProgress progress) change,
  ) {
    final puzzle = content.puzzles[puzzleId];
    final progress = state.puzzles[puzzleId];
    if (puzzle == null || progress == null || progress.isSolved) {
      return _refuse(state);
    }
    return Transition(state.withPuzzle(puzzleId, change(puzzle, progress)));
  }

  Transition _connect(GameState state, String a, String b) {
    if (a == b || !state.clues.containsAll([a, b])) return _refuse(state);
    for (final connection in content.journal.connections) {
      if (!connection.joins(a, b)) continue;
      return Transition(
        state.copyWith(links: {...state.links, connection.id}),
        text: connection.insight,
        link: connection.id,
      );
    }
    return Transition(state);
  }

  Transition _touch(GameState state, String objectId) =>
      switch (_object(state, objectId)) {
        null => _refuse(state),
        RoomExit(:final to, :final opens, :final closed) =>
          opens.isMet(state)
              ? _arrive(state.copyWith(room: to))
              : _answer(state, closed),
        ExaminableObject(:final interactions) => _answer(state, interactions),
      };

  Transition _arrive(GameState state) {
    final event = content.rooms[state.room].arrivals.firstFor(state);
    return event == null
        ? Transition(state)
        : _follow(state, event.text, event.effects);
  }

  Transition _inspect(GameState state, String itemId) {
    final item = content.items[itemId];
    if (item == null || !state.items.contains(itemId)) return _refuse(state);
    return _answer(state, item.looks);
  }

  Transition _use(GameState state, String itemId, String target) {
    final item = content.items[itemId];
    if (item == null || !state.items.contains(itemId)) return _refuse(state);
    for (final use in content.uses) {
      if (!use.concerns(itemId, target)) continue;
      final answer = _answer(state, use.interactions);
      if (answer.isAllowed) return answer;
    }
    return Transition(state, text: item.refusal);
  }

  RoomObject? _object(GameState state, String objectId) {
    for (final object in content.rooms[state.room].objects) {
      if (object.id == objectId) return object;
    }
    return null;
  }

  Transition _answer(GameState state, List<Interaction> interactions) {
    final interaction = interactions.firstFor(state);
    return interaction == null
        ? _refuse(state)
        : _follow(state, interaction.text, interaction.effects);
  }

  /// Says [text] and lets [effects] happen.
  Transition _follow(
    GameState state,
    String text,
    List<Effect> effects, {
    String? solved,
  }) {
    var next = state;
    String? opened;
    String? scene;
    final found = <String>[];
    final noted = <String>[];
    for (final effect in effects) {
      final id = effect.id;
      switch (effect) {
        case AddItem():
          if (next.items.contains(id)) continue;
          next = next.copyWith(items: [...next.items, id]);
          found.add(id);
        case AddClue():
          if (next.clues.contains(id)) continue;
          noted.add(id);
          next = next.copyWith(clues: {...next.clues, id});
        case OpenPuzzle():
          opened = id;
          final rules = content.puzzles[id]!.rules;
          next = next.withPuzzle(
            id,
            next.puzzles[id] ?? PuzzleProgress(board: rules.start),
          );
        case SolvePuzzle():
          final progress = next.puzzles[id];
          next = next.withPuzzle(
            id,
            PuzzleProgress(
              board: ItemRules.solved,
              hintsRead: progress?.hintsRead ?? 0,
              isSolved: true,
            ),
          );
        case PlayScene():
          scene = id;
        case Decide(:final option):
          if (next.decisions.containsKey(id)) continue;
          next = next.copyWith(
            decisions: {...next.decisions, id: option},
            seenEndings: id == Ending.decision
                ? {...next.seenEndings, option}
                : null,
          );
        case SetFlag():
          next = next.copyWith(flags: {...next.flags, id});
      }
    }
    if (scene != null) {
      return _goTo(
        next,
        scene,
        Scene.start,
        found: found,
        noted: noted,
        text: text,
        solved: solved,
      );
    }
    return Transition(
      next,
      text: text,
      found: found,
      noted: noted,
      opened: opened,
      solved: solved,
    );
  }

  Transition _refuse(GameState state) => Transition(state, isAllowed: false);
}
