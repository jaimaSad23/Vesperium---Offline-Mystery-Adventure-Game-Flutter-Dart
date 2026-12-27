import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Lay worn fragments of a name over two empty strips until every letter is
/// there.
///
/// The board holds where each fragment begins, counted from 1 over both
/// strips, or 0 while it is not laid down. In a fragment, `.` is a letter
/// that has worn away.
final class NameFragmentRules extends PuzzleRules {
  NameFragmentRules({
    required this.first,
    required this.last,
    required Iterable<String> fragments,
  }) : fragments = List.unmodifiable(fragments);

  static const String worn = '.';

  final String first;
  final String last;
  final List<String> fragments;

  int get cells => first.length + last.length;

  /// The initials, which are known from the beginning.
  Map<int, String> get _given => {0: first[0], first.length: last[0]};

  /// The letters laid down on [board], by cell.
  Map<int, String> letters(List<int> board) => {
    ..._given,
    for (final (i, at) in board.indexed)
      if (at > 0) ..._lettersOf(i, at - 1),
  };

  Map<int, String> _lettersOf(int fragment, int cell) => {
    for (final (i, letter) in fragments[fragment].split('').indexed)
      if (letter != worn) cell + i: letter,
  };

  /// Whether a fragment can lie from [cell] on, within one of the names.
  bool _fits(int fragment, int cell) {
    final end = cell + fragments[fragment].length;
    return cell >= 0 &&
        (cell < first.length ? end <= first.length : end <= cells);
  }

  bool _clashes(List<int> board, int fragment, int cell) {
    final others = letters([...board]..[fragment] = 0);
    return _lettersOf(fragment, cell).entries.any(
      (it) => others.containsKey(it.key) && others[it.key] != it.value,
    );
  }

  @override
  List<int> get start => List.filled(fragments.length, 0);

  @override
  Iterable<PuzzleMove> get moves => [
    for (var i = 0; i < fragments.length; i++)
      for (var cell = 0; cell <= cells; cell++) PuzzleMove(i, cell),
  ];

  @override
  Set<String> get replies => const {'edge', 'clash'};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final fragment = move.target;
    if (fragment < 0 ||
        fragment >= fragments.length ||
        move.value < 0 ||
        move.value > cells) {
      return MoveResult(board);
    }
    final cell = move.value - 1;
    if (move.value > 0) {
      if (!_fits(fragment, cell)) return MoveResult(board, reply: 'edge');
      if (_clashes(board, fragment, cell)) {
        return MoveResult(board, reply: 'clash');
      }
    }
    return MoveResult([...board]..[fragment] = move.value);
  }

  /// Solved when no letter is missing and all of them are right.
  @override
  bool isSolved(List<int> board) {
    final name = first + last;
    final laid = letters(board);
    return Iterable<int>.generate(cells).every((i) => laid[i] == name[i]);
  }

  @override
  bool isBoard(List<int> board) {
    if (board.length != fragments.length) return false;
    for (final (i, at) in board.indexed) {
      if (at == 0) continue;
      if (at < 0 || !_fits(i, at - 1) || _clashes(board, i, at - 1)) {
        return false;
      }
    }
    return true;
  }
}
