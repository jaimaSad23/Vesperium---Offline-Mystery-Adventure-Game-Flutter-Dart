import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/save/save_codec.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/presentation/art/character_art.dart';
import 'package:vesperium/presentation/art/item_art.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/art/library_atmosphere_art.dart';
import 'package:vesperium/presentation/art/library_room_art.dart';
import 'package:vesperium/presentation/art/ornament_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/puzzle_art.dart';
import 'package:vesperium/presentation/art/room_life_art.dart';
import 'package:vesperium/presentation/art/room_mystery_art.dart';
import 'package:vesperium/presentation/room/room_art.dart';

import '../helpers/app_harness.dart';

Future<ByteData> _pixels(
  void Function(Canvas canvas) paint, {
  required int width,
  required int height,
}) async {
  final recorder = PictureRecorder();
  paint(Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData();
  picture.dispose();
  image.dispose();
  return data!;
}

void main() {
  test('swell rises and falls inside its range only', () {
    expect(swell(0.1, 0.2, 0.4), 0);
    expect(swell(0.3, 0.2, 0.4), closeTo(1, 0.0001));
    expect(swell(0.5, 0.2, 0.4), 0);
  });

  test('a kept light looks like a new one', () async {
    const at = Offset(50, 50);
    Future<ByteData> lightBy(void Function(Canvas canvas) paint) => _pixels(
      (canvas) {
        canvas.drawPaint(solid(0xFF0E1424));
        paint(canvas);
      },
      width: 100,
      height: 100,
    );
    final fresh = await lightBy(
      (canvas) => canvas.drawCircle(at, 40, glow(at, 40, 0xFFFFB95E, 0.6)),
    );
    final kept = await lightBy(
      (canvas) => drawGlow(canvas, at, 40, 0xFFFFB95E, 0.6),
    );
    for (final (x, y) in const [(50, 50), (60, 45), (75, 50), (50, 82)]) {
      for (var part = 0; part < 3; part++) {
        final byte = (y * 100 + x) * 4 + part;
        expect(kept.getUint8(byte), closeTo(fresh.getUint8(byte), 3));
      }
    }
  });

  test('the glass is open and the wall is solid', () async {
    final data = await _pixels(paintRoom, width: 2000, height: 900);
    int alphaAt(int x, int y) => data.getUint8((y * 2000 + x) * 4 + 3);

    // A pane of the window, away from the lead and the lamplight.
    expect(alphaAt(430, 420), lessThan(60));
    // The wall between the window and the door.
    expect(alphaAt(885, 200), 255);
  });

  test('every room can be painted, still and moving', () {
    for (final id in RoomId.values) {
      final art = RoomArt.of(id);
      final canvas = Canvas(PictureRecorder());
      art.paintStill(canvas);
      for (var i = 0; i <= 40; i++) {
        paintRoomLife(canvas, i / 40, art.lights, art.dustRise);
        art.paintExtra?.call(canvas, i / 40);
        paintMist(canvas, i / 40, art.mist);
        paintForeground(canvas, i / 40);
      }
    }
  });

  test('what the player has changed can be painted', () async {
    final state = SaveCodec.decode(openDoorsSave, await diskContent().load());
    final canvas = Canvas(PictureRecorder());
    for (final id in RoomId.values) {
      for (var i = 0; i <= 10; i++) {
        RoomArt.of(id).paintChanges?.call(canvas, i / 10, state);
      }
    }
  });

  test('the scene can be painted at every moment of its loop', () {
    final canvas = Canvas(PictureRecorder());
    paintView(canvas);
    for (var i = 0; i <= 200; i++) {
      paintBeyondGlass(canvas, i / 200);
      paintInsideRoom(canvas, i / 200);
    }
  });

  test('every item has its own drawing', () async {
    final content = await diskContent().load();
    final drawings = <String>{};
    for (final id in content.items.keys) {
      final data = await _pixels(
        (canvas) => paintItem(canvas, const Size(40, 40), id),
        width: 40,
        height: 40,
      );
      drawings.add(data.buffer.asUint8List().join(','));
    }
    final unknown = await _pixels(
      (canvas) => paintItem(canvas, const Size(40, 40), 'unknown'),
      width: 40,
      height: 40,
    );
    expect(drawings, hasLength(content.items.length));
    expect(
      drawings,
      isNot(contains(unknown.buffer.asUint8List().join(','))),
    );
  });

  test('everyone who speaks has a face of their own', () async {
    final json = File('assets/content/chapter_01/story.json');
    final story = jsonDecode(json.readAsStringSync()) as Map<String, Object?>;
    final cast = (story['characters']! as List<Object?>).cast<String>();
    final faces = <String>{};
    for (final id in [...cast, 'unknown']) {
      final data = await _pixels(
        (canvas) => paintBust(canvas, const Size(60, 68), id),
        width: 60,
        height: 68,
      );
      faces.add(data.buffer.asUint8List().join(','));
    }
    expect(faces, hasLength(cast.length + 1));
  });

  test('the ornaments can be painted at small and large sizes', () {
    final canvas = Canvas(PictureRecorder());
    for (final size in const [Size(60, 60), Size(1200, 900)]) {
      paintPanel(canvas, size);
      paintPaper(canvas, size);
      paintSeal(canvas, size);
      paintJournal(canvas, size);
      paintRibbon(canvas, size, 0xFF7A2F45);
      paintPictureEdge(canvas, size);
      paintMedallion(canvas, size);
      for (final progress in const [0.0, 0.5, 1.0]) {
        paintThread(canvas, size, progress);
        paintTouch(canvas, Offset.zero, progress);
        paintSolved(canvas, size, progress);
        paintPuzzleLamp(canvas, size, progress);
        paintPuzzleClock(canvas, size, 9 + progress, 60 * progress);
        paintEmblem(canvas, size, progress, 0);
      }
    }
  });
}
