import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// One puzzle of the chapter: its rules, and everything written about it.
final class Puzzle {
  Puzzle({
    required this.id,
    required this.title,
    required this.objective,
    required this.rules,
    required this.success,
    required Iterable<String> hints,
    Iterable<Effect> effects = const [],
    Map<String, String> replies = const {},
    Iterable<String> details = const [],
    this.isOpenAtStart = false,
  }) : hints = List.unmodifiable(hints),
       effects = List.unmodifiable(effects),
       replies = Map.unmodifiable(replies),
       details = List.unmodifiable(details);

  /// A nudge, then the method, then nearly the answer.
  static const int hintCount = 3;

  /// The ID from GAME_DESIGN.md, such as `P03`.
  final String id;
  final String title;
  final String objective;
  final PuzzleRules rules;

  /// What the player is told on solving it.
  final String success;
  final List<String> hints;

  /// What follows from solving it.
  final List<Effect> effects;

  /// The text for each of [PuzzleRules.replies].
  final Map<String, String> replies;

  /// Whatever else is written on the board. The board gives it a meaning.
  final List<String> details;

  /// Whether its hints can be asked for from the first moment.
  final bool isOpenAtStart;
}

/// How far the player has come with one puzzle. Immutable.
final class PuzzleProgress {
  PuzzleProgress({
    required Iterable<int> board,
    this.hintsRead = 0,
    this.isSolved = false,
  }) : board = List.unmodifiable(board);

  final List<int> board;
  final int hintsRead;
  final bool isSolved;

  PuzzleProgress copyWith({
    Iterable<int>? board,
    int? hintsRead,
    bool? isSolved,
  }) => PuzzleProgress(
    board: board ?? this.board,
    hintsRead: hintsRead ?? this.hintsRead,
    isSolved: isSolved ?? this.isSolved,
  );

  @override
  bool operator ==(Object other) {
    if (other is! PuzzleProgress ||
        other.hintsRead != hintsRead ||
        other.isSolved != isSolved ||
        other.board.length != board.length) {
      return false;
    }
    for (var i = 0; i < board.length; i++) {
      if (other.board[i] != board[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(hintsRead, isSolved, Object.hashAll(board));
}
