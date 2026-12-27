import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/art/library_atmosphere_art.dart';
import 'package:vesperium/presentation/art/library_room_art.dart';

/// The title scene, painted once into two images so that animating over it is
/// cheap: the view outside, and the room with its window left open.
abstract final class LibraryScene {
  static const Size size = Size(sceneWidth, sceneHeight);

  /// Images are larger than the canvas, to stay sharp on dense screens.
  static const double _detail = 1.2;

  static ui.Image? _view;
  static ui.Image? _room;

  /// Paints both images. If that fails, the scene is painted directly.
  static Future<void> prepare() async {
    if (_view != null && _room != null) return;
    try {
      _view = await _render(paintView);
      _room = await _render(paintRoom);
    } on Object catch (error) {
      debugPrint('The title scene could not be prepared. $error');
    }
  }

  static Future<ui.Image> _render(void Function(Canvas canvas) paint) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(_detail));
    final drawing = recorder.endRecording();
    try {
      return await drawing.toImage(
        (size.width * _detail).round(),
        (size.height * _detail).round(),
      );
    } finally {
      drawing.dispose();
    }
  }

  /// Draws the whole scene at moment [t] of its loop, from 0 to 1.
  ///
  /// [sway] slides the view behind the glass, which gives the room depth.
  static void paint(Canvas canvas, {required double t, required double sway}) {
    final view = _view;
    final room = _room;
    canvas
      ..save()
      ..translate(sway, 0);
    if (view == null) {
      paintView(canvas);
    } else {
      _drawImage(canvas, view);
    }
    paintBeyondGlass(canvas, t);
    canvas.restore();

    if (room == null) {
      canvas.saveLayer(Offset.zero & size, Paint());
      paintRoom(canvas);
      canvas.restore();
    } else {
      _drawImage(canvas, room);
    }
    paintInsideRoom(canvas, t);
  }

  static void _drawImage(Canvas canvas, ui.Image image) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}
