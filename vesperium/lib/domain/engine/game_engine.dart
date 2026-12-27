import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/item_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Something the player does.
sealed class GameAction {
  const GameAction();
}

/// Accepts the invitation.
final class EnterLibrary extends GameAction {
  const EnterLibrary();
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
  Transition apply(GameState state, GameAction action) => switch (action) {
    EnterLibrary() => Transition(state.copyWith(hasEntered: true)),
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
  };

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
              ? Transition(state.copyWith(room: to))
              : Transition(state, text: closed),
        ExaminableObject(:final interactions) => _answer(state, interactions),
      };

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
        case SetFlag():
          next = next.copyWith(flags: {...next.flags, id});
      }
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
