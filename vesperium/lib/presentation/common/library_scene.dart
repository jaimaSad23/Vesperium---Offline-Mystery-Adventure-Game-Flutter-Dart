import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/art/library_atmosphere_art.dart';
import 'package:vesperium/presentation/art/library_room_art.dart';
import 'package:vesperium/presentation/common/art_cache.dart';

/// The living title scene: the view outside, and the room with its window
/// left open, with moving things in and between them.
abstract final class LibraryScene {
  static const String _view = '${ArtCache.titlePrefix}view';
  static const String _room = '${ArtCache.titlePrefix}room';

  static Future<void> prepare(ArtCache art) async {
    await art.prepare(_view, paintView);
    await art.prepare(_room, paintRoom);
  }

  /// Draws the scene at moment [t] of its loop, from 0 to 1.
  ///
  /// [sway] slides the view behind the glass, which gives the room depth.
  static void paint(
    Canvas canvas,
    ArtCache art, {
    required double t,
    required double sway,
  }) {
    canvas
      ..save()
      ..translate(sway, 0);
    art.draw(canvas, _view, paintView);
    paintBeyondGlass(canvas, t);
    canvas.restore();
    art.draw(canvas, _room, paintRoom);
    paintInsideRoom(canvas, t);
  }
}
