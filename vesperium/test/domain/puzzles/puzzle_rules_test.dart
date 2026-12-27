import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/puzzles/clock_rules.dart';
import 'package:vesperium/domain/puzzles/dial_code_rules.dart';
import 'package:vesperium/domain/puzzles/ink_test_rules.dart';
import 'package:vesperium/domain/puzzles/item_rules.dart';
import 'package:vesperium/domain/puzzles/linked_lamps_rules.dart';
import 'package:vesperium/domain/puzzles/name_fragment_rules.dart';
import 'package:vesperium/domain/puzzles/page_diff_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/domain/puzzles/seating_rules.dart';
import 'package:vesperium/domain/puzzles/shelf_balance_rules.dart';
import 'package:vesperium/domain/puzzles/stair_route_rules.dart';
import 'package:vesperium/domain/puzzles/stitch_path_rules.dart';
import 'package:vesperium/domain/puzzles/strip_order_rules.dart';
import 'package:vesperium/domain/puzzles/testimony_rules.dart';
import 'package:vesperium/domain/puzzles/tube_routing_rules.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/puzzle_solver.dart';
import '../../helpers/solutions.dart';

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

  test('every puzzle can be solved, and not before the last move', () {
    for (final puzzle in content.puzzles.values) {
      if (puzzle.rules is ItemRules) continue;
      var board = puzzle.rules.start;
      for (final move in solutionOf(puzzle)) {
        expect(puzzle.rules.isSolved(board), isFalse, reason: puzzle.id);
        board = puzzle.rules.play(board, move).board;
        expect(puzzle.rules.isBoard(board), isTrue, reason: puzzle.id);
      }
      expect(puzzle.rules.isSolved(board), isTrue, reason: puzzle.id);
    }
  });

  test('one answer and no dead ends, trying everything', () {
    // The others have many answers or too many boards, and are tried below.
    const small = {'P02', 'P03', 'P04', 'P05', 'P06', 'P08', 'P11', 'P13'};
    for (final id in small) {
      final puzzle = content.puzzles[id]!;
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
      // An untouched thread is the only empty board.
      expect(rules.isBoard(const []), rules is StitchPathRules);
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

  T rulesOf<T extends PuzzleRules>(String id) =>
      content.puzzles[id]!.rules as T;

  test('P05: names are filed as on the sample cards', () {
    expect(DialCodeRules.codeFor('VESPERIUM'), [9, 8, 2]);
    expect(DialCodeRules.codeFor('EVENMERE'), [8, 5, 4]);
    expect(DialCodeRules.codeFor('LISLE'), [5, 4, 2]);
    expect(DialCodeRules.codeFor('CARROW'), [6, 5, 2]);
    expect(rulesOf<DialCodeRules>('P05').code, [6, 5, 2]);
  });

  test('P06: of 32 settings one is right, and every fault is named', () {
    final rules = rulesOf<TubeRoutingRules>('P06');
    final replies = <String?>{};
    var right = 0;
    for (var setting = 0; setting < 32; setting++) {
      final board = [for (var i = 0; i < 5; i++) setting >> i & 1, 0];
      final result = rules.play(board, const PuzzleMove(5));
      if (rules.isSolved(result.board)) {
        right++;
        expect(board, [1, 0, 0, 1, 0, 0]);
      } else {
        replies.add(result.reply);
      }
    }
    expect(right, 1);
    expect(replies, rules.replies);
  });

  group('P07, Four Inks', () {
    test('the tests tell the inks apart, and match your name to one', () {
      expect(
        InkTestRules.chart.map((it) => it.join()).toSet(),
        hasLength(InkTestRules.chart.length),
      );
      final rules = rulesOf<InkTestRules>('P07');
      expect(rules.inks.take(4).toSet(), {1, 2, 3, 4});
      // Your name behaves like oak-gall: fades, holds, holds.
      expect(
        [
          for (var i = 0; i < 3; i++)
            InkTestRules.reactions[rules.reaction(4, i)],
        ],
        ['fades', 'holds', 'holds'],
      );
    });

    test('of all ways to name five samples, one is right', () {
      final rules = rulesOf<InkTestRules>('P07');
      var right = 0;
      for (var code = 0; code < 1024; code++) {
        final names = [for (var i = 0; i < 5; i++) (code >> i * 2 & 3) + 1];
        final board = [...List.filled(15, 0), ...names, 0];
        final after = rules.play(board, PuzzleMove(rules.answer));
        if (rules.isSolved(after.board)) right++;
      }
      expect(right, 1);
      final bare = rules.play(rules.start, PuzzleMove(rules.answer));
      expect(bare.reply, 'unnamed');
    });
  });

  test('P08: the nicks allow only the right order', () {
    final rules = rulesOf<StripOrderRules>('P08');
    final right = <List<int>>[];
    for (final board in PuzzleMap(rules).boards) {
      var fits = true;
      for (var i = 0; fits && i < board.length; i++) {
        final strip = board[i];
        if (strip == 0) continue;
        fits =
            (rules.above(strip) == 0) == (i == 0) &&
            (rules.below(strip) == 0) == (i == board.length - 1);
        if (fits && i + 1 < board.length && board[i + 1] != 0) {
          fits = rules.below(strip) == rules.above(board[i + 1]);
        }
      }
      if (fits) right.add(board);
    }
    expect(right, [rules.answer]);
  });

  test('P09: 44 threads from each knot, and none from elsewhere', () {
    final rules = rulesOf<StitchPathRules>('P09');
    int threads(List<int> board) => rules.isSolved(board)
        ? 1
        : rules
              .next(board)
              .fold(0, (sum, hole) => sum + threads([...board, hole]));
    expect(threads(const [0]), 44);
    expect(threads(const [1]), 44);
    for (var hole = 2; hole < rules.holes; hole++) {
      expect(threads([hole]), 0);
      expect(rules.play(const [], PuzzleMove(hole)).reply, 'knot');
    }
    expect(rules.play(const [0], PuzzleMove(rules.undo)).board, isEmpty);
    expect(rules.play(const [], PuzzleMove(rules.undo)).board, isEmpty);
  });

  test('P10: the six statements allow one seating of 5,040', () {
    final rules = rulesOf<SeatingRules>('P10');
    final right = <List<int>>[];
    void seat(List<int> board, Set<int> left) {
      if (left.isNotEmpty) {
        for (final who in left) {
          seat([...board, who], left.difference({who}));
        }
        return;
      }
      int at(int who) => board.indexOf(who);
      final [child, sailor, teacher, surveyor, baker, bride, postman] = [
        for (var who = 0; who < 7; who++) at(who),
      ];
      final isTrue =
          (sailor == 0 || sailor == 6) &&
          (sailor - baker).abs() == 3 &&
          teacher < surveyor &&
          (surveyor - baker).abs() == 1 &&
          child == baker + 1 &&
          child == bride - 1 &&
          (postman == 0 || postman == 6) &&
          (postman - teacher).abs() != 1;
      if (isTrue) right.add(board);
    }

    seat(const [], {0, 1, 2, 3, 4, 5, 6});
    expect(right, [rules.answer]);
    // Someone who moves leaves their seat.
    final moved = rules.play(const [1, 0, 0, 0, 0, 0, 0], const PuzzleMove(3, 1));
    expect(moved.board, [0, 0, 0, 1, 0, 0, 0]);
  });

  test('P11: three statements are false, and each can be disproved', () {
    final rules = rulesOf<TestimonyRules>('P11');
    expect(
      [for (final it in rules.disproof) it.isNotEmpty],
      [true, true, false, false, true, false],
    );
    for (final id in rules.evidence) {
      expect(content.journal.clues, contains(id));
    }
    for (final id in rules.disproof.expand((it) => it)) {
      expect(rules.evidence, contains(id));
    }
  });

  test('P12: only one way down, and a mistake keeps the sketch', () {
    final rules = rulesOf<StairRouteRules>('P12');
    final right = <String>{};
    void climb(List<int> board, String way) {
      if (rules.isSolved(board)) {
        right.add(way);
        return;
      }
      for (final (target, name) in const [(0, 'U'), (1, 'D')]) {
        final result = rules.play(board, PuzzleMove(target));
        if (result.reply == null) climb(result.board, '$way$name');
      }
    }

    climb(rules.start, '');
    expect(right, {'UUDUDD'});

    var board = rules.start;
    String? reply;
    for (final way in const [0, 0, 0]) {
      final result = rules.play(board, PuzzleMove(way));
      board = result.board;
      reply = result.reply;
    }
    // Up from the second landing comes back to the Study.
    expect(reply, 'dark');
    expect(StairRouteRules.lit(board), [5]);
    expect(StairRouteRules.isKnown(board, 2, StairRouteRules.up), isTrue);
  });

  test('P13: of 20 arrangements one balances, at 31 to 31', () {
    final rules = rulesOf<ShelfBalanceRules>('P13');
    final even = PuzzleMap(rules).boards.where(
      (it) => rules.side(it, 0).length == rules.aSide,
    );
    expect(even, hasLength(20));
    final right = even.where(rules.isSolved).single;
    expect(rules.side(right, 0), [1, 3, 5]);
    expect(rules.pull(right), (31, 31));
  });

  test('P14: the fragments lie in one way only, and spell the name', () {
    final rules = rulesOf<NameFragmentRules>('P14');
    var boards = [rules.start];
    for (var i = 0; i < rules.fragments.length; i++) {
      boards = [
        for (final board in boards)
          for (var cell = 1; cell <= rules.cells; cell++)
            if (rules.play(board, PuzzleMove(i, cell)) case MoveResult(
              reply: null,
              board: final after,
            ))
              after,
      ];
    }
    expect(boards, [
      [1, 3, 9, 13],
    ]);
    final letters = rules.letters(boards.single);
    expect(
      [for (var i = 0; i < rules.cells; i++) letters[i]].join(),
      'MATTHIASBRANDRETH',
    );
    expect(rules.play(rules.start, const PuzzleMove(2, 7)).reply, 'edge');
    expect(rules.play(rules.start, const PuzzleMove(2, 1)).reply, 'clash');
  });
}
