import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Seat every passenger so that all their statements are true. One seat stays
/// empty.
///
/// The board holds the passenger in each seat, counted from 1, and 0 for an
/// empty seat. A move seats someone, who leaves any seat they had.
final class SeatingRules extends PuzzleRules {
  SeatingRules(Iterable<int> answer) : answer = List.unmodifiable(answer);

  final List<int> answer;

  int get seats => answer.length;
  int get passengers => seats - 1;

  @override
  List<int> get start => List.filled(seats, 0);

  @override
  Iterable<PuzzleMove> get moves => [
    for (var seat = 0; seat < seats; seat++)
      for (var who = 0; who <= passengers; who++) PuzzleMove(seat, who),
  ];

  @override
  Set<String> get replies => const {'wrong'};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final who = move.value;
    if (move.target < 0 ||
        move.target >= seats ||
        who < 0 ||
        who > passengers) {
      return MoveResult(board);
    }
    final after = [
      for (final (seat, it) in board.indexed)
        seat == move.target ? who : (it == who ? 0 : it),
    ];
    final isFull = after.where((it) => it != 0).length == passengers;
    return MoveResult(
      after,
      reply: isFull && !isSolved(after) ? 'wrong' : null,
    );
  }

  @override
  bool isSolved(List<int> board) {
    for (var i = 0; i < seats; i++) {
      if (board[i] != answer[i]) return false;
    }
    return true;
  }

  @override
  bool isBoard(List<int> board) {
    final seated = board.where((it) => it != 0).toList();
    return board.length == seats &&
        seated.every((it) => it > 0 && it <= passengers) &&
        seated.toSet().length == seated.length;
  }
}
