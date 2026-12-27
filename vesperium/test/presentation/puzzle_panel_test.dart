import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/puzzles/puzzle_panel.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';

import '../helpers/app_harness.dart';

/// A game about to meet [puzzle], in the room where it stands.
FakeSaveRepository _before(String puzzle) {
  const clock = '"P02":{"board":[9,2,1],"hintsRead":0}';
  const lamps = '"P03":{"board":[1,1,0,1,0,1,1],"hintsRead":0}';
  final (room, clues, solved) = switch (puzzle) {
    'P02' => ('vestibule', '"C01","C03","C07"', ''),
    'P03' => ('reading_room', '"C01","C09"', ',$clock'),
    _ => ('reading_room', '"C01","C11"', ',$clock,$lamps'),
  };
  return FakeSaveRepository(
    '{"schemaVersion":3,"state":{"room":"$room","items":["invitation"],'
    '"clues":[$clues],"flags":[],"links":[],"readClues":[],"puzzles":{'
    '"P01":{"board":[1],"hintsRead":0}$solved},"hasEntered":true}}',
  );
}

const _objects = {'P02': 'clock', 'P03': 'desks', 'P04': 'lectern'};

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
