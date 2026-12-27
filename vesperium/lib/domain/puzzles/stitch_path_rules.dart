import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Draw a thread through every stitch once, starting at a knot.
///
/// The board is the holes visited so far, in order.
final class StitchPathRules extends PuzzleRules {
  /// [stitches] lists the two holes of each stitch, one after the other.
  StitchPathRules({
    required this.holes,
    required Iterable<int> stitches,
    required Iterable<int> knots,
  }) : _ends = List.unmodifiable(stitches),
       knots = List.unmodifiable(knots);

  final int holes;
  final List<int> _ends;
  final List<int> knots;

  /// The move that takes back the last stitch.
  int get undo => holes;

  late final List<(int, int)> stitches = [
    for (var i = 0; i < _ends.length; i += 2) (_ends[i], _ends[i + 1]),
  ];

  static (int, int) _between(int a, int b) => a < b ? (a, b) : (b, a);

  /// The stitches already loosened on [board].
  Set<(int, int)> loosened(List<int> board) => {
    for (var i = 1; i < board.length; i++) _between(board[i - 1], board[i]),
  };

  bool _isStitch(int a, int b) =>
      stitches.any((it) => _between(it.$1, it.$2) == _between(a, b));

  /// The holes that can be reached next.
  Iterable<int> next(List<int> board) {
    if (board.isEmpty) return knots;
    final gone = loosened(board);
    return [
      for (var hole = 0; hole < holes; hole++)
        if (_isStitch(board.last, hole) &&
            !gone.contains(_between(board.last, hole)))
          hole,
    ];
  }

  @override
  List<int> get start => const [];

  @override
  Iterable<PuzzleMove> get moves => Iterable.generate(holes + 1, PuzzleMove.new);

  @override
  Set<String> get replies => const {'knot', 'taut', 'snag'};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final hole = move.target;
    if (hole == undo) {
      return MoveResult([...board.take(board.isEmpty ? 0 : board.length - 1)]);
    }
    if (hole < 0 || hole > holes) return MoveResult(board);
    if (!next(board).contains(hole)) {
      return MoveResult(board, reply: board.isEmpty ? 'knot' : 'taut');
    }
    final after = [...board, hole];
    final isStuck = !isSolved(after) && next(after).isEmpty;
    return MoveResult(after, reply: isStuck ? 'snag' : null);
  }

  @override
  bool isSolved(List<int> board) => board.length == stitches.length + 1;

  @override
  bool isBoard(List<int> board) {
    for (var i = 0; i < board.length; i++) {
      if (!next(board.sublist(0, i)).contains(board[i])) return false;
    }
    return true;
  }
}
