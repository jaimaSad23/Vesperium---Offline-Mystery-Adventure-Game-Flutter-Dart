import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// A place on the board of pneumatic tubes.
enum TubeStop { valve1, valve2, valve3, valve4, valve5, stamp, bindery, cellar, bell }

/// Five two-way valves. The capsule must be dried and stamped on its way to
/// the Bindery.
///
/// The board holds 0 for each valve set to A and 1 for B, and whether the
/// capsule has arrived.
final class TubeRoutingRules extends PuzzleRules {
  const TubeRoutingRules();

  static const int valves = 5;

  /// The part a move can touch, besides the valves.
  static const int lever = valves;

  /// Where each valve leads, as A and as B. The third valve is the dryer.
  static const Map<TubeStop, (TubeStop, TubeStop)> outlets = {
    TubeStop.valve1: (TubeStop.valve2, TubeStop.valve3),
    TubeStop.valve2: (TubeStop.valve4, TubeStop.bell),
    TubeStop.valve3: (TubeStop.valve2, TubeStop.valve5),
    TubeStop.valve4: (TubeStop.valve5, TubeStop.stamp),
    TubeStop.valve5: (TubeStop.bindery, TubeStop.cellar),
  };

  /// Every stop of a capsule sent through [board].
  static List<TubeStop> route(List<int> board) {
    var stop = TubeStop.valve1;
    final stops = [stop];
    while (true) {
      if (stop == TubeStop.stamp) {
        stop = TubeStop.valve5;
      } else if (outlets[stop] case (final a, final b)) {
        stop = board[stop.index] == 0 ? a : b;
      } else {
        return stops;
      }
      stops.add(stop);
    }
  }

  @override
  List<int> get start => List.filled(valves + 1, 0);

  @override
  Iterable<PuzzleMove> get moves =>
      Iterable.generate(valves + 1, PuzzleMove.new);

  @override
  Set<String> get replies => const {'bell', 'cellar', 'undried', 'unstamped'};

  /// What is wrong with the way the capsule went, or null.
  static String? _fault(List<int> board) {
    final stops = route(board);
    if (stops.last == TubeStop.bell) return 'bell';
    if (stops.last == TubeStop.cellar) return 'cellar';
    if (!stops.contains(TubeStop.valve3)) return 'undried';
    if (!stops.contains(TubeStop.stamp)) return 'unstamped';
    return null;
  }

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    if (move.target == lever) {
      final fault = _fault(board);
      return fault == null
          ? MoveResult([...board]..[lever] = 1)
          : MoveResult(board, reply: fault);
    }
    if (move.target < 0 || move.target > lever) return MoveResult(board);
    return MoveResult([...board]..[move.target] = 1 - board[move.target]);
  }

  @override
  bool isSolved(List<int> board) => board[lever] == 1;

  @override
  bool isBoard(List<int> board) =>
      isRowOfSwitches(board, valves + 1) &&
      (board[lever] == 0 || _fault(board) == null);
}
