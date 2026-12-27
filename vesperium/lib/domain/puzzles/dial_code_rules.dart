import 'dart:math';

import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Three dials and a drawer. A word is filed by its length, how many
/// different letters it has, and how often its commonest letter appears.
///
/// The board is the three figures, and whether the drawer is open.
final class DialCodeRules extends PuzzleRules {
  DialCodeRules(String word) : code = List.unmodifiable(codeFor(word));

  static const int dials = 3;
  static const int figures = 10;

  /// The part a move can set, besides the dials.
  static const int drawer = dials;

  static const String wrongDrawer = 'wrong';

  final List<int> code;

  static List<int> codeFor(String word) {
    final counts = <String, int>{};
    for (final letter in word.split('')) {
      counts[letter] = (counts[letter] ?? 0) + 1;
    }
    return [word.length, counts.length, counts.values.reduce(max)];
  }

  @override
  List<int> get start => const [0, 0, 0, 0];

  @override
  Iterable<PuzzleMove> get moves => [
    for (var dial = 0; dial < dials; dial++)
      for (var figure = 0; figure < figures; figure++)
        PuzzleMove(dial, figure),
    const PuzzleMove(drawer),
  ];

  @override
  Set<String> get replies => const {wrongDrawer};

  bool _isRight(List<int> board) =>
      Iterable<int>.generate(dials).every((i) => board[i] == code[i]);

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    if (move.target == drawer) {
      return _isRight(board)
          ? MoveResult([...code, 1])
          : MoveResult(board, reply: wrongDrawer);
    }
    if (move.target < 0 ||
        move.target > drawer ||
        move.value < 0 ||
        move.value >= figures) {
      return MoveResult(board);
    }
    return MoveResult([...board]..[move.target] = move.value);
  }

  @override
  bool isSolved(List<int> board) => board[drawer] == 1;

  @override
  bool isBoard(List<int> board) =>
      board.length == dials + 1 &&
      board.take(dials).every((it) => it >= 0 && it < figures) &&
      (board[drawer] == 0 || (board[drawer] == 1 && _isRight(board)));
}
