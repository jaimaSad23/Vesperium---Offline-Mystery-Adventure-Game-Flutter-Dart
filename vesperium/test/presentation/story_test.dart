import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';
import 'package:vesperium/presentation/story/chapter_end_panel.dart';
import 'package:vesperium/presentation/story/dialogue_panel.dart';

import '../helpers/app_harness.dart';

RoomStage _stage(WidgetTester tester) =>
    tester.widget<RoomStage>(find.byType(RoomStage));

Future<void> _touch(WidgetTester tester, String id) async {
  final object = _stage(tester).room.objects.firstWhere((it) => it.id == id);
  final transform = SceneTransform.fit(tester.getSize(find.byType(RoomStage)));
  await tester.tapAt(transform.touchArea(object.area).center);
  await tester.pumpAndSettle();
}

Future<void> _continue(
  WidgetTester tester,
  String save, {
  Size size = const Size(914, 411),
  double textScale = 1,
}) async {
  await openMenu(
    tester,
    FakeSettingsRepository(stillSettings),
    size: size,
    textScale: textScale,
    saves: FakeSaveRepository(save),
  );
  await tapText(tester, 'Continue');
}

/// Goes on until [text] can be seen.
Future<void> _until(WidgetTester tester, String text) async {
  for (var i = 0; i < 60; i++) {
    if (find.text(text).evaluate().isNotEmpty) return;
    await tester.tap(find.byTooltip('Go on'));
    await tester.pumpAndSettle();
  }
  fail('"$text" never came.');
}

String _finaleSave(String leaf, [List<String> more = const []]) => savedStory(
  room: 'seventh_floor',
  clues: ['C01', 'C31', ...more],
  solved: const ['P01', 'P14'],
  decisions: {'leaf': leaf},
);

void main() {
  testWidgets('a conversation can be held', (tester) async {
    await _continue(tester, savedStory());
    await _touch(tester, 'lisle');
    expect(find.textContaining('puts down his pen'), findsOneWidget);
    expect(
      find.text("In your journal: Mr. Lisle's account"),
      findsOneWidget,
    );
    await _until(tester, 'What is on the seventh floor?');
    expect(find.text('Mr. Lisle'), findsOneWidget);
    expect(find.byTooltip('Go on'), findsNothing);

    await tapText(tester, 'What is on the seventh floor?');
    expect(find.textContaining('Only books'), findsOneWidget);
    await _until(tester, 'Nothing for now.');
    expect(find.text('What is on the seventh floor?'), findsNothing);
    await tapText(tester, 'Nothing for now.');
    expect(find.byType(DialoguePanel), findsNothing);

    // The room can be used again.
    await _touch(tester, 'painting');
    expect(find.text('Step back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('touching anywhere goes on, and back pauses', (tester) async {
    await _continue(tester, savedStory());
    await _touch(tester, 'lisle');
    await tester.tapAt(const Offset(450, 60));
    await tester.pumpAndSettle();
    expect(find.textContaining('You are expected'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);
    await tapText(tester, 'Resume');
    expect(find.textContaining('You are expected'), findsOneWidget);
  });

  testWidgets('a scene goes on where the game was closed', (tester) async {
    await _continue(
      tester,
      savedStory(scene: {'id': 'lisle', 'part': 'seventh', 'line': 1}),
    );
    expect(find.textContaining('one volume wanting'), findsOneWidget);
  });

  testWidgets('the leaf is asked for on walking in', (tester) async {
    await _continue(
      tester,
      savedStory(
        room: 'catalogue_room',
        items: const ['invitation', 'study_key'],
      ),
    );
    await _touch(tester, 'reading_room');
    expect(find.byType(DialoguePanel), findsOneWidget);
    await _until(tester, 'Give him the leaf.');
    await tapText(tester, 'Give him the leaf.');
    expect(
      find.text("In your journal: Lisle's private tally"),
      findsOneWidget,
    );
    expect(_stage(tester).state.decisions, {'leaf': 'given'});
  });

  testWidgets('the chapter ends, and can end another way', (tester) async {
    await _continue(tester, _finaleSave('kept'));
    await _touch(tester, 'register');
    await _until(tester, 'Write his name in place of mine.');
    expect(find.textContaining('One sheet, two leaves'), findsNothing);
    await tapText(tester, 'Write his name in place of mine.');
    await _until(tester, 'The Returned');
    expect(find.byType(ChapterEndPanel), findsOneWidget);
    expect(find.textContaining('a third way'), findsOneWidget);

    await tapText(tester, 'Return to the pen');
    await tapText(tester, 'Leave my name. Stamp his on the spine of his book.');
    await _until(tester, 'The Appointment');
    expect(
      find.text('Endings seen: The Returned, The Appointment'),
      findsOneWidget,
    );

    await tapText(tester, 'Main menu');
    await tapText(tester, 'Continue');
    expect(find.text('The Appointment'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the third way is shown to those who found it', (tester) async {
    await _continue(tester, _finaleSave('given', const ['C06', 'C21']));
    await _touch(tester, 'register');
    await _until(tester, 'One sheet, two leaves. Bind both names.');
    await tapText(tester, 'One sheet, two leaves. Bind both names.');
    await _until(tester, 'The Shared Leaf');
    expect(find.textContaining('a third way'), findsNothing);
  });

  testWidgets('words appear one by one, and a touch finishes them', (
    tester,
  ) async {
    await startApp(
      tester,
      FakeSettingsRepository(),
      saves: FakeSaveRepository(
        savedStory(scene: {'id': 'lisle', 'part': 'chosen', 'line': 0}),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.tap(find.text('Continue'));
    // Long enough to walk in, and too short to say it all.
    for (var i = 0; i < 18; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('The house did'), findsOneWidget);
    await tester.tap(find.byTooltip('Go on'));
    await tester.pump();
    expect(find.textContaining('The house did'), findsOneWidget);
    await tester.tap(find.byTooltip('Go on'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('straightens a sheet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the story is usable with a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _continue(tester, savedStory(), size: const Size(1280, 1100));
    expect(find.bySemanticsLabel('A man at the far desk'), findsOneWidget);
    await _touch(tester, 'lisle');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await _until(tester, 'Nothing for now.');
    expect(
      find.bySemanticsLabel('Mr. Lisle: What may I look up for you?'),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  for (final (name, size) in const [
    ('a small phone', Size(640, 360)),
    ('a tablet', Size(1024, 768)),
  ]) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('the story fits $name at text scale $textScale', (
        tester,
      ) async {
        await _continue(
          tester,
          _finaleSave('given', const ['C06', 'C21']),
          size: size,
          textScale: textScale,
        );
        await _touch(tester, 'register');
        await _until(tester, 'Write his name in place of mine.');
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Write his name in place of mine.');
        await _until(tester, 'The Returned');
        await tester.ensureVisible(find.text('Main menu'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
