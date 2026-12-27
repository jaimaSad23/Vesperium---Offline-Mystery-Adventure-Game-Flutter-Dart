import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/save/save_codec.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/linked_lamps_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/domain/story/scene.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/story_player.dart';

void main() {
  late GameContent content;
  late GameEngine engine;

  setUpAll(() async {
    content = await diskContent().load();
    engine = GameEngine(content);
  });

  /// Plays [actions] in order. Every one must be allowed.
  GameState play(GameState state, List<GameAction> actions) {
    for (final action in actions) {
      final result = engine.apply(state, action);
      expect(result.isAllowed, isTrue, reason: '$action');
      state = result.state;
    }
    return state;
  }

  group('conditions', () {
    final state = GameState(
      room: RoomId.vestibule,
      items: const ['matches'],
      clues: const ['C01'],
      flags: const ['lamp_lit'],
    );

    test('each kind asks the right question', () {
      expect(const Always().isMet(state), isTrue);
      expect(const HasItem('matches').isMet(state), isTrue);
      expect(const HasItem('sword').isMet(state), isFalse);
      expect(const HasClue('C01').isMet(state), isTrue);
      expect(const HasFlag('lamp_lit').isMet(state), isTrue);
      expect(const HasLink('same_man').isMet(state), isFalse);
      expect(const Not(HasFlag('lamp_lit')).isMet(state), isFalse);
      const mixed = [HasItem('matches'), HasItem('sword')];
      expect(const AllOf(mixed).isMet(state), isFalse);
      expect(const AnyOf(mixed).isMet(state), isTrue);
    });
  });

  group('collecting', () {
    test('the coat gives the matches once', () {
      final first = engine.apply(engine.newGame, const Touch('coat'));
      expect(first.found, ['matches']);
      expect(first.state.items, ['invitation', 'matches']);
      expect(first.state.clues, contains('C04'));

      final second = engine.apply(first.state, const Touch('coat'));
      expect(second.found, isEmpty);
      expect(second.state, first.state);
      expect(second.text, isNot(first.text));
    });

    test('items change the state, never the old one', () {
      final before = engine.newGame;
      engine.apply(before, const Touch('coat'));
      expect(before, engine.newGame);
    });
  });

  group('P01, Warm Writing', () {
    const strike = UseItemOnObject('matches', 'desk_lamp');
    const warm = UseItemOnObject('invitation', 'desk_lamp');

    test('is solved with matches, then the invitation', () {
      final state = play(engine.newGame, const [Touch('coat'), strike, warm]);
      expect(state.flags, contains('lamp_lit'));
      expect(state.clues, contains('C07'));
      expect(state.isSolved('P01'), isTrue);
    });

    test('a cold lamp reveals nothing', () {
      final result = engine.apply(engine.newGame, warm);
      expect(result.text, contains('cold'));
      expect(result.state, engine.newGame);
    });

    test('the invitation then shows its second message', () {
      final before = engine.apply(
        engine.newGame,
        const InspectItem('invitation'),
      );
      final state = play(engine.newGame, const [Touch('coat'), strike, warm]);
      final after = engine.apply(state, const InspectItem('invitation'));
      expect(before.text, contains('lemon'));
      expect(after.text, contains('Set the clock'));
    });

    test('repeating a step changes nothing', () {
      final state = play(engine.newGame, const [Touch('coat'), strike, warm]);
      expect(play(state, const [strike, warm]), state);
    });
  });

  group('using and combining', () {
    test('items combine in either order', () {
      final state = play(engine.newGame, const [Touch('coat')]);
      final one = engine.apply(
        state,
        const CombineItems('invitation', 'matches'),
      );
      final other = engine.apply(
        state,
        const CombineItems('matches', 'invitation'),
      );
      expect(one.text, contains('bare flame'));
      expect(other.text, one.text);
    });

    test('an item with no use here gets its own refusal', () {
      final result = engine.apply(
        engine.newGame,
        const UseItemOnObject('invitation', 'clock'),
      );
      expect(result.isAllowed, isTrue);
      expect(result.text, content.items['invitation']!.refusal);
      expect(result.state, engine.newGame);
    });

    test('impossible actions are refused and change nothing', () {
      for (final action in const [
        Touch('dragon'),
        InspectItem('matches'),
        UseItemOnObject('matches', 'desk_lamp'),
        UseItemOnObject('invitation', 'dragon'),
        CombineItems('invitation', 'invitation'),
        CombineItems('invitation', 'matches'),
      ]) {
        final result = engine.apply(engine.newGame, action);
        expect(result.isAllowed, isFalse, reason: '$action');
        expect(result.state, engine.newGame);
      }
    });
  });

  test('every room can be walked to, and every object answers', () {
    var state = SaveCodec.decode(openDoorsSave, content);
    final visited = <RoomId>{};
    void explore() {
      visited.add(state.room);
      final room = content.rooms[state.room];
      for (final object in room.objects.whereType<ExaminableObject>()) {
        state = endScene(engine, play(state, [Touch(object.id)]));
      }
      for (final exit in room.exits) {
        if (visited.contains(exit.to)) continue;
        final from = state.room;
        state = endScene(engine, play(state, [Touch(exit.id)]));
        explore();
        final back = content.rooms[state.room].exits.firstWhere(
          (door) => door.to == from,
        );
        state = endScene(engine, play(state, [Touch(back.id)]));
      }
    }

    explore();
    expect(visited, RoomId.values.toSet());
  });

  group('GameContent refuses', () {
    GameContent changed({
      List<Item> items = const [],
      List<ItemUse> uses = const [],
      List<String> startItems = const [],
      Iterable<Puzzle>? puzzles,
      Iterable<Scene>? scenes,
      Iterable<Ending>? endings,
    }) => GameContent(
      rooms: content.rooms,
      journal: content.journal,
      puzzles: puzzles ?? content.puzzles.values,
      scenes: scenes ?? content.scenes.values,
      endings: endings ?? content.endings.values,
      items: [...content.items.values, ...items],
      uses: [...content.uses, ...uses],
      startItems: [...content.startItems, ...startItems],
      startClues: content.startClues,
    );

    Matcher refuses(String fault) => throwsA(
      isA<ArgumentError>().having(
        (error) => '${error.message}',
        'message',
        contains(fault),
      ),
    );

    Item item(String id, {List<Interaction>? looks}) => Item(
      id: id,
      name: id,
      looks: looks ?? const [Interaction(text: 'A thing.')],
      refusal: 'No.',
    );

    ItemUse use(Interaction interaction, {String on = 'vestibule.clock'}) =>
        ItemUse(item: 'matches', on: on, interactions: [interaction]);

    test('items that are missing, repeated or never found', () {
      expect(() => changed(startItems: ['sword']), refuses('no item "sword"'));
      expect(() => changed(items: [item('matches')]), refuses('twice'));
      expect(() => changed(items: [item('sword')]), refuses('never be found'));
    });

    test('looks that change things or may have no answer', () {
      expect(
        () => changed(
          items: [
            item(
              'sword',
              looks: const [
                Interaction(text: 'It hums.', effects: [SetFlag('humming')]),
              ],
            ),
          ],
          startItems: ['sword'],
        ),
        refuses('must not change'),
      );
      expect(
        () => changed(
          items: [
            item(
              'sword',
              looks: const [
                Interaction(text: 'Lit.', when: HasFlag('lamp_lit')),
              ],
            ),
          ],
          startItems: ['sword'],
        ),
        refuses('no answer'),
      );
    });

    test('puzzles that are missing, closed for ever or already solved', () {
      Puzzle puzzle(PuzzleRules rules, {int hints = 3}) => Puzzle(
        id: 'P03',
        title: 'Lamps',
        objective: 'Light them.',
        rules: rules,
        success: 'Done.',
        hints: List.filled(hints, 'Look.'),
      );
      Iterable<Puzzle> replacing(Puzzle puzzle) => [
        for (final it in content.puzzles.values)
          it.id == puzzle.id ? puzzle : it,
      ];
      final others = content.puzzles.values.where((it) => it.id != 'P03');
      expect(() => changed(puzzles: others), refuses('no puzzle "P03"'));
      expect(
        () => changed(
          puzzles: replacing(puzzle(LinkedLampsRules([1, 0]), hints: 2)),
        ),
        refuses('does not have 3 hints'),
      );
      expect(
        () => changed(puzzles: replacing(puzzle(LinkedLampsRules([0, 0])))),
        refuses('does not start as a puzzle'),
      );
    });

    test('scenes and endings that cannot be reached', () {
      final scenes = content.scenes.values;
      final extra = Scene(
        id: 'dream',
        parts: [
          ScenePart(id: Scene.start, lines: const [SceneLine(text: 'Fog.')]),
        ],
      );
      expect(
        () => changed(scenes: scenes.where((it) => it.id != 'nerys')),
        refuses('no scene "nerys"'),
      );
      expect(
        () => changed(scenes: [...scenes, extra]),
        refuses('"dream" is never played'),
      );
      expect(
        () => changed(
          endings: [
            ...content.endings.values,
            const Ending(id: 'escape', title: 'Escape', closing: 'Out.'),
          ],
        ),
        refuses('"escape" can never be chosen'),
      );
    });

    test('uses that lead nowhere', () {
      expect(
        () => changed(
          uses: [use(const Interaction(text: 'Hm.'), on: 'vestibule.dragon')],
        ),
        refuses('does not exist'),
      );
      expect(
        () => changed(
          uses: [
            use(const Interaction(text: 'Hm.', when: HasFlag('snowing'))),
          ],
        ),
        refuses('never happens'),
      );
      expect(
        () => changed(
          uses: [
            use(const Interaction(text: 'Hm.', effects: [AddClue('C99')])),
          ],
        ),
        refuses('no clue "C99"'),
      );
    });
  });
}
