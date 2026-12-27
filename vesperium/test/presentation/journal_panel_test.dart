import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/journal/clue_picture.dart';
import 'package:vesperium/presentation/journal/journal_panel.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';

import '../helpers/app_harness.dart';

RoomStage _stage(WidgetTester tester) =>
    tester.widget<RoomStage>(find.byType(RoomStage));

/// Examines [id] and closes what it says.
Future<void> _examine(WidgetTester tester, String id) async {
  final object = _stage(tester).room.objects.firstWhere((it) => it.id == id);
  final transform = SceneTransform.fit(tester.getSize(find.byType(RoomStage)));
  await tester.tapAt(transform.touchArea(object.area).center);
  await tester.pumpAndSettle();
  await tapText(tester, 'Step back');
}

Future<void> _openJournal(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Journal'));
  await tester.pumpAndSettle();
}

Future<void> _chooseClue(WidgetTester tester, String id) async {
  final entry = find.byKey(ValueKey('clue.$id'));
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a clue is announced, counted, and read', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    // The invitation itself is the first clue.
    expect(find.text('1'), findsOneWidget);

    await _examine(tester, 'last_portrait');
    expect(find.text('2'), findsOneWidget);

    await _openJournal(tester);
    await _chooseClue(tester, 'C05');
    expect(find.textContaining('What is left: MA'), findsOneWidget);
    expect(find.byType(CluePicture), findsWidgets);
    expect(_stage(tester).state.readClues, {'C05'});

    await tester.tap(find.byTooltip('Close journal'));
    await tester.pumpAndSettle();
    expect(find.byType(JournalPanel), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('two clues are connected, and a theory moves', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _examine(tester, 'coat');
    await _examine(tester, 'last_portrait');
    await _openJournal(tester);
    expect(find.textContaining('Two of these belong together'), findsOneWidget);

    await _chooseClue(tester, 'C04');
    await tapText(tester, 'Connect with');
    await _chooseClue(tester, 'C05');
    expect(find.byType(CluePair), findsOneWidget);
    expect(find.textContaining('the last portrait. The Keeper'), findsOneWidget);
    expect(find.text('Connections'), findsOneWidget);

    await tapText(tester, 'Theories');
    await tapText(tester, 'Who was the Keeper before me?');
    expect(find.text('Doubtful'), findsWidgets);
    expect(find.textContaining('are the same man'), findsOneWidget);

    await tapText(tester, 'People');
    await tapText(tester, 'The Keeper before me');
    expect(find.textContaining('could not sign it'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wrong pair says so kindly, and can be tried again', (
    tester,
  ) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _examine(tester, 'register');
    await _openJournal(tester);
    await _chooseClue(tester, 'C01');
    await tapText(tester, 'Connect with');
    await _chooseClue(tester, 'C02');
    expect(find.text('Nothing holds'), findsOneWidget);
    expect(_stage(tester).state.links, isEmpty);

    await tapText(tester, 'Try another');
    expect(find.textContaining('Choose from the left'), findsOneWidget);
    await tapText(tester, 'Never mind');
    expect(find.textContaining('Choose from the left'), findsNothing);
  });

  testWidgets('back closes the journal', (tester) async {
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    await _openJournal(tester);
    expect(find.byType(JournalPanel), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(JournalPanel), findsNothing);
    expect(find.text('Resume'), findsNothing);
  });

  testWidgets('the journal is usable with a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await openVestibule(tester, FakeSettingsRepository(stillSettings));
    expect(find.bySemanticsLabel('Journal, 1 new'), findsOneWidget);
    await _openJournal(tester);
    expect(
      find.bySemanticsLabel('The unsigned invitation, new'),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('the journal works with full motion', (tester) async {
    await startApp(tester, FakeSettingsRepository());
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
    await tester.tap(find.byTooltip('Journal'));
    await wait();
    await tester.tap(find.text('Theories'));
    await tester.pump(const Duration(milliseconds: 100));
    await wait();
    expect(find.text('Who wrote to me?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size) in const [
    ('a small phone', Size(640, 360)),
    ('a tablet', Size(1024, 768)),
  ]) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('the journal fits $name at text scale $textScale', (
        tester,
      ) async {
        await openVestibule(
          tester,
          FakeSettingsRepository(stillSettings),
          size: size,
          textScale: textScale,
        );
        await _examine(tester, 'coat');
        await _examine(tester, 'last_portrait');
        await _openJournal(tester);
        await _chooseClue(tester, 'C04');
        await tapText(tester, 'Connect with');
        await _chooseClue(tester, 'C05');
        expect(tester.takeException(), isNull);
        await tapText(tester, 'Theories');
        await tapText(tester, 'People');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
