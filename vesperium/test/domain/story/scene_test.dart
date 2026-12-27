import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/story/scene.dart';

void main() {
  const hello = [SceneLine(text: 'Hello.')];

  Matcher refuses(String fault) => throwsA(
    isA<ArgumentError>().having(
      (error) => '${error.message}',
      'message',
      contains(fault),
    ),
  );

  Scene scene(List<ScenePart> parts) => Scene(id: 'talk', parts: parts);

  group('a scene refuses', () {
    test('to have no beginning, or a part twice', () {
      expect(
        () => scene([ScenePart(id: 'middle', lines: hello)]),
        refuses('no "start"'),
      );
      expect(
        () => scene([
          ScenePart(id: 'start', lines: hello),
          ScenePart(id: 'start', lines: hello),
        ]),
        refuses('twice'),
      );
    });

    test('parts that lead nowhere or are never reached', () {
      expect(
        () => scene([ScenePart(id: 'start', lines: hello, next: 'attic')]),
        refuses('no part "attic"'),
      );
      expect(
        () => scene([
          ScenePart(id: 'start', lines: hello),
          ScenePart(id: 'attic', lines: hello),
        ]),
        refuses('"attic" can never be reached'),
      );
    });

    test('to go round for ever', () {
      expect(
        () => scene([
          ScenePart(id: 'start', lines: hello, next: 'more'),
          ScenePart(id: 'more', lines: hello, next: 'start'),
        ]),
        refuses('never ends'),
      );
    });

    test('to fall silent, or leave the player without an answer', () {
      expect(
        () => scene([
          ScenePart(
            id: 'start',
            lines: const [SceneLine(text: 'Hm.', when: HasFlag('late'))],
          ),
        ]),
        refuses('nothing to say'),
      );
      expect(
        () => scene([
          ScenePart(
            id: 'start',
            lines: hello,
            choices: const [SceneChoice(id: 'yes', text: 'Yes.', isOnce: true)],
          ),
        ]),
        refuses('without an answer'),
      );
    });
  });

  test('answers wait for the last line, and leave out what does not apply', () {
    final talk = scene([
      ScenePart(
        id: 'start',
        lines: const [
          SceneLine(text: 'One.'),
          SceneLine(text: 'Never.', when: HasFlag('never')),
          SceneLine(text: 'Two.'),
        ],
        choices: const [
          SceneChoice(id: 'ask', text: 'Why?', isOnce: true),
          SceneChoice(id: 'dare', text: 'Or?', when: HasFlag('never')),
          SceneChoice(id: 'go', text: 'Goodbye.'),
        ],
      ),
    ]);
    final part = talk.parts['start']!;
    final fresh = GameState(room: RoomId.vestibule);
    expect(part.lineFrom(1, fresh), 2);
    expect(SceneMoment(talk, part, 0, fresh).choices, isEmpty);
    expect(
      SceneMoment(talk, part, 2, fresh).choices.map((it) => it.id),
      ['ask', 'go'],
    );
    final asked = fresh.copyWith(flags: [talk.flagFor(part.choices.first)]);
    expect(
      SceneMoment(talk, part, 2, asked).choices.map((it) => it.id),
      ['go'],
    );
  });
}
