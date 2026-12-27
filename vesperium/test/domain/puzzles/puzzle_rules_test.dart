import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/puzzles/clock_rules.dart';
import 'package:vesperium/domain/puzzles/item_rules.dart';
import 'package:vesperium/domain/puzzles/linked_lamps_rules.dart';
import 'package:vesperium/domain/puzzles/page_diff_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/puzzle_solver.dart';

void main() {
  late GameContent content;
  late ClockRules clock;
  late LinkedLampsRules lamps;
  late PageDiffRules page;

  setUpAll(() async {
    content = await diskContent().load();
    clock = content.puzzles['P02']!.rules as ClockRules;
    lamps = content.puzzles['P03']!.rules as LinkedLampsRules;
    page = content.puzzles['P04']!.rules as PageDiffRules;
  });

  test('every puzzle has one answer and no dead ends', () {
    for (final puzzle in content.puzzles.values) {
      if (puzzle.rules is ItemRules) continue;
      final map = PuzzleMap(puzzle.rules);
      expect(map.solutions, hasLength(1), reason: puzzle.id);
      expect(map.deadEnds, isEmpty, reason: puzzle.id);
      for (final board in map.boards) {
        expect(puzzle.rules.isBoard(board), isTrue, reason: '$board');
      }
    }
  });

  test('impossible moves change nothing, and boards are never altered', () {
    for (final puzzle in content.puzzles.values) {
      final rules = puzzle.rules;
      final start = List<int>.unmodifiable(rules.start);
      for (final move in const [PuzzleMove(-1), PuzzleMove(999, 999)]) {
        expect(rules.play(start, move).board, start, reason: puzzle.id);
      }
      for (final move in rules.moves) {
        final reply = rules.play(start, move).reply;
        if (reply != null) expect(puzzle.replies[reply], isNotEmpty);
      }
      expect(rules.isBoard(const [7, 7, 7, 7]), isFalse);
      expect(rules.isBoard(const []), isFalse);
    }
  });

  group('P02, The Stopped Clock', () {
    const release = PuzzleMove(ClockRules.pendulum);

    test('runs only from ten past nine', () {
      final right = <String>[];
      for (var hour = 0; hour < 12; hour++) {
        for (var step = 0; step < 12; step++) {
          final result = clock.play([hour, step, 0], release);
          if (clock.isSolved(result.board)) {
            right.add(ClockRules.timeOn(result.board));
          } else {
            expect(result.reply, ClockRules.wrongMinute);
          }
        }
      }
      expect(right, ['9:10']);
    });

    test('starts at eight, and tells the time', () {
      expect(ClockRules.timeOn(clock.start), '8:00');
      expect(ClockRules.timeOn(const [0, 1, 0]), '12:05');
    });

    test('takes three moves', () {
      final map = PuzzleMap(clock);
      expect(map.pathTo(map.solutions.single), hasLength(3));
    });
  });

  group('P03, The Shared Lamps', () {
    List<int> after(Iterable<int> touches) {
      var board = lamps.start;
      for (final touch in touches) {
        board = lamps.play(board, PuzzleMove(touch - 1)).board;
      }
      return board;
    }

    test('a lamp switches itself and its neighbours', () {
      expect(after([1]), [1, 1, 0, 0, 0, 0, 0]);
      expect(after([4]), [0, 0, 1, 1, 1, 0, 0]);
      expect(after([4, 4]), lamps.start);
    });

    test('asks for the desks that are lit in the painting', () {
      expect(lamps.target, [1, 1, 0, 1, 0, 1, 1]);
    });

    test('lamps 2, 4 and 6 solve it, in any order', () {
      expect(lamps.isSolved(after([2, 4, 6])), isTrue);
      expect(lamps.isSolved(after([6, 2, 4])), isTrue);
    });

    test('of all 128 sets of touches, exactly one works', () {
      final right = <List<int>>[];
      for (var set = 0; set < 128; set++) {
        final touches = [
          for (var i = 0; i < 7; i++)
            if (set & (1 << i) != 0) i + 1,
        ];
        if (lamps.isSolved(after(touches))) right.add(touches);
      }
      expect(right, [
        [2, 4, 6],
      ]);
    });

    test('every pattern can be reached', () {
      // The solved board ends the game, but nothing lies only behind it.
      expect(PuzzleMap(lamps).boards, hasLength(128));
    });
  });

  group('P04, The Page That Changed', () {
    test('five words have changed, one in each sentence', () {
      expect(page.changed, hasLength(5));
      expect(page.page, hasLength(5));
    });

    test('read in order, they say where to go', () {
      expect(
        page.foundOn(const [1, 1, 1, 1, 1]).join(' '),
        'open the drawer named nobody',
      );
    });

    test('any other word is answered and never counted', () {
      for (var i = 0; i < page.words.length; i++) {
        final result = page.play(page.start, PuzzleMove(i));
        if (page.changed.contains(i)) {
          expect(result.reply, isNull);
          expect(page.isFound(result.board, i), isTrue);
        } else {
          expect(result.reply, PageDiffRules.unchanged);
          expect(result.board, page.start);
        }
      }
    });

    test('a copy that does not fit the page is refused', () {
      expect(
        () => PageDiffRules(copy: ['one two'], page: ['one']),
        throwsArgumentError,
      );
      expect(
        () => PageDiffRules(copy: ['one'], page: ['one', 'two']),
        throwsArgumentError,
      );
    });
  });
}
