import 'package:vesperium/domain/puzzles/page_diff_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// One way to solve each puzzle, written by hand from GAME_DESIGN.md.
List<PuzzleMove> solutionOf(Puzzle puzzle) => switch (puzzle.id) {
  'P02' => const [PuzzleMove(0, 9), PuzzleMove(1, 2), PuzzleMove(2)],
  'P03' => _touches(const [1, 3, 5]),
  'P04' => _touches((puzzle.rules as PageDiffRules).changed),
  'P05' => const [
    PuzzleMove(0, 6),
    PuzzleMove(1, 5),
    PuzzleMove(2, 2),
    PuzzleMove(3),
  ],
  // The first and fourth valves to B, then send.
  'P06' => _touches(const [0, 3, 5]),
  'P07' => const [
    PuzzleMove(15, 3),
    PuzzleMove(16, 4),
    PuzzleMove(17, 1),
    PuzzleMove(18, 2),
    PuzzleMove(19, 1),
    PuzzleMove(20),
  ],
  'P08' => const [PuzzleMove(0, 2), PuzzleMove(1, 5), PuzzleMove(3, 4)],
  // A-B-C-D-E-F-A-C-E-B.
  'P09' => _touches(const [0, 1, 2, 3, 4, 5, 0, 2, 4, 1]),
  'P10' => const [
    PuzzleMove(0, 1),
    PuzzleMove(1, 2),
    PuzzleMove(2, 3),
    PuzzleMove(3, 4),
    PuzzleMove(5, 5),
    PuzzleMove(6, 6),
  ],
  // The card, the ink and the cups.
  'P11' => const [PuzzleMove(0), PuzzleMove(1, 4), PuzzleMove(4, 6)],
  // Up, up, down, up, down, and down again.
  'P12' => _touches(const [0, 0, 1, 0, 1, 1]),
  'P13' => _touches(const [0, 2, 3, 5]),
  'P14' => const [
    PuzzleMove(0, 1),
    PuzzleMove(1, 3),
    PuzzleMove(2, 9),
    PuzzleMove(3, 13),
  ],
  _ => const [],
};

List<PuzzleMove> _touches(List<int> targets) => [
  for (final target in targets) PuzzleMove(target),
];
