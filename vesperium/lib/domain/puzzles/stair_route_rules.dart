import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Light every landing once, end at the first, and then go down.
///
/// The board begins with a switch for each flight, 1 once it has been used,
/// and goes on with the landings lit so far, in order.
final class StairRouteRules extends PuzzleRules {
  const StairRouteRules();

  static const int landings = 6;
  static const int beginning = 5;
  static const int last = 1;

  /// Where the last flight down leads when every landing is lit.
  static const int goal = 7;

  static const int up = 0;
  static const int down = 1;
  static const int flights = landings * 2;

  /// Where up and down lead from each landing. The flights do not agree with
  /// the building.
  static const Map<int, (int, int)> stair = {
    1: (5, goal),
    2: (5, 4),
    3: (2, 1),
    4: (6, 1),
    5: (3, 2),
    6: (4, 1),
  };

  static int leadsTo(int landing, int way) =>
      way == up ? stair[landing]!.$1 : stair[landing]!.$2;

  static int flight(int landing, int way) => (landing - 1) * 2 + way;

  static bool isKnown(List<int> board, int landing, int way) =>
      board[flight(landing, way)] == 1;

  static List<int> lit(List<int> board) => board.sublist(flights);

  @override
  List<int> get start => [...List.filled(flights, 0), beginning];

  @override
  Iterable<PuzzleMove> get moves => const [PuzzleMove(up), PuzzleMove(down)];

  @override
  Set<String> get replies => const {'dark', 'floor'};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    if (move.target != up && move.target != down) return MoveResult(board);
    final path = lit(board);
    final here = path.last;
    final next = leadsTo(here, move.target);
    if (next == goal && path.length < landings) {
      return MoveResult(board, reply: 'floor');
    }
    final known = [...board.take(flights)]..[flight(here, move.target)] = 1;
    return path.contains(next)
        ? MoveResult([...known, beginning], reply: 'dark')
        : MoveResult([...known, ...path, next]);
  }

  @override
  bool isSolved(List<int> board) => board.last == goal;

  @override
  bool isBoard(List<int> board) {
    if (board.length <= flights ||
        !isRowOfSwitches(board.sublist(0, flights), flights)) {
      return false;
    }
    final path = lit(board);
    if (path.first != beginning || path.toSet().length != path.length) {
      return false;
    }
    for (var i = 1; i < path.length; i++) {
      final ways = stair[path[i - 1]];
      if (ways == null || (ways.$1 != path[i] && ways.$2 != path[i])) {
        return false;
      }
      if (path[i] == goal && i != landings) return false;
    }
    return true;
  }
}
