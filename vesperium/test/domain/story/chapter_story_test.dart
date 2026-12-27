import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/save/save_codec.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/journal/journal.dart';
import 'package:vesperium/domain/story/scene.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/solutions.dart';
import '../../helpers/story_player.dart';

void main() {
  late GameContent content;
  late GameEngine engine;

  setUpAll(() async {
    content = await diskContent().load();
    engine = GameEngine(content);
  });

  GameState load(String save) => SaveCodec.decode(save, content);

  GameState touch(GameState state, String object) {
    final result = engine.apply(state, Touch(object));
    expect(result.isAllowed, isTrue, reason: object);
    return result.state;
  }

  List<String> answers(GameState state) => [
    for (final choice in engine.momentIn(state)!.choices) choice.id,
  ];

  /// Goes on until there is something to answer.
  GameState untilAsked(GameState state) {
    var now = state;
    while (engine.momentIn(now)!.choices.isEmpty) {
      now = engine.apply(now, const AdvanceScene()).state;
      expect(now.scene, isNotNull);
    }
    return now;
  }

  GameState atFinale({
    String leaf = 'kept',
    List<String> more = const [],
  }) => touch(
    load(
      savedStory(
        room: 'seventh_floor',
        clues: ['C01', 'C31', ...more],
        solved: const ['P01', 'P14'],
        decisions: {'leaf': leaf},
      ),
    ),
    'register',
  );

  group('talking', () {
    test('Mr. Lisle gives his account, and greets nobody twice', () {
      final first = engine.apply(load(savedStory()), const Touch('lisle'));
      expect(first.noted, ['C10']);
      expect(first.state.scene, (scene: 'lisle', part: 'start', line: 0));
      final later = touch(endScene(engine, first.state), 'lisle');
      expect(later.scene!.line, isNot(0));
    });

    test('a question is asked once, and comes when it can be asked', () {
      var state = untilAsked(touch(load(savedStory()), 'lisle'));
      expect(answers(state), ['chosen', 'seventh', 'leave']);
      state = engine.apply(state, const ChooseAnswer('chosen')).state;
      expect(answers(untilAsked(state)), ['seventh', 'leave']);

      final informed = load(savedStory(clues: ['C06', 'C12', 'C13']));
      expect(answers(untilAsked(touch(informed, 'lisle'))), [
        'chosen',
        'seventh',
        'books',
        'page',
        'portrait',
        'leave',
      ]);
    });

    test('nothing else can be done meanwhile', () {
      final state = touch(load(savedStory()), 'lisle');
      for (final action in const [
        Touch('rules'),
        InspectItem('invitation'),
        ReadClue('C01'),
        ChooseAnswer('leave'),
        ChooseAgain(),
      ]) {
        final result = engine.apply(state, action);
        expect(result.isAllowed, isFalse, reason: '$action');
        expect(result.state, state);
      }
      final asked = untilAsked(state);
      expect(engine.apply(asked, const AdvanceScene()).isAllowed, isFalse);
      expect(
        engine.apply(asked, const ChooseAnswer('dragon')).isAllowed,
        isFalse,
      );
      final outside = load(savedStory());
      expect(engine.apply(outside, const AdvanceScene()).isAllowed, isFalse);
    });

    test('every answer to every scene leads to an end', () {
      const many = ['C06', 'C12', 'C13', 'C21', 'C26', 'C28'];
      for (final clues in [
        many,
        <String>[],
      ]) {
        for (final decisions in const [
          <String, String>{},
          {'leaf': 'given'},
          {'leaf': 'kept'},
        ]) {
          for (final again in [true, false]) {
            final base = load(
              savedStory(
                clues: clues,
                decisions: decisions,
                seenScenes: [if (again) ...content.scenes.keys],
              ),
            );
            for (final scene in content.scenes.values) {
              final ids = [
                for (final part in scene.parts.values)
                  for (final choice in part.choices) choice.id,
              ];
              for (final id in ids) {
                final start = base.inScene((
                  scene: scene.id,
                  part: Scene.start,
                  line: scene.parts[Scene.start]!.lineFrom(0, base)!,
                ));
                final end = endScene(engine, start, [id]);
                expect(end.seenScenes, contains(scene.id));
              }
            }
          }
        }
      }
    });
  });

  group('the leaf', () {
    GameState carrying() => load(
      savedStory(
        room: 'catalogue_room',
        items: const ['invitation', 'study_key'],
      ),
    );

    test('Mr. Lisle asks for it on the way, once', () {
      var state = touch(carrying(), 'reading_room');
      expect(state.room, RoomId.readingRoom);
      expect(state.scene!.scene, 'leaf');
      state = endScene(engine, state, ['why', 'who', 'give']);
      expect(state.decisions, {'leaf': 'given'});
      expect(state.clues, contains('C25'));
      expect(state.clues, isNot(contains('C26')));

      state = touch(touch(state, 'catalogue_room'), 'reading_room');
      expect(state.scene, isNull);
    });

    test('it can be kept instead, and either way opens the Study', () {
      final shut = touch(load(savedStory()), 'study');
      expect(shut.room, RoomId.readingRoom);
      for (final (answer, clue) in const [('give', 'C25'), ('keep', 'C26')]) {
        final state = endScene(engine, touch(carrying(), 'reading_room'), [
          answer,
        ]);
        expect(state.clues, contains(clue));
        expect(touch(state, 'study').room, RoomId.study);
      }
    });

    test('nobody asks for what is not carried', () {
      final state = load(savedStory(room: 'catalogue_room'));
      expect(touch(state, 'reading_room').scene, isNull);
    });
  });

  group('the endings', () {
    const all = {
      'write_his': 'returned',
      'keep_mine': 'appointment',
      'write_both': 'shared',
    };

    test('the register waits for the pen and all five marks', () {
      GameState beside(List<String> clues, List<String> items) => load(
        savedStory(room: 'seventh_floor', clues: clues, items: items),
      );
      const register = Touch('register');
      const pen = ['keepers_pen'];
      expect(engine.apply(beside(nameClues, pen), register).opened, 'P14');
      expect(engine.apply(beside(nameClues, []), register).opened, isNull);
      for (final missing in nameClues) {
        final clues = [...nameClues]..remove(missing);
        final result = engine.apply(beside(clues, pen), register);
        expect(result.opened, isNull, reason: missing);
        expect(result.state.scene, isNull);
      }
    });

    test('the third way must have been understood', () {
      for (final (leaf, more, isOffered) in const [
        ('kept', <String>[], false),
        ('kept', ['C06'], false),
        ('kept', ['C21'], true),
        ('given', ['C21'], false),
        ('given', ['C06'], false),
        ('given', ['C06', 'C21'], true),
      ]) {
        final offered = answers(untilAsked(atFinale(leaf: leaf, more: more)));
        expect(
          offered.contains('write_both'),
          isOffered,
          reason: '$leaf with $more',
        );
        expect(offered, containsAll(['write_his', 'keep_mine', 'wait']));
      }
    });

    test('each can be reached both ways, and no two are told alike', () {
      final told = <String>{};
      for (final leaf in const ['given', 'kept']) {
        for (final MapEntry(key: answer, value: ending) in all.entries) {
          var state = untilAsked(
            atFinale(leaf: leaf, more: const ['C06', 'C21']),
          );
          state = engine.apply(state, ChooseAnswer(answer)).state;
          expect(state.ending, ending);
          final words = StringBuffer();
          while (state.scene != null) {
            words.write(engine.momentIn(state)!.line.text);
            state = engine.apply(state, const AdvanceScene()).state;
          }
          told.add('$words');
          expect(state.ending, ending);
          expect(state.seenEndings, {ending});
        }
      }
      expect(told, hasLength(6));
    });

    test('putting down the pen decides nothing', () {
      final state = endScene(engine, atFinale(), ['wait']);
      expect(state.ending, isNull);
      expect(untilAsked(touch(state, 'register')).scene!.part, Ending.part);
    });

    test('the last decision can be taken back, and only that one', () {
      final first = endScene(engine, atFinale(), ['write_his']);
      final again = engine.apply(first, const ChooseAgain());
      expect(again.isAllowed, isTrue);
      expect(again.state.ending, isNull);
      expect(again.state.decisions, {'leaf': 'kept'});
      expect(again.state.scene!.part, Ending.part);

      final second = endScene(engine, again.state, ['keep_mine']);
      expect(second.ending, 'appointment');
      expect(second.seenEndings, {'returned', 'appointment'});

      final early = load(savedStory());
      expect(engine.apply(early, const ChooseAgain()).isAllowed, isFalse);
    });

    test('the last questions are answered', () {
      final state = endScene(engine, atFinale(), ['write_his']);
      final theories = Journal(content.journal, state).theories;
      for (final id in const ['keeper', 'name']) {
        final known = theories.firstWhere((it) => it.theory.id == id);
        expect(known.stage.certainty, Certainty.answered, reason: id);
      }
    });
  });

  group('the whole chapter', () {
    /// Plays everything that has to be played. [aside] is looked at as well,
    /// as `room.object`.
    GameState playChapter(List<String> answers, [Set<String> aside = const {}]) {
      var state = engine.newGame;
      void go(List<String> objects) {
        for (final object in objects) {
          state = endScene(engine, touch(state, object), answers);
          for (final extra in aside) {
            final [room, thing] = extra.split('.');
            if (state.room.key == room) {
              state = endScene(engine, touch(state, thing), answers);
            }
          }
        }
      }

      void solve(String object, String puzzleId) {
        final opened = engine.apply(state, Touch(object));
        expect(opened.opened, puzzleId, reason: object);
        state = opened.state;
        for (final move in solutionOf(content.puzzles[puzzleId]!)) {
          state = engine.apply(state, PlayMove(puzzleId, move)).state;
        }
        expect(state.isSolved(puzzleId), isTrue, reason: puzzleId);
        state = endScene(engine, state, answers);
      }

      void use(String item, String object) =>
          state = engine.apply(state, UseItemOnObject(item, object)).state;

      go(['coat', 'register', 'lamp_card', 'last_portrait']);
      use('matches', 'desk_lamp');
      use('invitation', 'desk_lamp');
      solve('clock', 'P02');
      go(['reading_room', 'lisle', 'painting', 'lectern']);
      solve('desks', 'P03');
      go(['case']);
      solve('lectern', 'P04');
      go(['catalogue_room', 'filing_plate']);
      solve('cabinet', 'P05');
      solve('valves', 'P06');
      go(['bindery', 'nerys', 'ink_chart', 'tool_rack']);
      solve('bottles', 'P07');
      solve('sorting_table', 'P08');
      solve('sewing_frame', 'P09');
      go(['catalogue_room', 'reading_room', 'study']);
      go(['door_plate', 'cups', 'stair_sketch']);
      solve('ferry', 'P10');
      solve('evidence_board', 'P11');
      expect(state.items, contains('lantern'));
      solve('seventh_floor', 'P12');
      go(['seventh_floor', 'keepers_book', 'your_book']);
      solve('leaning_shelf', 'P13');
      solve('register', 'P14');
      expect(state.scene, isNull);
      return state;
    }

    test('can be finished with only what is needed', () {
      for (final (answer, ending) in const [
        ('write_his', 'returned'),
        ('keep_mine', 'appointment'),
      ]) {
        final state = playChapter(['keep', answer]);
        expect(state.ending, ending);
        expect(
          content.puzzles.keys.where((id) => !state.isSolved(id)),
          isEmpty,
        );
        expect(state.items.toSet(), content.items.keys.toSet());
        expect(load(SaveCodec.encode(state)), state);
      }
    });

    test('all but one of the 34 clues can be found, whatever is chosen', () {
      const aside = {
        'vestibule.early_portrait',
        'reading_room.rules',
        'catalogue_room.tally',
        'catalogue_room.tube_log',
        'bindery.folded_sheet',
        'study.drafts',
      };
      for (final (answer, lost) in const [('give', 'C26'), ('keep', 'C25')]) {
        final state = playChapter([answer, 'write_both'], aside);
        expect(state.ending, 'shared');
        expect(
          content.journal.clues.keys.where((id) => !state.clues.contains(id)),
          [lost],
        );
      }
    });
  });
}
