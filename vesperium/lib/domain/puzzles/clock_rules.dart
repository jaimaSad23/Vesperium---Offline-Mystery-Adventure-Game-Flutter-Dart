import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Set the hands, then let the pendulum go.
///
/// The board is the hour from 0 to 11, the minute in steps of five, and
/// whether the clock is running.
final class ClockRules extends PuzzleRules {
  const ClockRules({
    required this.startHour,
    required this.startStep,
    required this.hour,
    required this.step,
  });

  static const int positions = 12;
  static const int minutesInStep = 5;

  /// The parts a move can set.
  static const int hourHand = 0;
  static const int minuteHand = 1;
  static const int pendulum = 2;

  static const String wrongMinute = 'wrong';

  final int startHour;
  final int startStep;

  /// The answer.
  final int hour;
  final int step;

  @override
  List<int> get start => [startHour, startStep, 0];

  @override
  Iterable<PuzzleMove> get moves => [
    for (var i = 0; i < positions; i++) ...[
      PuzzleMove(hourHand, i),
      PuzzleMove(minuteHand, i),
    ],
    const PuzzleMove(pendulum),
  ];

  @override
  Set<String> get replies => const {wrongMinute};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    final isPosition = move.value >= 0 && move.value < positions;
    return switch (move.target) {
      hourHand when isPosition => MoveResult([move.value, board[1], 0]),
      minuteHand when isPosition => MoveResult([board[0], move.value, 0]),
      pendulum when _isRight(board) => MoveResult([hour, step, 1]),
      pendulum => MoveResult(board, reply: wrongMinute),
      _ => MoveResult(board),
    };
  }

  bool _isRight(List<int> board) => board[0] == hour && board[1] == step;

  @override
  bool isSolved(List<int> board) => board[2] == 1;

  @override
  bool isBoard(List<int> board) =>
      board.length == 3 &&
      board.take(2).every((it) => it >= 0 && it < positions) &&
      (board[2] == 0 || (board[2] == 1 && _isRight(board)));

  /// The time on [board] as it is spoken and written, such as `9:10`.
  static String timeOn(List<int> board) {
    final hour = board[0] == 0 ? positions : board[0];
    final minutes = board[1] * minutesInStep;
    return '$hour:${'$minutes'.padLeft(2, '0')}';
  }
}
