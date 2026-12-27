import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/common/panel_slot.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/navigation/doorway_transition.dart';
import 'package:vesperium/presentation/room/room_stage.dart';
import 'package:vesperium/presentation/story/chapter_end_panel.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';

import '../helpers/app_harness.dart';

Future<FakeAudioService> _continue(
  WidgetTester tester,
  String save, {
  GameSettings? settings,
}) async {
  final audio = FakeAudioService();
  await openMenu(
    tester,
    FakeSettingsRepository(settings ?? stillSettings),
    saves: FakeSaveRepository(save),
    audio: audio,
  );
  await tapText(tester, 'Continue');
  audio.effects.clear();
  return audio;
}

/// Touches the object called [id], as the room would report it.
Future<void> _touch(WidgetTester tester, String id) async {
  final stage = tester.widget<RoomStage>(find.byType(RoomStage));
  stage.onTouched(stage.room.objects.firstWhere((it) => it.id == id));
  await tester.pumpAndSettle();
}

/// Lets [count] tenths of a second pass while things are moving.
Future<void> _wait(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('sound', () {
    testWidgets('follows the player from the menu into each room', (
      tester,
    ) async {
      final audio = await _continue(
        tester,
        openDoorsSave.replaceFirst(
          '"hasEntered":false',
          '"hasEntered":true',
        ),
      );
      expect(audio.ambience, Ambience.vestibule);
      await _touch(tester, 'reading_room');
      expect(audio.ambience, Ambience.readingRoom);
      expect(audio.effects, contains(SoundEffect.door));

      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Main menu');
      expect(audio.ambiences, [
        Ambience.title,
        Ambience.vestibule,
        Ambience.readingRoom,
        Ambience.title,
      ]);
    });

    testWidgets('tells clues, items and panels apart', (tester) async {
      final audio = await _continue(tester, savedStory(room: 'vestibule'));
      await _touch(tester, 'lamp_card');
      expect(audio.effects, [SoundEffect.noted]);
      await tapText(tester, 'Step back');
      audio.effects.clear();

      await _touch(tester, 'coat');
      expect(audio.effects, [SoundEffect.found]);
      await tapText(tester, 'Step back');
      audio.effects.clear();

      await tester.tap(find.byTooltip('Satchel'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(audio.effects, [SoundEffect.satchel, SoundEffect.close]);
    });

    testWidgets('a locked door is heard and explained', (tester) async {
      final audio = await _continue(
        tester,
        savedStory(room: 'vestibule', solved: const ['P01']),
      );
      await _touch(tester, 'reading_room');
      expect(audio.effects, [SoundEffect.locked]);
      expect(find.text('Step back'), findsOneWidget);
    });

    testWidgets('a puzzle answers right and wrong differently', (
      tester,
    ) async {
      final audio = await _continue(
        tester,
        savedStory(
          room: 'vestibule',
          clues: const ['C03', 'C07'],
          solved: const ['P01'],
        ),
      );
      await _touch(tester, 'clock');
      audio.effects.clear();

      await tapText(tester, 'Release the pendulum');
      expect(audio.effects.last, SoundEffect.wrong);
      audio.effects.clear();
      for (final hand in const ['Hour', 'Minute', 'Minute']) {
        await tester.tap(find.byTooltip('$hand hand forward'));
        // The clock must be drawn again before its hand can move on.
        await tester.pumpAndSettle();
      }
      expect(audio.effects, List.filled(3, SoundEffect.move));
      audio.effects.clear();
      await tapText(tester, 'Release the pendulum');
      expect(audio.effects.last, SoundEffect.solved);
    });

    testWidgets('the ending has its own music, and a bell', (tester) async {
      final audio = FakeAudioService();
      await openMenu(
        tester,
        FakeSettingsRepository(stillSettings),
        saves: FakeSaveRepository(
          savedStory(
            room: 'seventh_floor',
            decisions: const {'leaf': 'kept', 'name': 'returned'},
          ),
        ),
        audio: audio,
      );
      await tapText(tester, 'Continue');
      expect(find.byType(ChapterEndPanel), findsOneWidget);
      expect(audio.ambience, Ambience.ending);
      expect(audio.effects.where((it) => it == SoundEffect.bell), hasLength(1));
    });

    testWidgets('sleeps while the app is away', (tester) async {
      final audio = await _continue(tester, savedStory());
      await tellLifecycle(tester, 'hidden');
      expect(audio.isAsleep, isTrue);
      await tellLifecycle(tester, 'resumed');
      expect(audio.isAsleep, isFalse);
      await tester.pumpAndSettle();
    });

    testWidgets('is not needed at all', (tester) async {
      await openVestibule(
        tester,
        FakeSettingsRepository(stillSettings),
        audio: FakeAudioService()..broken = true,
      );
      await _touch(tester, 'coat');
      expect(find.text('Step back'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('comfort', () {
    testWidgets('speech at once needs one touch for each line', (
      tester,
    ) async {
      await startApp(
        tester,
        FakeSettingsRepository(GameSettings(instantText: true)),
        saves: FakeSaveRepository(
          savedStory(scene: {'id': 'lisle', 'part': 'chosen', 'line': 0}),
        ),
      );
      await _wait(tester, 60);
      await tester.tap(find.text('Continue'));
      await _wait(tester, 20);
      expect(find.textContaining('The house did'), findsOneWidget);
      await tester.tap(find.byTooltip('Go on'));
      await _wait(tester, 1);
      expect(find.textContaining('straightens a sheet'), findsOneWidget);
    });

    testWidgets('high contrast changes the words at once', (tester) async {
      final repository = FakeSettingsRepository(stillSettings);
      await openMenu(tester, repository);
      await tapText(tester, 'Settings');
      Color? colour() =>
          tester.widget<Text>(find.text('Ambience')).style?.color;
      expect(colour(), VesperiumColors.parchment);
      await tapText(tester, 'High contrast');
      expect(colour(), VesperiumColors.gleam);
      expect(repository.stored.highContrast, isTrue);
    });

    for (final isOn in const [true, false]) {
      testWidgets('vibration ${isOn ? 'on' : 'off'} is respected', (
        tester,
      ) async {
        final felt = <String>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method.startsWith('HapticFeedback')) felt.add(call.method);
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await _continue(
          tester,
          savedStory(
            room: 'vestibule',
            clues: const ['C03', 'C07'],
            solved: const ['P01'],
          ),
          settings: stillSettings.copyWith(vibration: isOn),
        );
        await _touch(tester, 'clock');
        await tester.tap(find.byTooltip('Hour hand forward'));
        await tester.pumpAndSettle();
        expect(felt, isOn ? isNotEmpty : isEmpty);
      });
    }

    testWidgets('a room can be used with a keyboard', (tester) async {
      await openVestibule(tester, FakeSettingsRepository(stillSettings));
      String? focused() => FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<Semantics>()
          ?.properties
          .label;

      for (var i = 0; i < 40 && focused() != 'Long-case clock'; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(focused(), 'Long-case clock');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.textContaining("eight o'clock"), findsOneWidget);
    });
  });

  group('movement', () {
    Widget slot(Widget? child, {required GameSettings settings}) {
      final controller = SettingsController(FakeSettingsRepository())
        ..preview(settings);
      addTearDown(controller.dispose);
      return SettingsScope(
        settings: controller,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: PanelSlot(child: child),
          ),
        ),
      );
    }

    testWidgets('a panel on its way out cannot be touched', (tester) async {
      var touches = 0;
      final panel = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => touches++,
        child: const Text('panel'),
      );
      final settings = GameSettings();
      await tester.pumpWidget(slot(panel, settings: settings));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(400, 300));
      expect(touches, 1);

      await tester.pumpWidget(slot(null, settings: settings));
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('panel'), findsOneWidget);
      await tester.tapAt(const Offset(400, 300));
      expect(touches, 1);
      await tester.pumpAndSettle();
      expect(find.text('panel'), findsNothing);
    });

    testWidgets('with reduced motion a panel is simply gone', (tester) async {
      await tester.pumpWidget(
        slot(const Text('panel'), settings: stillSettings),
      );
      expect(find.text('panel'), findsOneWidget);
      await tester.pumpWidget(slot(null, settings: stillSettings));
      await tester.pump();
      expect(find.text('panel'), findsNothing);
    });

    test('the door of light ends by showing the whole screen', () {
      for (final size in const [
        Size(640, 360),
        Size(914, 411),
        Size(1024, 768),
      ]) {
        final narrow = doorwayPath(size, 0);
        expect(narrow.contains(size.center(Offset.zero) * 0.5), isFalse);
        final open = doorwayPath(size, 1);
        for (final corner in [
          const Offset(1, 1),
          Offset(size.width - 1, 1),
          Offset(1, size.height - 1),
          Offset(size.width - 1, size.height - 1),
        ]) {
          expect(open.contains(corner), isTrue, reason: '$size $corner');
        }
      }
    });

    testWidgets('the room rests behind a dark panel', (tester) async {
      await startApp(
        tester,
        FakeSettingsRepository(),
        saves: FakeSaveRepository(savedStory()),
      );
      await _wait(tester, 60);
      await tester.tap(find.text('Continue'));
      await _wait(tester, 30);
      bool isMoving() => tester
          .widgetList<TickerMode>(
            find.ancestor(
              of: find.byType(RoomStage),
              matching: find.byType(TickerMode),
            ),
          )
          .every((it) => it.enabled);
      expect(isMoving(), isTrue);
      await tester.tap(find.byTooltip('Pause'));
      await _wait(tester, 5);
      expect(isMoving(), isFalse);
      await tester.tap(find.text('Resume'));
      await _wait(tester, 5);
      expect(isMoving(), isTrue);
      expect(find.text('Resume'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
