import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/app.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/data/save/save_repository.dart';
import 'package:vesperium/data/settings/settings_repository.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Keeps settings in memory. Set [broken] to make every call fail.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([GameSettings? stored])
    : stored = stored ?? GameSettings();

  GameSettings stored;
  bool broken = false;
  int saves = 0;

  @override
  Future<GameSettings> load() async {
    if (broken) throw StateError('storage unavailable');
    return stored;
  }

  @override
  Future<void> save(GameSettings settings) async {
    if (broken) throw StateError('storage unavailable');
    saves++;
    stored = settings;
  }
}

/// Settings that keep the scene still, so tests can wait for it to settle.
GameSettings get stillSettings => GameSettings(reduceMotion: true);

/// Reads the real content files from the project folder.
ContentLoader diskContent() =>
    ContentLoader((path) async => File(path).readAsStringSync());

/// The real rooms, read from the project folder.
Future<RoomMap> diskRooms() async => (await diskContent().load()).rooms;

/// A new game in which the clock and the lamps are already solved, so that
/// every door is open.
const String openDoorsSave =
    '{"schemaVersion":3,"state":{"room":"vestibule","items":["invitation"],'
    '"clues":["C01"],"flags":[],"links":[],"readClues":[],"puzzles":{'
    '"P01":{"board":[0],"hintsRead":0},'
    '"P02":{"board":[9,2,1],"hintsRead":0},'
    '"P03":{"board":[1,1,0,1,0,1,1],"hintsRead":0}},"hasEntered":false}}';

/// Keeps the saved game in memory. Set [broken] to make every call fail.
class FakeSaveRepository implements SaveRepository {
  FakeSaveRepository([this.stored]);

  String? stored;
  bool broken = false;

  @override
  Future<String?> read() async {
    if (broken) throw StateError('storage unavailable');
    return stored;
  }

  @override
  Future<void> write(String save) async {
    if (broken) throw StateError('storage unavailable');
    stored = save;
  }
}

/// Starts the app at [size]. It begins on the loading screen.
Future<void> startApp(
  WidgetTester tester,
  FakeSettingsRepository repository, {
  Size size = const Size(914, 411),
  double textScale = 1,
  ContentLoader? content,
  SaveRepository? saves,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final settings = SettingsController(repository);
  final game = GameController(
    content ?? diskContent(),
    saves ?? FakeSaveRepository(),
  );
  addTearDown(settings.dispose);
  addTearDown(game.dispose);
  await tester.pumpWidget(
    VesperiumApp(
      settings: settings,
      game: game,
      art: ArtCache(paintsAhead: false),
    ),
  );
}

/// Starts the app and waits for the main menu. Needs [stillSettings].
Future<void> openMenu(
  WidgetTester tester,
  FakeSettingsRepository repository, {
  Size size = const Size(914, 411),
  double textScale = 1,
  ContentLoader? content,
  SaveRepository? saves,
}) async {
  await startApp(
    tester,
    repository,
    size: size,
    textScale: textScale,
    content: content,
    saves: saves,
  );
  await tester.pump(VesperiumMotion.titleCard);
  await tester.pumpAndSettle();
}

/// Starts the app and walks into the Vestibule. Needs [stillSettings].
Future<void> openVestibule(
  WidgetTester tester,
  FakeSettingsRepository repository, {
  Size size = const Size(914, 411),
  double textScale = 1,
  SaveRepository? saves,
}) async {
  await openMenu(
    tester,
    repository,
    size: size,
    textScale: textScale,
    saves: saves,
  );
  await tapText(tester, 'The Invitation');
  await tapText(tester, 'Enter the library');
}

/// Scrolls [label] into view, taps it and waits.
Future<void> tapText(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}
