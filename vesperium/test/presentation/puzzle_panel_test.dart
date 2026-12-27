import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/puzzles/puzzle_panel.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';
import 'package:vesperium/presentation/story/dialogue_panel.dart';

import '../helpers/app_harness.dart';

/// A game about to meet [puzzle], in the room where it stands.
FakeSaveRepository _before(String puzzle) {
  final (room, clues, items) = switch (puzzle) {
    'P02' => ('vestibule', ['C03', 'C07'], <String>[]),
    'P03' => ('reading_room', ['C09'], <String>[]),
    'P04' => ('reading_room', ['C11'], <String>[]),
    'P05' => ('catalogue_room', ['C13', 'C14'], <String>[]),
    'P06' => ('catalogue_room', ['C16'], ['capsule']),
    'P07' => ('bindery', ['C18', 'C19'], ['blotting_sheet']),
    'P08' => ('bindery', ['C22'], <String>[]),
    'P09' => ('bindery', ['C23'], <String>[]),
    'P10' => ('study', ['C12', 'C23'], <String>[]),
    'P11' => (
      'study',
      ['C03', 'C10', 'C17', 'C18', 'C22', 'C24', 'C28', 'C31'],
      <String>[],
    ),
    'P12' => ('study', ['C30'], ['lantern']),
    'P13' => ('seventh_floor', ['C12', 'C31', 'C33'], <String>[]),
    _ => ('seventh_floor', nameClues, ['keepers_pen']),
  };
  final number = int.parse(puzzle.substring(1));
  return FakeSaveRepository(
    savedStory(
      room: room,
      clues: ['C01', ...clues],
      items: ['invitation', ...items],
      decisions: const {'leaf': 'kept'},
      solved: [
        for (var i = 1; i < number; i++) 'P${'$i'.padLeft(2, '0')}',
      ],
    ),
  );
}

const _objects = {
  'P02': 'clock',
  'P03': 'desks',
  'P04': 'lectern',
  'P05': 'cabinet',
  'P06': 'valves',
  'P07': 'bottles',
  'P08': 'sorting_table',
  'P09': 'sewing_frame',
  'P10': 'ferry',
  'P11': 'evidence_board',
  'P12': 'seventh_floor',
  'P13': 'leaning_shelf',
  'P14': 'register',
};

RoomStage _stage(WidgetTester tester) =>
    tester.widget<RoomStage>(find.byType(RoomStage));

Future<void> _touch(WidgetTester tester, String id) async {
  final object = _stage(tester).room.objects.firstWhere((it) => it.id == id);
  final transform = SceneTransform.fit(tester.getSize(find.byType(RoomStage)));
  await tester.tapAt(transform.touchArea(object.area).center);
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  String puzzle, {
  Size size = const Size(914, 411),
  double textScale = 1,
}) async {
  await openMenu(
    tester,
    FakeSettingsRepository(stillSettings),
    size: size,
    textScale: textScale,
    saves: _before(puzzle),
  );
  await tapText(tester, 'Continue');
  await _touch(tester, _objects[puzzle]!);
  expect(find.byType(PuzzlePanel), findsOneWidget);
}

