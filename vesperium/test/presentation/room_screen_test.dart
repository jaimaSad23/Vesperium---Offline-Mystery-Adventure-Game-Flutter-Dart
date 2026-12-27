import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';

import '../helpers/app_harness.dart';

RoomStage _stage(WidgetTester tester) =>
    tester.widget<RoomStage>(find.byType(RoomStage));

/// Touches the middle of the object called [id] in the current room.
Future<void> _touch(WidgetTester tester, String id) async {
  final object = _stage(tester).room.objects.firstWhere((it) => it.id == id);
  final transform = SceneTransform.fit(tester.getSize(find.byType(RoomStage)));
  await tester.tapAt(transform.touchArea(object.area).center);
  await tester.pumpAndSettle();
}

Future<void> _pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the invitation leads into the Vestibule', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    expect(find.text('The Vestibule'), findsOneWidget);
  });

  testWidgets('touching an object describes it, and both ways close it', (
    tester,
  ) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));

    await _touch(tester, 'clock');
    expect(find.text('Long-case clock'), findsOneWidget);
    await tapText(tester, 'Step back');
    expect(find.text('Long-case clock'), findsNothing);

    await _touch(tester, 'clock');
    expect(find.text('Long-case clock'), findsOneWidget);
    await _pressBack(tester);
    expect(find.text('Long-case clock'), findsNothing);
    expect(find.text('The Vestibule'), findsOneWidget);
  });

  testWidgets('every room can be walked to, and every object read', (
    tester,
  ) async {
    await openVestibule(
      tester,
      FakeSettingsRepository(stillSettings),
      saves: FakeSaveRepository(openDoorsSave),
    );
    // A walk that uses every door once in each direction.
    const walk = [
      ('reading_room', 'The Great Reading Room'),
      ('catalogue_room', 'The Catalogue Room'),
      ('bindery', 'The Bindery'),
      ('catalogue_room', 'The Catalogue Room'),
      ('reading_room', 'The Great Reading Room'),
      ('study', "The Keeper's Study"),
      ('seventh_floor', 'The Seventh Floor'),
      ('study', "The Keeper's Study"),
      ('reading_room', 'The Great Reading Room'),
      ('vestibule', 'The Vestibule'),
    ];
    final read = <String>{};
    for (final (door, title) in walk) {
      final room = _stage(tester).room;
      for (final object in room.objects.whereType<ExaminableObject>()) {
        // People answer in scenes of their own.
        if (const {'lisle', 'nerys'}.contains(object.id)) continue;
        if (!read.add('${room.id.key}.${object.id}')) continue;
        await _touch(tester, object.id);
        expect(find.text('Step back'), findsOneWidget, reason: object.id);
        await _pressBack(tester);
      }
      await _touch(tester, door);
      expect(find.text(title), findsOneWidget, reason: 'through $door');
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('back pauses, resumes, and keeps your place', (tester) async {
    await openVestibule(
      tester,
      FakeSettingsRepository(stillSettings),
      saves: FakeSaveRepository(openDoorsSave),
    );
    await _touch(tester, 'reading_room');

    await _pressBack(tester);
    expect(find.text('Resume'), findsOneWidget);
    await _pressBack(tester);
    expect(find.text('Resume'), findsNothing);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Settings');
    expect(find.text('Ambience'), findsOneWidget);
    await _pressBack(tester);
    expect(find.text('Resume'), findsOneWidget);

    await tapText(tester, 'Main menu');
    expect(find.text('Leave'), findsOneWidget);
    await tapText(tester, 'Continue');
    expect(find.text('The Great Reading Room'), findsOneWidget);
  });

  testWidgets('the register holds the name that was typed', (tester) async {
    await openMenu(tester, FakeSettingsRepository(stillSettings));
    await tapText(tester, 'The Invitation');
    await tester.enterText(find.byType(EditableText), 'Ada Quill');
    await tapText(tester, 'Enter the library');
    await _touch(tester, 'register');
    expect(find.textContaining('"Ada Quill," it says'), findsOneWidget);
  });

  testWidgets('a locked door explains itself and stays shut', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _touch(tester, 'reading_room');
    expect(find.textContaining('a clock not ticking'), findsOneWidget);
    await tapText(tester, 'Step back');
    expect(find.text('The Vestibule'), findsOneWidget);
  });

  testWidgets('doors cannot be used twice while walking', (tester) async {
    await openVestibule(
      tester,
      FakeSettingsRepository(stillSettings),
      saves: FakeSaveRepository(openDoorsSave),
    );
    final room = _stage(tester).room;
    final door = SceneTransform.fit(
      tester.getSize(find.byType(RoomStage)),
    ).touchArea(room.exits.first.area).center;
    await tester.tapAt(door);
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tapAt(door);
    await _pressBack(tester);
    expect(find.text('The Great Reading Room'), findsOneWidget);
    expect(find.text('Resume'), findsNothing);
  });

  testWidgets('the room works with full motion', (tester) async {
    await startApp(
      tester,
      FakeSettingsRepository(),
      saves: FakeSaveRepository(openDoorsSave),
    );
    Future<void> wait() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    await wait();
    await tester.tap(find.text('The Invitation'));
    await wait();
    await tester.ensureVisible(find.text('Enter the library'));
    await tester.pump();
    await tester.tap(find.text('Enter the library'));
    await wait();
    final stage = _stage(tester);
    stage.onTouched(stage.room.exits.first);
    await wait();
    expect(find.text('The Great Reading Room'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen readers can name and use every object', (tester) async {
    final semantics = tester.ensureSemantics();
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    for (final object in _stage(tester).room.objects) {
      expect(find.bySemanticsLabel(object.label), findsOneWidget);
    }
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    tester.semantics.tap(find.semantics.byLabel('Long-case clock'));
    await tester.pumpAndSettle();
    expect(find.textContaining('eight o\'clock'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('missing content is explained instead of crashing', (
    tester,
  ) async {
    await openMenu(
      tester,
      FakeSettingsRepository(stillSettings),
      content: ContentLoader((_) async => throw PlatformException(code: 'x')),
    );
    await tapText(tester, 'The Invitation');
    expect(find.textContaining('could not be opened'), findsOneWidget);
    expect(find.text('Enter the library'), findsNothing);
  });

  for (final (name, size) in const [
    ('a small phone', Size(640, 360)),
    ('a tablet', Size(1024, 768)),
  ]) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('panels fit $name at text scale $textScale', (tester) async {
        await openVestibule(
          tester,
          FakeSettingsRepository(stillSettings),
          size: size,
          textScale: textScale,
        );
        await _touch(tester, 'last_portrait');
        expect(tester.takeException(), isNull);
        await _pressBack(tester);
        await _pressBack(tester);
        expect(find.text('Resume'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
