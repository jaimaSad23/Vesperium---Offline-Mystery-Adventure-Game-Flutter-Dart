import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Test five samples of ink three ways, then name each of them.
///
/// The board is whether each test has been made (three for each sample), the
/// name given to each sample (0 for none, or an ink from 1), and whether the
/// names have been found right.
final class InkTestRules extends PuzzleRules {
  /// [inks] says which ink each sample is, counted from 1.
  InkTestRules(Iterable<int> inks) : inks = List.unmodifiable(inks);

  static const int tests = 3;

  /// What each ink does with vinegar, soda and a damp cloth. An index into
  /// [reactions].
  static const List<List<int>> chart = [
    [1, 0, 0], // Oak-gall
    [0, 0, 2], // Lampblack
    [3, 4, 2], // Logwood
    [0, 0, 0], // Unpressed
  ];

  /// The words for each reaction: holds, fades, smears, reddens, darkens.
  static const List<String> reactions = [
    'holds',
    'fades',
    'smears',
    'reddens',
    'darkens',
  ];

  final List<int> inks;

  int get samples => inks.length;

  /// Where the names begin on the board, and the last place, which answers.
  int get names => samples * tests;
  int get answer => names + samples;

  /// What sample [sample] does in test [test].
  int reaction(int sample, int test) => chart[inks[sample] - 1][test];

  @override
  List<int> get start => List.filled(answer + 1, 0);

  @override
  Iterable<PuzzleMove> get moves => [
    for (var i = 0; i < names; i++) PuzzleMove(i),
    for (var i = 0; i < samples; i++)
      for (var ink = 0; ink <= chart.length; ink++) PuzzleMove(names + i, ink),
    PuzzleMove(answer),
  ];

  @override
  Set<String> get replies => const {'unnamed', 'wrong'};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final at = move.target;
    if (at < 0 || at > answer) return MoveResult(board);
    if (at < names) return MoveResult([...board]..[at] = 1);
    if (at < answer) {
      return move.value < 0 || move.value > chart.length
          ? MoveResult(board)
          : MoveResult([...board]..[at] = move.value);
    }
    final given = board.sublist(names, answer);
    if (given.contains(0)) return MoveResult(board, reply: 'unnamed');
    return _isRight(board)
        ? MoveResult([...board]..[answer] = 1)
        : MoveResult(board, reply: 'wrong');
  }

  bool _isRight(List<int> board) =>
      Iterable<int>.generate(samples).every((i) => board[names + i] == inks[i]);

  @override
  bool isSolved(List<int> board) => board[answer] == 1;

  @override
  bool isBoard(List<int> board) =>
      board.length == answer + 1 &&
      board.take(names).every((it) => it == 0 || it == 1) &&
      board
          .sublist(names, answer)
          .every((it) => it >= 0 && it <= chart.length) &&
      (board[answer] == 0 || (board[answer] == 1 && _isRight(board)));
}