Future<void> _press(WidgetTester tester, String tooltip) async {
  await tester.ensureVisible(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> _touchLamp(WidgetTester tester, int number) async {
  await tester.tap(find.byKey(ValueKey('lamp $number')));
  await tester.pumpAndSettle();
}

/// Touches each of the things with these keys, in order.
Future<void> _touchAll(WidgetTester tester, List<String> keys) async {
  for (final key in keys) {
    final thing = find.byKey(ValueKey(key));
    await tester.ensureVisible(thing);
    await tester.pumpAndSettle();
    await tester.tap(thing);
    await tester.pumpAndSettle();
  }
}

/// Checks that [puzzle] is solved and has its last word, and closes it.
Future<void> _finish(WidgetTester tester, String puzzle, String word) async {
  expect(_stage(tester).state.isSolved(puzzle), isTrue);
  expect(find.textContaining(word), findsWidgets);
  await tapText(tester, 'Step back');
  expect(find.byType(PuzzlePanel), findsNothing);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('the clock is set with buttons, and opens the doors', (
    tester,
  ) async {
    await _open(tester, 'P02');
    expect(find.text('8:00'), findsOneWidget);
    await tapText(tester, 'Release the pendulum');
    expect(find.textContaining('not that minute'), findsOneWidget);

    await _press(tester, 'Hour hand forward');
    expect(find.textContaining('not that minute'), findsNothing);
    await _press(tester, 'Minute hand forward');
    await _press(tester, 'Minute hand forward');
    expect(find.text('9:10'), findsOneWidget);
    await tapText(tester, 'Release the pendulum');
    expect(find.textContaining('unlock themselves'), findsOneWidget);

    // Closing the last word returns to the room, and the door opens.
    await tapText(tester, 'Step back');
    expect(find.byType(PuzzlePanel), findsNothing);
    await _touch(tester, 'reading_room');
    expect(find.text('The Great Reading Room'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hands can be dragged', (tester) async {
    await _open(tester, 'P02');
    final face = tester.getRect(find.byKey(const ValueKey('clock face')));
    final centre = face.center;
    final reach = face.width * 0.35;
    // The long hand from twelve to three.
    final drag = await tester.startGesture(centre - Offset(0, reach));
    await drag.moveTo(centre + Offset(reach * 0.7, -reach * 0.7));
    await drag.moveTo(centre + Offset(reach, 0));
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text('8:15'), findsOneWidget);
  });

  testWidgets('a puzzle can be left, resumed and started over', (
    tester,
  ) async {
    await _open(tester, 'P02');
    await _press(tester, 'Hour hand forward');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PuzzlePanel), findsNothing);
    expect(find.text('Resume'), findsNothing);

    await _touch(tester, 'clock');
    expect(find.text('9:00'), findsOneWidget);
    await _press(tester, 'Start over');
    expect(find.text('8:00'), findsOneWidget);
    await _press(tester, 'Close puzzle');
    expect(find.byType(PuzzlePanel), findsNothing);
  });

  testWidgets('the lamps are solved by touch', (tester) async {
    await _open(tester, 'P03');
    await _touchLamp(tester, 2);
    expect(_stage(tester).state.puzzles['P03']!.board, [1, 1, 1, 0, 0, 0, 0]);
    await _touchLamp(tester, 4);
    await _touchLamp(tester, 6);
    expect(find.textContaining('two dark places'), findsOneWidget);
    await tapText(tester, 'Step back');
    await _touch(tester, 'catalogue_room');
    expect(find.text('The Catalogue Room'), findsOneWidget);
  });

  testWidgets('the changed words are found by touch', (tester) async {
    await _open(tester, 'P04');
    await tapText(tester, 'great');
    expect(find.textContaining('where he left it'), findsOneWidget);
    for (final word in const ['open', 'drawer,', 'named', 'nobody.']) {
      await tapText(tester, word);
    }
    expect(find.text('So far: open, drawer, named, nobody'), findsOneWidget);
    // "the" stands in several places; the one that changed is in "the book".
    final the = find.byKey(const ValueKey('word 16'));
    await tester.ensureVisible(the);
    await tester.pumpAndSettle();
    await tester.tap(the);
    await tester.pumpAndSettle();
    expect(find.textContaining('hold still'), findsOneWidget);
    expect(find.textContaining('In your journal'), findsOneWidget);
    expect(_stage(tester).state.clues, contains('C13'));
  });

  testWidgets('P05: the drawer is dialled', (tester) async {
    await _open(tester, 'P05');
    await tapText(tester, 'Pull the drawer');
    expect(find.textContaining('The drawer is locked'), findsOneWidget);
    for (final (dial, turns) in const [(1, 6), (2, 5), (3, 2)]) {
      for (var i = 0; i < turns; i++) {
        await _press(tester, 'Dial $dial up');
      }
    }
    await tapText(tester, 'Pull the drawer');
    expect(
      find.text('In your satchel: A request capsule'),
      findsOneWidget,
    );
    await _finish(tester, 'P05', 'Status: overdue');
  });

  testWidgets('P06: the capsule is routed', (tester) async {
    await _open(tester, 'P06');
    await tapText(tester, 'Send the capsule');
    expect(find.textContaining('Ink wet'), findsOneWidget);
    await _touchAll(tester, ['valve 1', 'valve 4']);
    await tapText(tester, 'Send the capsule');
    await _finish(tester, 'P06', 'thumps under the stamp');
    await _touch(tester, 'bindery');
    expect(find.text('The Bindery'), findsOneWidget);
  });

  testWidgets('P07: the inks are tested and named', (tester) async {
    await _open(tester, 'P07');
    await _touchAll(tester, ['test 0']);
    expect(find.text('reddens'), findsOneWidget);
    await tapText(tester, 'Compare with the chart');
    expect(find.textContaining('without a name'), findsOneWidget);
    for (final (name, touches) in const [
      ('name 15', 3),
      ('name 16', 4),
      ('name 17', 1),
      ('name 18', 2),
      ('name 19', 1),
    ]) {
      await _touchAll(tester, List.filled(touches, name));
    }
    await tapText(tester, 'Compare with the chart');
    await _finish(tester, 'P07', "That's a person's ink");
  });

  testWidgets('P08: the strips change places', (tester) async {
    await _open(tester, 'P08');
    await _touchAll(tester, [
      ...['strip 3', 'strip 1'],
      ...['strip 5', 'strip 2'],
      ...['strip 0', 'strip 4'],
    ]);
    await _finish(tester, 'P08', 'let nobody see it');
  });

  testWidgets('P09: the thread is pulled, and can be taken back', (
    tester,
  ) async {
    await _open(tester, 'P09');
    await _touchAll(tester, ['hole C']);
    expect(find.textContaining('have a knot'), findsOneWidget);
    await _touchAll(tester, ['hole A', 'hole C']);
    await tapText(tester, 'Take back a stitch');
    expect(find.text('The thread so far: A'), findsOneWidget);
    await _touchAll(tester, [
      for (final hole in 'BCDEFACEB'.split('')) 'hole $hole',
    ]);
    expect(find.text('In your satchel: The Study key'), findsOneWidget);
    await _finish(tester, 'P09', 'steady hands');
  });

  testWidgets('P10: the passengers are seated', (tester) async {
    await _open(tester, 'P10');
    await _touchAll(tester, [
      for (final (who, seat) in const [
        (1, 1),
        (2, 2),
        (3, 3),
        (4, 4),
        (5, 6),
        (6, 7),
      ]) ...['passenger $who', 'seat $seat'],
    ]);
    await _finish(tester, 'P10', 'The name on it is Rowan Vale');
  });

  testWidgets('P11: the evidence is pinned, and Nerys comes', (tester) async {
    await _open(tester, 'P11');
    // Only what has been found can be pinned.
    expect(find.byKey(const ValueKey('evidence C04')), findsNothing);
    await _touchAll(tester, ['statement 3', 'evidence C22']);
    expect(find.textContaining('agrees with him there'), findsOneWidget);
    await _touchAll(tester, [
      ...['statement 1', 'evidence C03'],
      ...['statement 2', 'evidence C22'],
      ...['statement 5', 'evidence C17'],
    ]);
    await _finish(tester, 'P11', 'a floorboard creaks');
    expect(find.byType(DialoguePanel), findsOneWidget);
    expect(find.textContaining('at the door of the Study'), findsOneWidget);
  });

  testWidgets('P12: the stair is climbed downwards', (tester) async {
    await _open(tester, 'P12');
    await tapText(tester, 'Down');
    await tapText(tester, 'Up');
    expect(find.textContaining('Every lamp goes out'), findsOneWidget);
    expect(
      find.text('The sketch: 2 up to 5; 5 down to 2.'),
      findsOneWidget,
    );
    for (final way in const ['Up', 'Up', 'Down', 'Up', 'Down', 'Down']) {
      await tapText(tester, way);
    }
    await _finish(tester, 'P12', 'has a seven on it');
    await _touch(tester, 'seventh_floor');
    expect(find.text('The Seventh Floor'), findsOneWidget);
  });

  testWidgets('P13: the shelf is balanced', (tester) async {
    await _open(tester, 'P13');
    expect(find.text('Left pulls 42. Right pulls 23.'), findsOneWidget);
    await _touchAll(tester, ['book 1']);
    expect(find.text('Three to a side.'), findsOneWidget);
    await _touchAll(tester, ['book 3', 'book 4', 'book 6']);
    expect(find.text("In your satchel: The Keeper's pen"), findsOneWidget);
    await _finish(tester, 'P13', 'The six stop leaning');
  });

  testWidgets('P14: the name is laid out, and the end begins', (tester) async {
    await _open(tester, 'P14');
    await _touchAll(tester, ['fragment 3', 'cell 1']);
    expect(find.textContaining('Two letters cannot'), findsOneWidget);
    await _touchAll(tester, [
      ...['fragment 1', 'cell 1'],
      ...['fragment 2', 'cell 3'],
      ...['fragment 3', 'cell 9'],
      ...['fragment 4', 'cell 13'],
    ]);
    await _finish(tester, 'P14', 'MATTHIAS BRANDRETH');
    expect(find.byType(DialoguePanel), findsOneWidget);
  });

  testWidgets('hints open in the journal, one at a time', (tester) async {
    await _open(tester, 'P03');
    await _press(tester, 'Hints for this puzzle');
    expect(find.text('No hints read'), findsOneWidget);
    await tapText(tester, 'Give me a hint');
    expect(find.textContaining('worth repeating'), findsOneWidget);
    await tapText(tester, 'Another hint');
    await tapText(tester, 'Another hint');
    expect(find.text('3 of 3 hints read'), findsOneWidget);
    expect(find.text('Another hint'), findsNothing);

    await _press(tester, 'Close journal');
    expect(find.byType(PuzzlePanel), findsOneWidget);
    await _touchLamp(tester, 1);
    expect(_stage(tester).state.puzzles['P03']!.hintsRead, 3);
  });

  testWidgets('the evidence can be looked up in the middle of a puzzle', (
    tester,
  ) async {
    await _open(tester, 'P02');
    await _press(tester, 'Look in the journal');
    await tapText(tester, 'The lamp-round card');
    expect(find.textContaining('Bindery 8:55'), findsOneWidget);
    await _press(tester, 'Close journal');
    expect(find.text('8:00'), findsOneWidget);
  });

  testWidgets('solving works with full motion', (tester) async {
    await startApp(tester, FakeSettingsRepository(), saves: _before('P03'));
    Future<void> wait() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    await wait();
    await tester.tap(find.text('Continue'));
    await wait();
    final stage = _stage(tester);
    stage.onTouched(stage.room.objects.firstWhere((it) => it.id == 'desks'));
    await wait();
    for (final lamp in const [2, 4, 6]) {
      await tester.tap(find.byKey(ValueKey('lamp $lamp')));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Step back'), findsNothing);
    await wait();
    expect(find.text('Step back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final puzzle in _objects.keys) {
    testWidgets('$puzzle is usable with a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(tester, puzzle, size: const Size(1280, 1100));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });

    for (final (name, size) in const [
      ('a small phone', Size(640, 360)),
      ('a tablet', Size(1024, 768)),
    ]) {
      for (final textScale in const [1.0, 2.0]) {
        testWidgets('$puzzle fits $name at text scale $textScale', (
          tester,
        ) async {
          await _open(tester, puzzle, size: size, textScale: textScale);
          expect(tester.takeException(), isNull);
          await _press(tester, 'Hints for this puzzle');
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
