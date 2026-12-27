import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/art/library_atmosphere_art.dart';
import 'package:vesperium/presentation/art/library_room_art.dart';
import 'package:vesperium/presentation/art/ornament_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';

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

  test('the glass is open and the wall is solid', () async {
    final data = await _pixels(paintRoom, width: 2000, height: 900);
    int alphaAt(int x, int y) => data.getUint8((y * 2000 + x) * 4 + 3);

    // A pane of the window, away from the lead and the lamplight.
    expect(alphaAt(430, 420), lessThan(60));
    // The wall between the window and the door.
    expect(alphaAt(885, 200), 255);
  });

  test('the scene can be painted at every moment of its loop', () {
    final canvas = Canvas(PictureRecorder());
    paintView(canvas);
    for (var i = 0; i <= 200; i++) {
      paintBeyondGlass(canvas, i / 200);
      paintInsideRoom(canvas, i / 200);
    }
  });

  test('the ornaments can be painted at small and large sizes', () {
    final canvas = Canvas(PictureRecorder());
    for (final size in const [Size(60, 60), Size(1200, 900)]) {
      paintPanel(canvas, size);
      paintPaper(canvas, size);
      paintSeal(canvas, size);
      for (final progress in const [0.0, 0.5, 1.0]) {
        paintEmblem(canvas, size, progress, 0);
      }
    }
  });
}
