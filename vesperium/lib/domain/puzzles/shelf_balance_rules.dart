import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Three books on each side of a gap, in a fixed order, so that the shelf
/// balances. A book pulls by its weight times its places from the gap.
///
/// The board holds 0 for each book on the left and 1 for the right.
final class ShelfBalanceRules extends PuzzleRules {
  ShelfBalanceRules(Iterable<int> weights)
    : weights = List.unmodifiable(weights);

  final List<int> weights;

  int get books => weights.length;
  int get aSide => books ~/ 2;

  /// The books on one side, from left to right.
  List<int> side(List<int> board, int side) => [
    for (final (book, it) in board.indexed)
      if (it == side) book,
  ];

  /// How strongly each side pulls.
  (int, int) pull(List<int> board) {
    final left = side(board, 0);
    final right = side(board, 1);
    var a = 0;
    var b = 0;
    for (final (i, book) in left.indexed) {
      a += weights[book] * (left.length - i);
    }
    for (final (i, book) in right.indexed) {
      b += weights[book] * (i + 1);
    }
    return (a, b);
  }

  @override
  List<int> get start => [
    for (var i = 0; i < books; i++) i < aSide ? 0 : 1,
  ];

  @override
  Iterable<PuzzleMove> get moves => Iterable.generate(books, PuzzleMove.new);

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    if (move.target < 0 || move.target >= books) return MoveResult(board);
    return MoveResult([...board]..[move.target] = 1 - board[move.target]);
  }

  @override
  bool isSolved(List<int> board) {
    final (left, right) = pull(board);
    return left == right && side(board, 0).length == aSide;
  }

  @override
  bool isBoard(List<int> board) => isRowOfSwitches(board, books);
}
