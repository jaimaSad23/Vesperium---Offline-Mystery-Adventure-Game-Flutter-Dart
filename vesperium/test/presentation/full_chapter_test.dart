import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/presentation/puzzles/clock_board.dart';
import 'package:vesperium/presentation/puzzles/puzzle_panel.dart';
import 'package:vesperium/presentation/room/room_screen.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/story/dialogue_panel.dart';

import '../helpers/app_harness.dart';
import '../helpers/chapter_walk.dart';
import '../helpers/solutions.dart';

/// Lets [count] tenths of a second pass while things are moving.
Future<void> _wait(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  for (final (answers, title) in const [
    (['keep', 'write_his'], 'The Returned'),
    (['give', 'keep_mine'], 'The Appointment'),
  ]) {
    testWidgets('the chapter is played on the screen, to $title', (
      tester,
    ) async {
      final saves = FakeSaveRepository();
      await openVestibule(
        tester,
        FakeSettingsRepository(stillSettings),
        saves: saves,
      );
      await ChapterWalk(tester, answers).play();
      expect(find.text(title), findsOneWidget);
      expect(tester.takeException(), isNull);

      // The ending is still there after closing the game.
      await tester.pumpWidget(const SizedBox());
      await openMenu(
        tester,
        FakeSettingsRepository(stillSettings),
        saves: saves,
      );
      await tapText(tester, 'Continue');
      expect(find.text(title), findsOneWidget);
    });
  }

  testWidgets('a solved puzzle has its last word before the story', (
    tester,
  ) async {
    await startApp(
      tester,
      FakeSettingsRepository(GameSettings()),
      saves: FakeSaveRepository(
        savedStory(
          room: 'vestibule',
          clues: const ['C03', 'C07'],
          solved: const ['P01'],
        ),
      ),
    );
    await _wait(tester, 60);
    await tester.tap(find.text('Continue'));
    await _wait(tester, 30);
    final stage = tester.widget<RoomStage>(find.byType(RoomStage));
    stage.onTouched(stage.room.objects.firstWhere((it) => it.id == 'clock'));
    await _wait(tester, 5);
    final puzzle = tester.widget<PuzzlePanel>(find.byType(PuzzlePanel)).puzzle;
    for (final move in solutionOf(puzzle)) {
      tester.widget<ClockBoard>(find.byType(ClockBoard)).onMove(move);
      await tester.pump();
    }

    // While it shines, neither way of closing it does anything.
    await tester.binding.handlePopRoute();
    await tester.tap(find.byTooltip('Close puzzle'));
    await tester.tap(find.byTooltip('Look in the journal'));
    await _wait(tester, 4);
    expect(find.byType(PuzzlePanel), findsOneWidget);
    expect(find.byTooltip('Close journal'), findsNothing);
    await _wait(tester, 20);
    expect(find.textContaining('unlock themselves'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await _wait(tester, 10);
    expect(find.byType(PuzzlePanel), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a hurried second touch opens the room only once', (
    tester,
  ) async {
    await startApp(
      tester,
      FakeSettingsRepository(GameSettings()),
      saves: FakeSaveRepository(savedStory()),
    );
    await _wait(tester, 60);
    final button = tester.getCenter(find.text('Continue'));
    await tester.tapAt(button);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(button);
    await _wait(tester, 30);
    expect(
      find.byType(RoomScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('no order of opening and closing panels loses the way', (
    tester,
  ) async {
    const buttons = [
      'Journal',
      'Satchel',
      'Pause',
      'Close journal',
      'Close satchel',
      'Close puzzle',
      'Look in the journal',
      'Hints for this puzzle',
      'Start over',
      'Go on',
      'Pause the scene',
      'Put away',
    ];
    const words = ['Step back', 'Resume', 'Use in the room', 'Theories'];
    final random = Random(5);
    await openMenu(
      tester,
      FakeSettingsRepository(stillSettings),
      saves: FakeSaveRepository(
        savedStory(clues: const ['C01', 'C09', 'C11']),
      ),
    );
    await tapText(tester, 'Continue');

    for (var step = 0; step < 300; step++) {
      final near = [
        for (final name in buttons) find.byTooltip(name).hitTestable(),
        for (final name in words) find.text(name).hitTestable(),
      ].where((it) => it.evaluate().isNotEmpty).toList();
      final way = random.nextInt(near.length + 3);
      if (way < near.length) {
        await tester.tap(near[way].first);
      } else if (way == near.length) {
        await tester.binding.handlePopRoute();
      } else {
        final screen = tester.view.physicalSize;
        await tester.tapAt(
          Offset(
            20 + random.nextDouble() * (screen.width - 40),
            90 + random.nextDouble() * (screen.height - 110),
          ),
        );
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'step $step');

      // The pause menu may have led to the settings or the main menu.
      for (var i = 0; i < 3; i++) {
        if (find.byType(RoomScreen).evaluate().isNotEmpty) break;
        if (find.text('Continue').evaluate().isNotEmpty) {
          await tapText(tester, 'Continue');
        } else {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
      }
      expect(find.byType(RoomScreen), findsOneWidget);
    }

    // From anywhere, a few steps back lead to the pause menu.
    for (var i = 0; i < 8; i++) {
      if (find.text('Resume').evaluate().isNotEmpty) break;
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(find.text('Resume'), findsOneWidget);
    await tapText(tester, 'Resume');
    expect(
      find.byType(DialoguePanel).evaluate().isNotEmpty ||
          find.byTooltip('Satchel').hitTestable().evaluate().isNotEmpty,
      isTrue,
    );
  });
}
