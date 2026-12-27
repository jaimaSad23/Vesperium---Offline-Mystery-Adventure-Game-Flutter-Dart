import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/presentation/art/item_art.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/room/room_art.dart';

/// A clue's illustration: the thing itself as it stands in its room, tinted
/// like an old engraving and pasted onto the page.
class CluePicture extends StatefulWidget {
  const CluePicture({required this.clue, required this.width, super.key});

  static const double shape = 1.42;

  final Clue clue;
  final double width;

  @override
  State<CluePicture> createState() => _CluePictureState();
}

class _CluePictureState extends State<CluePicture> {
  String? _requested;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _request();
  }

  @override
  void didUpdateWidget(CluePicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    _request();
  }

  void _request() {
    final clue = widget.clue;
    if (_requested == clue.id) return;
    _requested = clue.id;
    final view = _viewOf(clue, GameScope.of(context));
    if (view == null) return;
    unawaited(_prepare(GameScope.artOf(context), clue, view));
  }

  Future<void> _prepare(ArtCache art, Clue clue, Rect view) async {
    await art.prepareDetail(
      clue.id,
      RoomArt.of(clue.room).paintStill,
      view,
    );
    if (mounted) setState(() {});
  }

  /// The part of the room around the pictured object, in the right shape.
  static Rect? _viewOf(Clue clue, GameController game) {
    final area = game.pictureOf(clue)?.area;
    if (area == null) return null;
    const air = 1.24;
    final width = max(area.width, area.height * CluePicture.shape) * air;
    final height = width / CluePicture.shape;
    return Rect.fromCenter(
      center: Offset(area.centreX, area.centreY),
      width: width,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final clue = widget.clue;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.width, widget.width / CluePicture.shape),
        painter: _CluePainter(
          clue: clue,
          image: GameScope.artOf(context).detail(clue.id),
        ),
      ),
    );
  }
}

class _CluePainter extends CustomPainter {
  const _CluePainter({
    required this.clue,
    required this.image,
  });

  /// Warm browns, brighter than the rooms so that the picture reads on paper.
  static const ColorFilter _engraving = ColorFilter.matrix([
    0.62, 0.66, 0.30, 0, 34, //
    0.50, 0.58, 0.26, 0, 24,
    0.36, 0.42, 0.26, 0, 14,
    0, 0, 0, 1, 0,
  ]);

  final Clue clue;
  final ui.Image? image;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas
      ..drawRect(area.shift(const Offset(2, 3)), solid(0x55301C10))
      ..drawRect(area, solid(0xFF2A1C1B))
      ..save()
      ..clipRect(area);
    final picture = image;
    if (picture != null) {
      canvas.drawImageRect(
        picture,
        Rect.fromLTWH(
          0,
          0,
          picture.width.toDouble(),
          picture.height.toDouble(),
        ),
        area,
        Paint()
          ..colorFilter = _engraving
          ..filterQuality = FilterQuality.medium,
      );
    } else if (clue.pictureItem case final item?) {
      canvas.translate((size.width - size.height) / 2, 0);
      paintItem(canvas, Size.square(size.height), item);
    } else {
      // Also what shows for the moment before a picture is ready.
      canvas.drawPath(
        starPath(area.center, size.height * 0.3),
        solid(0xFFC9A45C),
      );
    }
    canvas.restore();
    paintPictureEdge(canvas, size);
  }

  @override
  bool shouldRepaint(_CluePainter oldDelegate) =>
      oldDelegate.clue.id != clue.id || oldDelegate.image != image;
}
