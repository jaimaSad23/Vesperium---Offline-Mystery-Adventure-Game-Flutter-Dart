import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Everything that can happen in a puzzle, found by trying every move on
/// every board that can be reached.
final class PuzzleMap {
  PuzzleMap(this.rules) {
    final waiting = [rules.start];
    _add(rules.start, const []);
    for (var i = 0; i < waiting.length; i++) {
      final board = waiting[i];
      if (rules.isSolved(board)) {
        solutions.add(board);
        continue;
      }
      for (final move in rules.moves) {
        final next = rules.play(board, move).board;
        _leadsTo.putIfAbsent('$board', () => {}).add('$next');
        if (_add(next, [...pathTo(board), move])) waiting.add(next);
      }
    }
    boards = waiting;
  }

  final PuzzleRules rules;
  final Map<String, List<PuzzleMove>> _paths = {};
  final Map<String, Set<String>> _leadsTo = {};

  late final List<List<int>> boards;
  final List<List<int>> solutions = [];

  bool _add(List<int> board, List<PuzzleMove> path) {
    if (_paths.containsKey('$board')) return false;
    _paths['$board'] = path;
    return true;
  }

  /// The fewest moves from the start to [board].
  List<PuzzleMove> pathTo(List<int> board) => _paths['$board']!;

  /// Boards from which no solution can be reached any more.
  Set<String> get deadEnds {
    final good = {for (final it in solutions) '$it'};
    var before = -1;
    while (good.length != before) {
      before = good.length;
      for (final MapEntry(:key, :value) in _leadsTo.entries) {
        if (value.any(good.contains)) good.add(key);
      }
    }
    return {for (final it in boards) '$it'}.difference(good);
  }
}
