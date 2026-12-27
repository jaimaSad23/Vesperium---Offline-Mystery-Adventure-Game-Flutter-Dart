import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/save/crc32.dart';
import 'package:vesperium/data/save/save_codec.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';

import '../../helpers/app_harness.dart';

/// One save of each earlier version, as that version wrote it. They must open
/// in every version to come.
const Map<int, String> _samples = {
  1:
      '{"schemaVersion":1,"state":{"room":"study","items":["invitation",'
      '"matches"],"clues":["C01","C07"],"flags":["lamp_lit"],'
      '"hasEntered":true}}',
  2:
      '{"schemaVersion":2,"state":{"room":"study","items":["invitation",'
      '"matches"],"clues":["C01","C07"],"flags":["lamp_lit"],"links":[],'
      '"readClues":["C01"],"hasEntered":true}}',
  3:
      '{"schemaVersion":3,"state":{"room":"study","items":["invitation",'
      '"matches"],"clues":["C01","C07"],"flags":["lamp_lit"],"links":[],'
      '"readClues":["C01"],"puzzles":{"P01":{"board":[1],"hintsRead":2}},'
      '"hasEntered":true}}',
  4:
      '{"schemaVersion":4,"state":{"room":"study","items":["invitation",'
      '"matches"],"clues":["C01","C07"],"flags":["lamp_lit"],"links":[],'
      '"readClues":["C01"],"puzzles":{"P01":{"board":[1],"hintsRead":2}},'
      '"seenScenes":["lisle"],"decisions":{"leaf":"kept"},"seenEndings":[],'
      '"hasEntered":true}}',
  5:
      '{"schemaVersion":5,"state":{"player":"Ada","room":"study","items":'
      '["invitation","matches"],"clues":["C01","C07"],"flags":["lamp_lit"],'
      '"links":[],"readClues":["C01"],"puzzles":{"P01":{"board":[1],'
      '"hintsRead":2}},"seenScenes":["lisle"],"decisions":{"leaf":"kept"},'
      '"seenEndings":[],"hasEntered":true}}',
};

void main() {
  late GameContent content;

  setUpAll(() async => content = await diskContent().load());

  final full = GameState(
    player: 'Zoë 🜁',
    room: RoomId.study,
    items: const ['invitation', 'lantern'],
    clues: const ['C30', 'C01'],
    flags: const ['lamp_lit', 'said.lisle.seventh'],
    links: const ['same_man'],
    readClues: const ['C01'],
    puzzles: {
      'P02': PuzzleProgress(board: const [8, 3, 0], hintsRead: 1),
    },
    seenScenes: const ['lisle'],
    decisions: const {'leaf': 'given'},
    seenEndings: const ['returned'],
    scene: (scene: 'leaf', part: 'start', line: 1),
    hasEntered: true,
  );

  test('the checksum is the CRC-32 that everyone uses', () {
    expect(crc32(ascii.encode('123456789')), 0xCBF43926);
    expect(crc32(const []), 0);
  });

  test('everything comes back as it was', () {
    final save = SaveCodec.encode(full);
    expect(SaveCodec.decode(save, content), full);
    expect(SaveCodec.encode(SaveCodec.decode(save, content)), save);
  });

  test('every earlier version still opens', () {
    expect(_samples.keys, [for (var i = 1; i < SaveCodec.version; i++) i]);
    for (final MapEntry(key: version, value: save) in _samples.entries) {
      final state = SaveCodec.decode(save, content);
      expect(state.room, RoomId.study, reason: 'version $version');
      expect(state.items, ['invitation', 'matches']);
      expect(state.clues, {'C01', 'C07'});
      expect(state.isSolved('P01'), isTrue);
      expect(state.player, version < 5 ? GameState.defaultPlayer : 'Ada');
    }
  });

  test('any single changed letter is found', () {
    final save = SaveCodec.encode(full);
    final start = save.indexOf('"state"');
    for (var i = start; i < save.length; i += 7) {
      final other = save[i] == 'x' ? 'y' : 'x';
      final damaged = save.replaceRange(i, i + 1, other);
      expect(
        () => SaveCodec.decode(damaged, content),
        throwsFormatException,
        reason: 'letter $i',
      );
    }
  });

  test('a save without its checksum is refused', () {
    final json = jsonDecode(SaveCodec.encode(full)) as Map<String, Object?>
      ..remove('checksum');
    expect(
      () => SaveCodec.decode(jsonEncode(json), content),
      throwsFormatException,
    );
  });

  test('a save from a later version is told apart from a damaged one', () {
    expect(
      () => SaveCodec.decode('{"schemaVersion":99,"state":{}}', content),
      throwsA(
        isA<NewerSaveException>().having((it) => it.version, 'version', 99),
      ),
    );
  });
}
