import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Strips of a page and one empty space, to be put in order.
///
/// The board holds the strip in each place, counted from 1, and 0 for the
/// space. A move changes two places over.
final class StripOrderRules extends PuzzleRules {
  StripOrderRules({
    required Iterable<int> start,
    required Iterable<int> answer,
    required Iterable<int> nicks,
  }) : start = List.unmodifiable(start),
       answer = List.unmodifiable(answer),
       nicks = List.unmodifiable(nicks);

  @override
  final List<int> start;
  final List<int> answer;

  /// The binder's nicks above and below each strip in turn. 0 is the edge of
  /// the page.
  final List<int> nicks;

  int above(int strip) => nicks[(strip - 1) * 2];
  int below(int strip) => nicks[(strip - 1) * 2 + 1];

  @override
  Iterable<PuzzleMove> get moves => [
    for (var i = 0; i < start.length; i++)
      for (var j = i + 1; j < start.length; j++) PuzzleMove(i, j),
  ];

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    bool isPlace(int it) => it >= 0 && it < board.length;
    if (!isPlace(move.target) || !isPlace(move.value)) return MoveResult(board);
    return MoveResult(
      [...board]
        ..[move.target] = board[move.value]
        ..[move.value] = board[move.target],
    );
  }

  @override
  bool isSolved(List<int> board) {
    for (var i = 0; i < board.length; i++) {
      if (board[i] != answer[i]) return false;
    }
    return true;
  }

  @override
  bool isBoard(List<int> board) =>
      board.length == start.length &&
      board.toSet().length == board.length &&
      board.every(start.contains);
}
