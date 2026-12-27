import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Find the false statements, and pin to each the evidence against it.
///
/// The board holds 1 for each statement shown to be false.
final class TestimonyRules extends PuzzleRules {
  TestimonyRules({
    required Iterable<String> evidence,
    required Iterable<Iterable<String>> disproof,
  }) : evidence = List.unmodifiable(evidence),
       disproof = List.unmodifiable(
         disproof.map((it) => Set<String>.unmodifiable(it)),
       );

  /// The clues that can be pinned up. A move's value is an index into these.
  final List<String> evidence;

  /// The clues that disprove each statement. None for a true one.
  final List<Set<String>> disproof;

  int get statements => disproof.length;

  @override
  List<int> get start => List.filled(statements, 0);

  @override
  Iterable<PuzzleMove> get moves => [
    for (var i = 0; i < statements; i++)
      for (var j = 0; j < evidence.length; j++) PuzzleMove(i, j),
  ];

  static const String proven = 'proven';

  /// The reply to evidence that does nothing to [statement].
  static String replyTo(int statement) => 'no${statement + 1}';

  @override
  Set<String> get replies => {
    proven,
    for (var i = 0; i < statements; i++) replyTo(i),
  };

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final at = move.target;
    if (at < 0 ||
        at >= statements ||
        move.value < 0 ||
        move.value >= evidence.length ||
        board[at] == 1) {
      return MoveResult(board);
    }
    return disproof[at].contains(evidence[move.value])
        ? MoveResult([...board]..[at] = 1, reply: proven)
        : MoveResult(board, reply: replyTo(at));
  }

  @override
  bool isSolved(List<int> board) => board.indexed.every(
    (it) => it.$2 == (disproof[it.$1].isEmpty ? 0 : 1),
  );

  @override
  bool isBoard(List<int> board) =>
      isRowOfSwitches(board, statements) &&
      board.indexed.every((it) => it.$2 == 0 || disproof[it.$1].isNotEmpty);
}
