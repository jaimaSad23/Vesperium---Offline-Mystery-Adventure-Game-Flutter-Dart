import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/data/save/early_save.dart';
import 'package:vesperium/data/save/file_save_repository.dart';
import 'package:vesperium/domain/engine/game_engine.dart';

import '../../helpers/app_harness.dart';

void main() {
  late Directory folder;
  late FileSaveRepository saves;

  File file(String name) =>
      File('${folder.path}${Platform.pathSeparator}$name');
  File latest() => file(FileSaveRepository.latestName);
  File backup() => file(FileSaveRepository.backupName);
  File draft() => file(FileSaveRepository.draftName);

  setUp(() {
    folder = Directory.systemTemp.createTempSync('vesperium_test');
    saves = FileSaveRepository(() async => folder);
  });

  tearDown(() => folder.deleteSync(recursive: true));

  /// A fresh start of the app on the same files.
  Future<GameController> open() async {
    final game = GameController(
      diskContent(),
      FileSaveRepository(() async => folder),
    );
    await game.load();
    return game;
  }

  group('the files', () {
    test('are empty at first, and the folder is made when needed', () async {
      expect(await saves.read(), isNull);
      expect(await saves.readBackup(), isNull);
      folder.deleteSync();
      await saves.write('one');
      expect(await saves.read(), 'one');
    });

    test('keep the latest and the one before it', () async {
      for (final save in ['one', 'two', 'three — Zoë']) {
        await saves.write(save);
      }
      expect(await saves.read(), 'three — Zoë');
      expect(await saves.readBackup(), 'two');
      expect(draft().existsSync(), isFalse);
    });

    test('are put aside, never deleted', () async {
      await saves.write('one');
      await saves.write('two');
      await saves.setAside('damaged', backupToo: false);
      expect(await saves.read(), isNull);
      expect(await saves.readBackup(), 'one');
      expect(file('save.json.damaged').readAsStringSync(), 'two');

      await saves.setAside('damaged', backupToo: true);
      expect(await saves.readBackup(), isNull);
      expect(file('save.bak.json.damaged').readAsStringSync(), 'one');
    });

    test('an unreadable folder is an error, not an empty game', () async {
      final lost = FileSaveRepository(
        () async => throw const FileSystemException('gone'),
      );
      await expectLater(lost.read(), throwsA(isA<FileSystemException>()));
    });
  });

  group('a save from before there were files', () {
    late InMemorySharedPreferencesAsync store;

    setUp(() {
      store = InMemorySharedPreferencesAsync.withData({
        EarlySave.key: savedStory(clues: ['C09']),
      });
      SharedPreferencesAsyncPlatform.instance = store;
    });

    test('is found once, and leaves when a file is safe', () async {
      Future<GameController> openWithEarly() async {
        final game = GameController(
          diskContent(),
          FileSaveRepository(() async => folder, early: EarlySave()),
        );
        await game.load();
        return game;
      }

      final game = await openWithEarly();
      expect(game.state.clues, {'C09'});
      expect(game.notice, isNull);
      game.perform(const Touch('rules'));
      await game.saved;
      expect(await EarlySave().read(), isNull);
      expect((await openWithEarly()).state.clues, {'C09', 'C08'});
    });

    test('is put aside in a file when it is damaged', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData({EarlySave.key: '{'});
      final game = GameController(
        diskContent(),
        FileSaveRepository(() async => folder, early: EarlySave()),
      );
      await game.load();
      expect(game.notice, SaveNotice.lost);
      expect(file('save.json.damaged').readAsStringSync(), '{');
      expect(await EarlySave().read(), isNull);
    });

    test('is not used once there is a file', () async {
      final both = FileSaveRepository(
        () async => folder,
        early: EarlySave(),
      );
      latest().writeAsStringSync('file');
      expect(await both.read(), 'file');
    });
  });

  group('the app is stopped', () {
    /// Plays three steps, and returns the state after each.
    Future<List<Object>> play() async {
      final game = await open();
      final states = <Object>[];
      for (final object in const ['coat', 'lamp_card', 'last_portrait']) {
        game.perform(Touch(object));
        await game.saved;
        states.add(game.state);
      }
      return states;
    }

    test('while writing the draft: nothing is lost', () async {
      final states = await play();
      draft().writeAsStringSync(latest().readAsStringSync().substring(0, 40));
      final game = await open();
      expect(game.state, states.last);
      expect(game.notice, isNull);
      // The rest of a draft does not get in the way.
      game.perform(const Touch('early_portrait'));
      await game.saved;
      expect((await open()).state, game.state);
    });

    test('between the two renames: the last action only', () async {
      final states = await play();
      // The latest has become the backup, and the draft is not yet in place.
      latest().renameSync(backup().path);
      draft().writeAsStringSync('whole, but never read');
      final game = await open();
      expect(game.state, states.last);
      expect(game.notice, isNull);
    });

    test('at any length of the latest file: the one before is used', () async {
      final states = await play();
      final whole = latest().readAsBytesSync();
      final before = backup().readAsBytesSync();
      for (var kept = 0; kept < whole.length; kept += 97) {
        latest().writeAsBytesSync(whole.sublist(0, kept));
        backup().writeAsBytesSync(before);
        final game = await open();
        expect(game.state, states[1], reason: '$kept bytes');
        expect(game.notice, SaveNotice.recovered);
      }
    });
  });

  group('a damaged file', () {
    test('is noticed when one letter of it changes', () async {
      final game = await open();
      game.perform(const Touch('coat'));
      await game.saved;
      final earlier = game.state;
      game.perform(const Touch('lamp_card'));
      await game.saved;
      latest().writeAsStringSync(
        latest().readAsStringSync().replaceFirst('C03', 'C08'),
      );

      final later = await open();
      expect(later.state, earlier);
      expect(later.notice, SaveNotice.recovered);
      expect(file('save.json.damaged').existsSync(), isTrue);

      // The good backup survives the next save.
      later.perform(const Touch('last_portrait'));
      expect(later.notice, isNull);
      await later.saved;
      expect((await open()).state, later.state);
      expect(backup().existsSync(), isTrue);
    });

    test('of bytes that are not text does not stop the game', () async {
      latest().writeAsBytesSync(const [0xFF, 0xFE, 0x00, 0xC3, 0x28]);
      final game = await open();
      expect(game.isReady, isTrue);
      expect(game.notice, SaveNotice.lost);
      expect(file('save.json.damaged').existsSync(), isTrue);
    });

    test('with a damaged backup starts again, and keeps both', () async {
      latest().writeAsStringSync('{"schemaVersion":6');
      backup().writeAsStringSync('');
      final game = await open();
      expect(game.hasEntered, isFalse);
      expect(game.notice, SaveNotice.lost);
      expect(file('save.json.damaged').existsSync(), isTrue);
      expect(file('save.bak.json.damaged').existsSync(), isTrue);
    });
  });
}
