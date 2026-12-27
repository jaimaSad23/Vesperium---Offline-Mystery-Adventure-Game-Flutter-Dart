import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Lamps in a row on one gas line. Touching one switches it and the lamps
/// beside it. The board holds 1 for each lit lamp.
final class LinkedLampsRules extends PuzzleRules {
  LinkedLampsRules(Iterable<int> target) : target = List.unmodifiable(target);

  /// Which lamps must burn.
  final List<int> target;

  int get count => target.length;

  @override
  List<int> get start => List.filled(count, 0);

  @override
  Iterable<PuzzleMove> get moves => Iterable.generate(count, PuzzleMove.new);

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final touched = move.target;
    if (touched < 0 || touched >= count) return MoveResult(board);
    return MoveResult([
      for (final (i, lamp) in board.indexed)
        (i - touched).abs() <= 1 ? 1 - lamp : lamp,
    ]);
  }

  @override
  bool isSolved(List<int> board) =>
      board.indexed.every((lamp) => lamp.$2 == target[lamp.$1]);

  @override
  bool isBoard(List<int> board) => isRowOfSwitches(board, count);
}
