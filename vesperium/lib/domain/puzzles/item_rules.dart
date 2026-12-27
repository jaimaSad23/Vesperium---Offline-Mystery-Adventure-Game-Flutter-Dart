import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// A puzzle played with items in the room instead of on a board of its own.
/// The story marks it as solved.
final class ItemRules extends PuzzleRules {
  const ItemRules();

  static const List<int> solved = [1];

  @override
  List<int> get start => const [0];

  @override
  Iterable<PuzzleMove> get moves => const [];

  @override
  MoveResult play(List<int> board, PuzzleMove move) => MoveResult(board);

  @override
  bool isSolved(List<int> board) => board.first == 1;

  @override
  bool isBoard(List<int> board) => isRowOfSwitches(board, 1);
}
