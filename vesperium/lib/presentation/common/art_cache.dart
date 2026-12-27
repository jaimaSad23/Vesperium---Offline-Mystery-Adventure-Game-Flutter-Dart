import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/art/library_room_art.dart';

/// Keeps still artwork as finished images, so that it is painted only once.
///
/// Everything drawn through [draw] also works without its image: it is then
/// painted directly, which looks the same and costs more.
class ArtCache {
  ArtCache({this.paintsAhead = true});

  /// Tests turn this off, because images cannot finish on a test's clock.
  final bool paintsAhead;

  static const Size sceneSize = Size(sceneWidth, sceneHeight);

  /// Images are larger than the canvas, to stay sharp on dense screens.
  static const double _detail = 1.2;

  /// Two for the title scene, and the three most recent rooms.
  static const int _limit = 5;

  final LinkedHashMap<String, ui.Image> _images = LinkedHashMap();

  /// Finishes the image called [name], unless it is already here.
  Future<void> prepare(String name, void Function(Canvas) paint) async {
    if (!paintsAhead) return;
    final ready = _images.remove(name);
    if (ready != null) {
      _images[name] = ready;
      return;
    }
    // Let the screen move once between two large pictures.
    await WidgetsBinding.instance.endOfFrame;
    try {
      _images[name] = await _render(paint);
    } on Object catch (error) {
      debugPrint('The picture "$name" could not be prepared. $error');
    }
    while (_images.length > _limit) {
      final oldest = _images.keys.firstWhere(
        (key) => !key.startsWith(titlePrefix),
      );
      _images.remove(oldest)!.dispose();
    }
  }

  /// Images whose name starts with this are never dropped.
  static const String titlePrefix = 'title.';

  final Map<String, ui.Image> _details = {};
  Future<void> _detailQueue = Future<void>.value();

  /// A small picture of part of a scene, if [prepareDetail] has finished it.
  ui.Image? detail(String name) => _details[name];

  /// Paints the part of a scene inside [view] as a small picture.
  ///
  /// One at a time, so that opening a full journal does not cause a pause.
  Future<void> prepareDetail(
    String name,
    void Function(Canvas) paint,
    Rect view,
  ) => _detailQueue = _detailQueue.then(
    (_) => _paintDetail(name, paint, view),
  );

  Future<void> _paintDetail(
    String name,
    void Function(Canvas) paint,
    Rect view,
  ) async {
    if (!paintsAhead || _details.containsKey(name)) return;
    const width = 420;
    final scale = width / view.width;
    final recorder = ui.PictureRecorder();
    paint(
      Canvas(recorder)
        ..scale(scale)
        ..translate(-view.left, -view.top),
    );
    final drawing = recorder.endRecording();
    try {
      _details[name] = await drawing.toImage(
        width,
        (view.height * scale).round(),
      );
    } on Object catch (error) {
      debugPrint('The detail "$name" could not be prepared. $error');
    } finally {
      drawing.dispose();
    }
  }

  void draw(Canvas canvas, String name, void Function(Canvas) paint) {
    final image = _images[name];
    if (image == null) {
      canvas.saveLayer(Offset.zero & sceneSize, Paint());
      paint(canvas);
      canvas.restore();
      return;
    }
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & sceneSize,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  Future<ui.Image> _render(void Function(Canvas) paint) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(_detail));
    final drawing = recorder.endRecording();
    try {
      return await drawing.toImage(
        (sceneSize.width * _detail).round(),
        (sceneSize.height * _detail).round(),
      );
    } finally {
      drawing.dispose();
    }
  }
}
