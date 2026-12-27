import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/room/room_stage.dart';

import '../helpers/app_harness.dart';

Future<void> _open(
  WidgetTester tester,
  FakeSaveRepository saves, {
  Size size = const Size(914, 411),
  double textScale = 1,
}) => openMenu(
  tester,
  FakeSettingsRepository(stillSettings),
  size: size,
  textScale: textScale,
  saves: saves,
);

void _touch(WidgetTester tester, String id) {
  final stage = tester.widget<RoomStage>(find.byType(RoomStage));
  stage.onTouched(stage.room.objects.firstWhere((it) => it.id == id));
}

void main() {
  testWidgets('a recovered game says so, and can be continued', (tester) async {
    await _open(tester, FakeSaveRepository('{', savedStory()));
    expect(find.textContaining('just before it'), findsOneWidget);
    await tapText(tester, 'Continue');
    expect(find.text('The Great Reading Room'), findsOneWidget);
  });

  testWidgets('a lost game says so, and a new one can begin', (tester) async {
    await _open(tester, FakeSaveRepository('{', '{'));
    expect(find.textContaining('put aside'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    await tapText(tester, 'The Invitation');
    await tapText(tester, 'Enter the library');
    expect(find.text('The Vestibule'), findsOneWidget);
  });

  testWidgets('a newer game waits for an update, or is given up', (
    tester,
  ) async {
    await _open(
      tester,
      FakeSaveRepository('{"schemaVersion":99,"state":{}}'),
    );
    expect(find.textContaining('newer version'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(find.text('The Invitation'), findsNothing);
    await tapText(tester, 'Begin again');
    expect(find.textContaining('will be put aside'), findsOneWidget);
    await tapText(tester, 'Forget and begin again');
    expect(find.text('You have been appointed.'), findsOneWidget);
  });

  testWidgets('the player is told when nothing is being saved', (tester) async {
    final saves = FakeSaveRepository(savedStory());
    await _open(tester, saves);
    await tapText(tester, 'Continue');
    expect(find.text('Not being saved'), findsNothing);

    saves.isFull = true;
    _touch(tester, 'rules');
    await tester.pumpAndSettle();
    expect(find.text('Not being saved'), findsOneWidget);
    await tapText(tester, 'Step back');
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.textContaining('may be full'), findsOneWidget);
    await tapText(tester, 'Resume');

    // Putting the app away tries once more.
    saves.isFull = false;
    await tellLifecycle(tester, 'hidden');
    await tellLifecycle(tester, 'resumed');
    await tester.pumpAndSettle();
    expect(find.text('Not being saved'), findsNothing);
  });

  for (final (name, size) in const [
    ('a small phone', Size(640, 360)),
    ('a tablet', Size(1024, 768)),
  ]) {
    testWidgets('the notices fit $name with large text', (tester) async {
      final saves = FakeSaveRepository(savedStory())..broken = true;
      await _open(tester, saves, size: size, textScale: 2);
      expect(find.textContaining('nothing will be saved'), findsOneWidget);
      await tapText(tester, 'The Invitation');
      await tapText(tester, 'Enter the library');
      expect(find.text('Not being saved'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
