import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/journal/journal.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/story_player.dart';

void main() {
  late GameContent content;
  late GameEngine engine;

  setUpAll(() async {
    content = await diskContent().load();
    engine = GameEngine(content);
  });

  GameState withClues(Iterable<String> clues) =>
      GameState(room: RoomId.vestibule, clues: clues);
  Journal journal(GameState state) => Journal(content.journal, state);

  TheoryStage? stageOf(GameState state, String theory) {
    for (final known in journal(state).theories) {
      if (known.theory.id == theory) return known.stage;
    }
    return null;
  }

  test('all 34 clues are written, each with its own title and text', () {
    final clues = content.journal.clues.values;
    expect(clues, hasLength(34));
    expect(clues.map((clue) => clue.title).toSet(), hasLength(34));
    for (final clue in clues) {
      expect(clue.text.length, greaterThan(20), reason: clue.id);
    }
  });

  test('evidence is grouped by room and holds only what was found', () {
    final evidence = journal(withClues(['C30', 'C04', 'C02'])).evidence;
    expect(evidence.map((group) => group.room), [
      RoomId.vestibule,
      RoomId.study,
    ]);
    expect(evidence.first.clues.map((clue) => clue.id), ['C02', 'C04']);
  });

  test('clues are new until they are read', () {
    var state = withClues(['C02', 'C04']);
    expect(journal(state).unreadCount, 2);
    state = engine.apply(state, const ReadClue('C04')).state;
    expect(journal(state).unreadCount, 1);
    expect(journal(state).isUnread('C04'), isFalse);
    expect(journal(state).isUnread('C02'), isTrue);
    // A clue that has not been found is not "new".
    expect(journal(state).isUnread('C30'), isFalse);
  });

  group('connecting', () {
    test('every connection works in both orders', () {
      for (final it in content.journal.connections) {
        final state = withClues([it.first, it.second]);
        for (final action in [
          ConnectClues(it.first, it.second),
          ConnectClues(it.second, it.first),
        ]) {
          final result = engine.apply(state, action);
          expect(result.link, it.id);
          expect(result.text, it.insight);
          expect(journal(result.state).connections.single.id, it.id);
        }
      }
    });

    test('clues with nothing in common change nothing', () {
      final state = withClues(['C02', 'C09']);
      final result = engine.apply(state, const ConnectClues('C02', 'C09'));
      expect(result.isAllowed, isTrue);
      expect(result.link, isNull);
      expect(result.state, state);
    });

    test('a clue must have been found, and cannot join itself', () {
      final state = withClues(['C04']);
      for (final action in const [
        ConnectClues('C04', 'C05'),
        ConnectClues('C04', 'C04'),
        ReadClue('C05'),
      ]) {
        final result = engine.apply(state, action);
        expect(result.isAllowed, isFalse);
        expect(result.state, state);
      }
    });

    test('the nudge appears only while something can be joined', () {
      expect(journal(withClues(['C04'])).hasUnseenConnection, isFalse);
      final state = withClues(['C04', 'C05']);
      expect(journal(state).hasUnseenConnection, isTrue);
      final joined = engine.apply(state, const ConnectClues('C04', 'C05'));
      expect(journal(joined.state).hasUnseenConnection, isFalse);
    });
  });

  group('theories', () {
    test('a question appears with its first clue and grows', () {
      expect(stageOf(withClues([]), 'keeper'), isNull);
      var state = withClues(['C04', 'C05', 'C27']);
      expect(stageOf(state, 'keeper')!.certainty, Certainty.open);

      state = engine.apply(state, const ConnectClues('C04', 'C05')).state;
      expect(stageOf(state, 'keeper')!.certainty, Certainty.doubtful);
      final before = stageOf(state, 'keeper')!.text;

      state = engine.apply(state, const ConnectClues('C27', 'C05')).state;
      expect(stageOf(state, 'keeper')!.text, isNot(before));
    });

    test('a question can be answered', () {
      final state = engine
          .apply(withClues(['C01', 'C03']), const ConnectClues('C01', 'C03'))
          .state;
      expect(stageOf(state, 'writer')!.certainty, Certainty.answered);
    });
  });

  test('notes about people appear as they are learned', () {
    expect(journal(withClues([])).people, isEmpty);
    final one = journal(withClues(['C01'])).people.single;
    expect(one.notes, hasLength(1));
    final more = journal(withClues(['C01', 'C05', 'C06'])).people;
    expect(more.map((known) => known.person.id), ['keeper', 'lisle']);
    expect(more.first.notes, hasLength(2));
  });

  test('every connection can be made in the game as it stands', () {
    var state = engine.newGame;
    // Looks at everything in every room, whatever the way there.
    for (final room in content.rooms.rooms) {
      state = state.copyWith(room: room.id);
      for (final object in room.objects) {
        final result = engine.apply(state, Touch(object.id));
        state = endScene(engine, result.state).copyWith(room: room.id);
      }
    }
    for (final it in content.journal.connections) {
      state = engine.apply(state, ConnectClues(it.first, it.second)).state;
    }
    expect(
      journal(state).connections,
      hasLength(content.journal.connections.length),
    );
  });
}
