import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/app.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/data/audio/audio_service.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/data/save/save_repository.dart';
import 'package:vesperium/data/settings/settings_repository.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/domain/sound/sounds.dart';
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

/// The board of each puzzle once it is solved.
const Map<String, List<int>> _solvedBoards = {
  'P01': [1],
  'P02': [9, 2, 1],
  'P03': [1, 1, 0, 1, 0, 1, 1],
  'P04': [1, 1, 1, 1, 1],
  'P05': [6, 5, 2, 1],
  'P06': [1, 0, 0, 1, 0, 1],
  'P07': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 4, 1, 2, 1, 1],
  'P08': [1, 2, 3, 4, 0, 5],
  'P09': [0, 1, 2, 3, 4, 5, 0, 2, 4, 1],
  'P10': [1, 2, 3, 4, 0, 5, 6],
  'P11': [1, 1, 0, 0, 1, 0],
  'P12': [0, 1, 0, 1, 1, 0, 1, 0, 1, 0, 0, 1, 5, 3, 2, 4, 6, 1, 7],
  'P13': [1, 0, 1, 0, 1, 0],
  'P14': [1, 3, 9, 13],
};

/// A saved game in [room], with the puzzles in [solved] behind it.
String savedStory({
  String room = 'reading_room',
  List<String> clues = const ['C01'],
  List<String> items = const ['invitation'],
  List<String> solved = const ['P01', 'P02', 'P03'],
  Map<String, String> decisions = const {},
  List<String> seenScenes = const [],
  Map<String, Object>? scene,
  bool hasEntered = true,
}) => jsonEncode({
  'schemaVersion': 5,
  'state': {
    'player': 'Rowan Vale',
    'room': room,
    'items': items,
    'clues': clues,
    'flags': <String>[],
    'links': <String>[],
    'readClues': <String>[],
    'puzzles': {
      for (final id in {'P01', ...solved})
        id: {
          'board': solved.contains(id) ? _solvedBoards[id] : [0],
          'hintsRead': 0,
        },
    },
    'seenScenes': seenScenes,
    'decisions': decisions,
    'seenEndings': <String>[],
    'scene': ?scene,
    'hasEntered': hasEntered,
  },
});

/// The five marks that the Keeper's name left behind.
const List<String> nameClues = ['C03', 'C04', 'C05', 'C20', 'C27'];

/// A new game in which every door is open.
final String openDoorsSave = savedStory(
  room: 'vestibule',
  items: const ['invitation', 'study_key'],
  solved: const ['P02', 'P03', 'P06', 'P12'],
  decisions: const {'leaf': 'kept'},
  hasEntered: false,
);

/// Keeps the saved game in memory. Set [broken] to make every call fail, or
/// [isFull] to make only writing fail.
class FakeSaveRepository implements SaveRepository {
  FakeSaveRepository([this.stored, this.backup]);

  String? stored;
  String? backup;
  bool broken = false;
  bool isFull = false;

  /// How many saves were written.
  int writes = 0;

  /// What was put aside, and why.
  final List<(String save, String reason)> aside = [];

  @override
  Future<String?> read() async {
    if (broken) throw StateError('storage unavailable');
    return stored;
  }

  @override
  Future<String?> readBackup() async {
    if (broken) throw StateError('storage unavailable');
    return backup;
  }

  @override
  Future<void> write(String save) async {
    if (broken || isFull) throw StateError('storage unavailable');
    writes++;
    backup = stored ?? backup;
    stored = save;
  }

  @override
  Future<void> setAside(String reason, {required bool backupToo}) async {
    if (broken) throw StateError('storage unavailable');
    if (stored case final save?) aside.add((save, reason));
    stored = null;
    if (!backupToo) return;
    if (backup case final save?) aside.add((save, reason));
    backup = null;
  }
}

/// Remembers what would have been heard. Set [broken] to make every call fail.
class FakeAudioService implements AudioService {
  bool broken = false;
  Ambience? ambience;
  double ambienceVolume = 0;
  final List<Ambience?> ambiences = [];
  final List<SoundEffect> effects = [];
  final List<double> volumes = [];
  bool isAsleep = false;

  void _check() {
    if (broken) throw StateError('no sound');
  }

  @override
  Future<void> load(List<SoundEffect> effects) async => _check();

  @override
  Future<void> playAmbience(
    Ambience? ambience, {
    required double volume,
  }) async {
    _check();
    this.ambience = ambience;
    ambiences.add(ambience);
    ambienceVolume = volume;
  }

  @override
  Future<void> setAmbienceVolume(double volume) async {
    _check();
    ambienceVolume = volume;
  }

  @override
  Future<void> playEffect(SoundEffect effect, {required double volume}) async {
    _check();
    effects.add(effect);
    volumes.add(volume);
  }

  @override
  Future<void> sleep() async {
    _check();
    isAsleep = true;
  }

  @override
  Future<void> wake() async {
    _check();
    isAsleep = false;
  }
}

/// Tells the app that it was put away (`hidden`) or came back (`resumed`).
Future<void> tellLifecycle(WidgetTester tester, String state) =>
    tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.lifecycle.name,
      const StringCodec().encodeMessage('AppLifecycleState.$state'),
      (_) {},
    );

/// Starts the app at [size]. It begins on the loading screen.
Future<void> startApp(
  WidgetTester tester,
  FakeSettingsRepository repository, {
  Size size = const Size(914, 411),
  double textScale = 1,
  ContentLoader? content,
  SaveRepository? saves,
  AudioService? audio,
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
  final sound = SoundController(audio ?? FakeAudioService(), settings);
  addTearDown(settings.dispose);
  addTearDown(sound.dispose);
  addTearDown(game.dispose);
  await tester.pumpWidget(
    VesperiumApp(
      settings: settings,
      game: game,
      art: ArtCache(paintsAhead: false),
      sound: sound,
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
  AudioService? audio,
}) async {
  await startApp(
    tester,
    repository,
    size: size,
    textScale: textScale,
    content: content,
    saves: saves,
    audio: audio,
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
  AudioService? audio,
}) async {
  await openMenu(
    tester,
    repository,
    size: size,
    textScale: textScale,
    saves: saves,
    audio: audio,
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
