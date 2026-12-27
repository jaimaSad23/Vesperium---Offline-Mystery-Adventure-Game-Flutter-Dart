import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/presentation/puzzles/bindery_boards.dart';
import 'package:vesperium/presentation/puzzles/clock_board.dart';
import 'package:vesperium/presentation/puzzles/filing_boards.dart';
import 'package:vesperium/presentation/puzzles/lamps_board.dart';
import 'package:vesperium/presentation/puzzles/page_board.dart';
import 'package:vesperium/presentation/puzzles/puzzle_panel.dart';
import 'package:vesperium/presentation/puzzles/seventh_floor_boards.dart';
import 'package:vesperium/presentation/puzzles/study_boards.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/room_title_card.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';
import 'package:vesperium/presentation/story/chapter_end_panel.dart';
import 'package:vesperium/presentation/story/dialogue_panel.dart';

import 'solutions.dart';

/// Plays the whole chapter through the screens, as a player would, from the
/// Vestibule to the last page. Works in a widget test and on a phone.
///
/// Boards are played through the moves they offer. Their own buttons are
/// tested one by one in puzzle_panel_test.dart.
class ChapterWalk {
  ChapterWalk(this.tester, this.answers);

  final WidgetTester tester;

  /// The IDs of the answers to give where they are offered.
  final List<String> answers;

  RoomStage get _stage => tester.widget<RoomStage>(find.byType(RoomStage));

  GameState get state => _stage.state;

  static bool _isThere(Finder finder) => finder.evaluate().isNotEmpty;

  /// Waits until the light is on: on a phone a room takes a moment to paint.
  Future<void> _untilLit() async {
    for (var i = 0; i < 200; i++) {
      await tester.pumpAndSettle();
      if (_isThere(find.byType(RoomTitleCard))) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('The room stays dark.');
  }

  Future<void> _tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> _touch(String id) async {
    await _untilLit();
    final stage = _stage;
    final object = stage.room.objects.firstWhere((it) => it.id == id);
    final transform = SceneTransform.fit(
      tester.getSize(find.byType(RoomStage)),
    );
    await tester.tapAt(transform.touchArea(object.area).center);
    await _untilLit();
  }

  /// Reads and answers until the room can be used again.
  Future<void> _listen() async {
    for (var i = 0; i < 400; i++) {
      if (_isThere(find.byType(ChapterEndPanel))) return;
      if (_isThere(find.text('Step back'))) {
        await _tap(find.text('Step back'));
      } else if (_isThere(find.byTooltip('Go on'))) {
        await _tap(find.byTooltip('Go on'));
      } else if (_isThere(find.byType(DialoguePanel))) {
        final choices = tester
            .widget<DialoguePanel>(find.byType(DialoguePanel))
            .moment
            .choices;
        final choice = choices.firstWhere(
          (it) => answers.contains(it.id),
          orElse: () => choices.last,
        );
        await _tap(find.text(choice.text));
      } else {
        return;
      }
    }
    fail('The scene does not end.');
  }

  Future<void> _go(List<String> objects) async {
    for (final object in objects) {
      await _touch(object);
      await _listen();
    }
  }

  Future<void> _use(String item, String object) async {
    await _tap(find.byTooltip('Satchel'));
    await _tap(find.byKey(ValueKey('item.$item')));
    await _tap(find.text('Use in the room'));
    await _go([object]);
  }

  void Function(PuzzleMove move) get _board {
    for (final widget in tester.allWidgets) {
      final play = switch (widget) {
        final ClockBoard it => it.onMove,
        final LampsBoard it => it.onMove,
        final PageBoard it => it.onMove,
        final DialsBoard it => it.view.onMove,
        final TubesBoard it => it.view.onMove,
        final InksBoard it => it.view.onMove,
        final StripsBoard it => it.view.onMove,
        final StitchesBoard it => it.view.onMove,
        final SeatsBoard it => it.view.onMove,
        final TestimonyBoard it => it.view.onMove,
        final StairBoard it => it.view.onMove,
        final ShelfBoard it => it.view.onMove,
        final NameBoard it => it.view.onMove,
        _ => null,
      };
      if (play != null) return play;
    }
    fail('There is no board.');
  }

  Future<void> _solve(String object, String puzzleId) async {
    await _touch(object);
    final panel = tester.widget<PuzzlePanel>(find.byType(PuzzlePanel));
    expect(panel.puzzle.id, puzzleId);
    for (final move in solutionOf(panel.puzzle)) {
      _board(move);
      await tester.pumpAndSettle();
    }
    await _listen();
    expect(state.isSolved(puzzleId), isTrue, reason: puzzleId);
    expect(tester.takeException(), isNull, reason: puzzleId);
  }

  Future<void> play() async {
    await _go(['coat', 'register', 'lamp_card', 'last_portrait']);
    await _use('matches', 'desk_lamp');
    await _use('invitation', 'desk_lamp');
    await _solve('clock', 'P02');
    await _go(['reading_room', 'lisle', 'painting', 'lectern']);
    await _solve('desks', 'P03');
    await _go(['case']);
    await _solve('lectern', 'P04');
    await _go(['catalogue_room', 'filing_plate']);
    await _solve('cabinet', 'P05');
    await _solve('valves', 'P06');
    await _go(['bindery', 'nerys', 'ink_chart', 'tool_rack']);
    await _solve('bottles', 'P07');
    await _solve('sorting_table', 'P08');
    await _solve('sewing_frame', 'P09');
    await _go(['catalogue_room', 'reading_room', 'study']);
    await _go(['door_plate', 'cups', 'stair_sketch']);
    await _solve('ferry', 'P10');
    await _solve('evidence_board', 'P11');
    await _solve('seventh_floor', 'P12');
    await _go(['seventh_floor', 'keepers_book', 'your_book']);
    await _solve('leaning_shelf', 'P13');
    await _solve('register', 'P14');
  }
}
