import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

import '../helpers/app_harness.dart';

const _later = '{"schemaVersion":99,"state":{"from":"the future"}}';

void main() {
  Future<GameController> start(FakeSaveRepository saves) async {
    final game = GameController(diskContent(), saves);
    await game.load();
    return game;
  }

  test('starting the game writes nothing', () async {
    final saves = FakeSaveRepository(savedStory());
    final game = await start(saves);
    await game.saved;
    expect(saves.writes, 0);
    expect(game.notice, isNull);
    expect(game.isUnsaved, isFalse);
  });

  test('every change is saved without being asked', () async {
    final saves = FakeSaveRepository(savedStory());
    final game = await start(saves);
    game.perform(const Touch('rules'));
    await game.saved;
    expect((await start(saves)).state, game.state);

    // Looking at the same thing again changes nothing, and writes nothing.
    final before = saves.writes;
    game.perform(const Touch('rules'));
    await game.saved;
    expect(saves.writes, before);
  });

  test('many quick moves are saved together, and none is lost', () async {
    final saves = FakeSaveRepository(
      savedStory(
        room: 'vestibule',
        clues: ['C03', 'C07'],
        solved: const ['P01'],
      ),
    );
    final game = await start(saves);
    game.perform(const Touch('clock'));
    for (var i = 0; i < 50; i++) {
      game.perform(PlayMove('P02', PuzzleMove(0, i % 12)));
    }
    await game.saved;
    expect(saves.writes, lessThan(5));
    expect((await start(saves)).state, game.state);
  });

  test('a full phone is reported, and saving resumes by itself', () async {
    final saves = FakeSaveRepository(savedStory())..isFull = true;
    final game = await start(saves);
    var told = 0;
    game
      ..addListener(() => told++)
      ..perform(const Touch('rules'));
    await game.saved;
    expect(game.isUnsaved, isTrue);
    expect(told, 2);

    saves.isFull = false;
    game.save();
    await game.saved;
    expect(game.isUnsaved, isFalse);
    expect((await start(saves)).state, game.state);
  });

  test('storage that cannot be read is never written over', () async {
    final saves = FakeSaveRepository(savedStory())..broken = true;
    final game = await start(saves);
    saves.broken = false;
    game
      ..perform(const Touch('coat'))
      ..beginAgain()
      ..perform(const Touch('coat'));
    await game.saved;
    expect(game.isUnsaved, isTrue);
    expect(saves.writes, 0);
    expect(saves.stored, savedStory());
  });

  test('a save from a later version is left alone until given up', () async {
    final saves = FakeSaveRepository(_later);
    final game = await start(saves);
    expect(game.isLocked, isTrue);
    expect(game.notice, SaveNotice.newer);
    game.save();
    await game.saved;
    expect(saves.stored, _later);

    game.beginAgain();
    expect(game.isLocked, isFalse);
    await game.saved;
    expect(saves.aside, [(_later, 'newer')]);
    expect((await start(saves)).notice, isNull);
  });

  test('a damaged save is replaced by the one before it', () async {
    final saves = FakeSaveRepository('{', savedStory(clues: ['C09']));
    final game = await start(saves);
    expect(game.state.clues, {'C09'});
    expect(game.notice, SaveNotice.recovered);
    expect(saves.aside, [('{', 'damaged')]);
    // The notice goes when the player goes on.
    game.perform(const Touch('rules'));
    expect(game.notice, isNull);
  });

  test('beginning again is what is found next time', () async {
    final saves = FakeSaveRepository(savedStory());
    final game = await start(saves);
    game.beginAgain();
    await game.saved;
    final next = await start(saves);
    expect(next.hasEntered, isFalse);
    expect(next.state, game.state);
  });
}
