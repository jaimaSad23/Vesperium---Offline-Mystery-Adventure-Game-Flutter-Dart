import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/game_ui_controller.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';

import '../helpers/app_harness.dart';

void main() {
  group('GameController', () {
    Future<GameController> start(FakeSaveRepository saves) async {
      final game = GameController(diskContent(), saves);
      await game.load();
      return game;
    }

    test('starts in the Vestibule with the invitation', () async {
      final game = await start(FakeSaveRepository());
      expect(game.isReady, isTrue);
      expect(game.hasEntered, isFalse);
      expect(game.room.id, RoomId.vestibule);
      expect(game.items.single.id, 'invitation');
    });

    test('survives content that cannot be read', () async {
      final game = GameController(
        ContentLoader((_) async => throw StateError('no file')),
        FakeSaveRepository(),
      );
      await game.load();
      expect(game.isReady, isFalse);
      expect(game.hasEntered, isFalse);
    });

    test('progress survives a restart', () async {
      final saves = FakeSaveRepository(openDoorsSave);
      final game = await start(saves);
      game
        ..perform(const EnterLibrary())
        ..perform(const Touch('coat'))
        ..perform(const Touch('last_portrait'))
        ..perform(const ConnectClues('C04', 'C05'))
        ..perform(const ReadClue('C04'))
        ..perform(const Touch('reading_room'))
        ..perform(const AskHint('P01'));
      await game.saved;

      final later = await start(saves);
      expect(later.state, game.state);
      expect(later.hasEntered, isTrue);
      expect(later.state.links, {'same_man'});
      expect(later.state.readClues, {'C04'});
      expect(later.room.id, RoomId.readingRoom);
      expect(later.state.puzzles['P01']!.hintsRead, 1);
      expect(later.state.isSolved('P03'), isTrue);
    });

    test('a damaged save starts a new game', () async {
      for (final damaged in [
        'not json',
        '{}',
        openDoorsSave.replaceFirst('P03', 'P99'),
        // Running, but at the wrong minute.
        openDoorsSave.replaceFirst('[9,2,1]', '[3,2,1]'),
        openDoorsSave.replaceFirst('[1,1,0,1,0,1,1]', '[1,1]'),
        '{"schemaVersion":1,"state":{"room":"attic","items":[],"clues":[],'
            '"flags":[],"hasEntered":true}}',
        '{"schemaVersion":1,"state":{"room":"study","items":["sword"],'
            '"clues":[],"flags":[],"hasEntered":true}}',
      ]) {
        final game = await start(FakeSaveRepository(damaged));
        expect(game.isReady, isTrue, reason: damaged);
        expect(game.hasEntered, isFalse, reason: damaged);
        expect(game.notice, SaveNotice.lost, reason: damaged);
      }
    });

    test('a save from before the journal still opens', () async {
      final game = await start(
        FakeSaveRepository(
          '{"schemaVersion":1,"state":{"room":"study",'
          '"items":["invitation"],"clues":["C01"],"flags":["lamp_lit"],'
          '"hasEntered":true}}',
        ),
      );
      expect(game.room.id, RoomId.study);
      expect(game.state.flags, {'lamp_lit'});
      expect(game.state.links, isEmpty);
      expect(game.state.puzzles.keys, ['P01']);
      expect(game.state.player, GameState.defaultPlayer);
      expect(game.state.isSolved('P01'), isFalse);
    });

    test('a save from before the puzzles keeps the warm letter', () async {
      final game = await start(
        FakeSaveRepository(
          '{"schemaVersion":2,"state":{"room":"vestibule",'
          '"items":["invitation"],"clues":["C01","C07"],"flags":["lamp_lit"],'
          '"links":[],"readClues":["C01"],"hasEntered":true}}',
        ),
      );
      expect(game.hasEntered, isTrue);
      expect(game.state.isSolved('P01'), isTrue);
      expect(game.state.decisions, isEmpty);
    });

    test('a game closed in mid-sentence opens at the same line', () async {
      final saves = FakeSaveRepository(savedStory());
      final game = await start(saves);
      game
        ..perform(const Touch('lisle'))
        ..perform(const AdvanceScene());
      await game.saved;
      final later = await start(saves);
      expect(later.state, game.state);
      expect(later.moment!.line.text, game.moment!.line.text);
    });

    test('a place in a scene that no longer exists is forgotten', () async {
      for (final scene in const [
        {'id': 'dream', 'part': 'start', 'line': 0},
        {'id': 'lisle', 'part': 'attic', 'line': 0},
        {'id': 'lisle', 'part': 'start', 'line': 99},
      ]) {
        final game = await start(
          FakeSaveRepository(savedStory(clues: ['C09'], scene: scene)),
        );
        expect(game.state.scene, isNull);
        expect(game.state.clues, {'C09'});
      }
    });

    test('a storage failure does not stop the game', () async {
      final game = await start(FakeSaveRepository()..broken = true);
      game.perform(const Touch('coat'));
      await game.saved;
      expect(game.items, hasLength(2));
      expect(game.notice, SaveNotice.unreachable);
      expect(game.isUnsaved, isTrue);
    });

    test('the letter is addressed to whoever signs', () async {
      final saves = FakeSaveRepository();
      final game = await start(saves);
      game.perform(const EnterLibrary('  Ada   Quill '));
      await game.saved;
      final later = await start(saves);
      expect(later.state.player, 'Ada Quill');
      expect(later.addressed('Dear {player},'), 'Dear Ada Quill,');
    });

    test('a name is never empty or too long', () {
      expect(GameState.signed(' '), GameState.defaultPlayer);
      expect(GameState.signed('A' * 50), 'A' * GameState.longestName);
      expect(GameState.signed('Zoë 🜁'), 'Zoë 🜁');
    });

    test('beginning again forgets everything', () async {
      final saves = FakeSaveRepository();
      final game = await start(saves);
      final fresh = game.state;
      game
        ..perform(const EnterLibrary())
        ..perform(const Touch('coat'))
        ..beginAgain();
      await game.saved;
      expect(game.state, fresh);
      expect((await start(saves)).state, fresh);
    });
  });

  group('GameUiController', () {
    const message = Message(title: 'A book', text: 'It is open.');

    test('back closes a message, then pauses, then resumes', () {
      final ui = GameUiController()..tell(message);
      expect(ui.isExploring, isFalse);
      ui.back();
      expect(ui.isExploring, isTrue);
      ui.back();
      expect(ui.isPaused, isTrue);
      ui.back();
      expect(ui.isExploring, isTrue);
    });

    test('back undoes combining, then closes the satchel', () {
      final ui = GameUiController()
        ..openSatchel('matches')
        ..startCombining();
      ui.back();
      expect(ui.isCombining, isFalse);
      expect(ui.isSatchelOpen, isTrue);
      ui.back();
      expect(ui.isSatchelOpen, isFalse);
      expect(ui.isPaused, isFalse);
    });

    test('back puts a held item away before pausing', () {
      final ui = GameUiController()
        ..openSatchel('matches')
        ..holdChosen();
      expect(ui.heldItem, 'matches');
      expect(ui.isExploring, isTrue);
      ui.back();
      expect(ui.heldItem, isNull);
      expect(ui.isPaused, isFalse);
    });

    test('the journal opens over the room, and back closes it', () {
      final ui = GameUiController()..openJournal();
      expect(ui.isJournalOpen, isTrue);
      expect(ui.isExploring, isFalse);
      ui.back();
      expect(ui.isExploring, isTrue);
      expect(ui.isPaused, isFalse);
    });

    test('the journal opens over a puzzle, and back returns to it', () {
      final ui = GameUiController()
        ..openPuzzle('P02')
        ..openJournal(hintsFor: 'P02');
      expect(ui.isJournalOpen, isTrue);
      expect(ui.hintsFor, 'P02');
      ui.back();
      expect(ui.isJournalOpen, isFalse);
      expect(ui.puzzle, 'P02');
      ui.back();
      expect(ui.isExploring, isTrue);
      expect(ui.isPaused, isFalse);
    });

    test('closing the last word on a puzzle closes the puzzle', () {
      final ui = GameUiController()
        ..openPuzzle('P02')
        ..finishPuzzle(message);
      expect(ui.message, message);
      ui.back();
      expect(ui.message, isNull);
      expect(ui.puzzle, isNull);
      expect(ui.isExploring, isTrue);
    });

    test('a result puts the held item away', () {
      final ui = GameUiController()
        ..openSatchel('matches')
        ..holdChosen()
        ..tell(message);
      expect(ui.heldItem, isNull);
    });

    test('an empty satchel offers nothing to use', () {
      final ui = GameUiController()
        ..openSatchel(null)
        ..holdChosen()
        ..startCombining();
      expect(ui.heldItem, isNull);
      expect(ui.isCombining, isFalse);
      expect(ui.isSatchelOpen, isTrue);
    });
  });
}
