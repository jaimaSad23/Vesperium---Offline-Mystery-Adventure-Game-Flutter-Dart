/// How one kind of puzzle works. Plain Dart, with no state of its own.
///
/// Every puzzle keeps its position as a short list of whole numbers, whose
/// meaning belongs to the rules. Saving, comparing, resetting and solving can
/// then be written once, for all of them.
abstract class PuzzleRules {
  const PuzzleRules();

  /// The board before the first move, and after starting over.
  List<int> get start;

  /// Every move that could ever be made. Lets a test try them all.
  Iterable<PuzzleMove> get moves;

  /// Keys of the things [play] can say in reply.
  Set<String> get replies => const {};

  /// Never throws: a move that makes no sense returns the same board.
  MoveResult play(List<int> board, PuzzleMove move);

  bool isSolved(List<int> board);

  /// Whether [board] could belong to this puzzle. Asked of saved games.
  bool isBoard(List<int> board);
}

/// Sets part [target] of a puzzle to [value]. The rules give both a meaning.
final class PuzzleMove {
  const PuzzleMove(this.target, [this.value = 0]);

  final int target;
  final int value;

  @override
  String toString() => 'PuzzleMove($target, $value)';
}

final class MoveResult {
  const MoveResult(this.board, {this.reply});

  final List<int> board;

  /// Which of [PuzzleRules.replies] answers the move, if any.
  final String? reply;
}

/// Whether [board] is [length] numbers, each 0 or 1.
bool isRowOfSwitches(List<int> board, int length) =>
    board.length == length && board.every((it) => it == 0 || it == 1);
