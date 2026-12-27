import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/engine/effect.dart';

import '../helpers/app_harness.dart';

const _folder = 'assets/content/chapter_01';

/// Reads the real files, with [changes] applied to the one at [path].
ContentLoader _withChange(String path, String Function(String text) changes) =>
    ContentLoader((file) async {
      final text = File(file).readAsStringSync();
      return file == path ? changes(text) : text;
    });

Matcher _faultIn(String file, String problem) => throwsA(
  isA<ContentException>()
      .having((error) => error.file, 'file', contains(file))
      .having((error) => error.problem, 'problem', contains(problem)),
);

void main() {
  test('the real rooms load and pass every check', () async {
    final map = await diskRooms();
    expect(map.rooms, hasLength(RoomId.values.length));
    for (final room in map.rooms) {
      expect(room.title, isNotEmpty);
      expect(room.exits, isNotEmpty);
      for (final object in room.objects) {
        expect(object.label.trim(), isNotEmpty);
        if (object is ExaminableObject) {
          for (final interaction in object.interactions) {
            // A scene has its own words.
            if (interaction.effects.any((it) => it is PlayScene)) continue;
            expect(
              interaction.text.length,
              greaterThan(20),
              reason: object.id,
            );
          }
        }
      }
    }
  });

  test('every door has a door back', () async {
    final map = await diskRooms();
    for (final room in map.rooms) {
      for (final exit in room.exits) {
        expect(
          map[exit.to].exits.map((back) => back.to),
          contains(room.id),
          reason: '${room.id.key} to ${exit.to.key}',
        );
      }
    }
  });

  test('a fault names the file and what is wrong', () async {
    const vestibule = '$_folder/rooms/vestibule.json';
    const strings = '$_folder/strings_en.json';
    await expectLater(
      _withChange(vestibule, (_) => '{ not json').load(),
      _faultIn('vestibule.json', 'not valid JSON'),
    );
    await expectLater(
      _withChange(
        vestibule,
        (text) => text.replaceFirst('"exit": "reading_room"', '"exit": "attic"'),
      ).load(),
      _faultIn('vestibule.json', 'unknown room'),
    );
    await expectLater(
      _withChange(
        strings,
        (text) => text.replaceFirst('vestibule.clock.text', 'moved'),
      ).load(),
      _faultIn('strings_en.json', 'vestibule.clock.text'),
    );
  });

  group('RoomMap refuses', () {
    const centre = HitArea(900, 300, 100, 100);

    ExaminableObject thing(String id, HitArea area) =>
        ExaminableObject(
          id: id,
          label: id,
          area: area,
          interactions: const [Interaction(text: 'A thing.')],
        );

    /// Six rooms in a ring, with [extra] in the first.
    RoomMap ring({
      List<RoomObject> extra = const [],
      RoomId? without,
      bool closed = true,
    }) {
      const rooms = RoomId.values;
      return RoomMap([
        for (final (index, id) in rooms.indexed)
          if (id != without)
            Room(
              id: id,
              title: id.key,
              objects: [
                if (closed || index < rooms.length - 1)
                  RoomExit(
                    id: 'on',
                    label: 'On',
                    area: const HitArea(300, 300, 100, 100),
                    to: rooms[(index + 1) % rooms.length],
                  ),
                if (index == 0) ...extra,
              ],
            ),
      ]);
    }

    Matcher refuses(String fault) => throwsA(
      isA<ArgumentError>().having(
        (error) => '${error.message}',
        'message',
        contains(fault),
      ),
    );

    test('nothing, when all is well', () {
      expect(ring(extra: [thing('a', centre)]).rooms, hasLength(6));
    });

    test('a missing room', () {
      expect(() => ring(without: RoomId.study), refuses('study is missing'));
    });

    test('a room that cannot be left', () {
      expect(() => ring(closed: false), refuses('cannot be reached'));
    });

    test('objects that repeat, overlap or leave the scene', () {
      const beside = HitArea(1100, 300, 100, 100);
      const touching = HitArea(950, 350, 100, 100);
      const outside = HitArea(1750, 300, 100, 100);
      expect(
        () => ring(extra: [thing('a', centre), thing('a', beside)]),
        refuses('appears twice'),
      );
      expect(
        () => ring(extra: [thing('a', centre), thing('b', touching)]),
        refuses('overlaps'),
      );
      expect(
        () => ring(extra: [thing('a', outside)]),
        refuses('outside the part'),
      );
    });
  });
}
