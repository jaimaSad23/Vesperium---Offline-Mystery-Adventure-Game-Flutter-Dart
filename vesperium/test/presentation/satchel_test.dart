import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';

import '../helpers/app_harness.dart';

RoomStage _stage(WidgetTester tester) =>
    tester.widget<RoomStage>(find.byType(RoomStage));

Future<void> _touch(WidgetTester tester, String id) async {
  final object = _stage(tester).room.objects.firstWhere((it) => it.id == id);
  final transform = SceneTransform.fit(tester.getSize(find.byType(RoomStage)));
  await tester.tapAt(transform.touchArea(object.area).center);
  await tester.pumpAndSettle();
}

Future<void> _openSatchel(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Satchel'));
  await tester.pumpAndSettle();
}

Future<void> _touchItem(WidgetTester tester, String id) async {
  final tile = find.byKey(ValueKey('item.$id'));
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

/// Takes [item] in hand and uses it on [object].
Future<void> _use(WidgetTester tester, String item, String object) async {
  await _openSatchel(tester);
  await _touchItem(tester, item);
  await tapText(tester, 'Use in the room');
  await _touch(tester, object);
}

void main() {
  testWidgets('a found item is announced and carried', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _touch(tester, 'coat');
    expect(find.text('In your satchel: A box of matches'), findsOneWidget);
    await tapText(tester, 'Step back');

    await _openSatchel(tester);
    expect(find.text('A box of matches'), findsOneWidget);
    expect(find.textContaining('Harbour Safety Matches'), findsOneWidget);
    await _touchItem(tester, 'invitation');
    expect(find.textContaining('lemon'), findsOneWidget);
    await tester.tap(find.byTooltip('Close satchel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('lemon'), findsNothing);
  });

  testWidgets('the first puzzle can be solved by hand', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _touch(tester, 'coat');
    await tapText(tester, 'Step back');

    await _use(tester, 'matches', 'desk_lamp');
    expect(find.textContaining('The match flares'), findsOneWidget);
    expect(_stage(tester).state.flags, contains('lamp_lit'));
    await tapText(tester, 'Step back');

    await _use(tester, 'invitation', 'desk_lamp');
    expect(find.textContaining('Set the clock'), findsOneWidget);
    expect(_stage(tester).state.clues, contains('C07'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a held item can be put away', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _openSatchel(tester);
    await tapText(tester, 'Use in the room');
    expect(find.textContaining('touch something'), findsOneWidget);
    await tester.tap(find.byTooltip('Put away'));
    await tester.pumpAndSettle();
    expect(find.textContaining('touch something'), findsNothing);
    expect(find.text('Resume'), findsNothing);
  });

  testWidgets('two items can be combined', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _openSatchel(tester);
    expect(find.text('Combine'), findsNothing);
    await tester.tap(find.byTooltip('Close satchel'));
    await tester.pumpAndSettle();
    await _touch(tester, 'coat');
    await tapText(tester, 'Step back');

    await _openSatchel(tester);
    await _touchItem(tester, 'invitation');
    await tapText(tester, 'Combine');
    expect(find.text('Choose what to combine it with.'), findsOneWidget);
    await _touchItem(tester, 'matches');
    expect(find.text('The invitation and a box of matches'), findsOneWidget);
    expect(find.textContaining('bare flame'), findsOneWidget);

    // Closing the answer returns to the satchel.
    await tapText(tester, 'Step back');
    expect(find.text('Satchel'), findsOneWidget);
  });

  testWidgets('a game continues after a restart, or begins again', (
    tester,
  ) async {
    final saves = FakeSaveRepository();
    final settings = FakeSettingsRepository(stillSettings);
    await openVestibule(tester, settings, saves: saves);
    await _touch(tester, 'coat');
    await tester.pumpWidget(const SizedBox());

    await openMenu(tester, settings, saves: saves);
    expect(find.text('The Invitation'), findsNothing);
    await tapText(tester, 'Continue');
    await _openSatchel(tester);
    expect(find.text('A box of matches'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await openMenu(tester, settings, saves: saves);
    await tapText(tester, 'Begin again');
    await tapText(tester, 'Keep my place');
    expect(find.text('Continue'), findsOneWidget);
    await tapText(tester, 'Begin again');
    await tapText(tester, 'Forget and begin again');
    expect(find.text('You have been appointed.'), findsOneWidget);
    await tapText(tester, 'Enter the library');
    expect(_stage(tester).state.items, ['invitation']);
  });

  testWidgets('the satchel is usable with a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _touch(tester, 'coat');
    await tapText(tester, 'Step back');
    await _openSatchel(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tapText(tester, 'Combine');
    expect(
      find.bySemanticsLabel('Combine with The invitation'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  for (final (name, size) in const [
    ('a small phone', Size(640, 360)),
    ('a tablet', Size(1024, 768)),
  ]) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('the satchel fits $name at text scale $textScale', (
        tester,
      ) async {
        await openVestibule(
          tester,
          FakeSettingsRepository(stillSettings),
          size: size,
          textScale: textScale,
        );
        await _touch(tester, 'coat');
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Step back');
        await _openSatchel(tester);
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Use in the room');
        expect(find.textContaining('touch something'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
