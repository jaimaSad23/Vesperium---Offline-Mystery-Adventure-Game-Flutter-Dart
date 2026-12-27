import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/library_scene.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Fills the screen with the living title scene.
///
/// With reduced motion the scene is still. The animation also stops by itself
/// when another screen covers this one.
class LibraryBackdrop extends StatefulWidget {
  const LibraryBackdrop({this.dim = 0, super.key});

  /// How far the scene fades into the dark, from 0 to 1.
  final double dim;

  @override
  State<LibraryBackdrop> createState() => _LibraryBackdropState();
}

class _LibraryBackdropState extends State<LibraryBackdrop>
    with SingleTickerProviderStateMixin {
  /// The moment shown when the scene is still.
  static const double _stillMoment = 0.12;

  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: VesperiumMotion.atmosphere,
    value: _stillMoment,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _time.value = _stillMoment;
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _ScenePainter(_time, GameScope.artOf(context)),
            ),
          ),
          if (widget.dim > 0)
            ColoredBox(
              color: VesperiumColors.midnight.withValues(alpha: widget.dim),
            ),
        ],
      ),
    );
  }
}

/// Scales the scene to cover the screen, with a slow drift of the camera.
class _ScenePainter extends CustomPainter {
  _ScenePainter(this.time, this.art) : super(repaint: time);

  final Animation<double> time;
  final ArtCache art;

  /// A little larger than needed, so the drift never shows an edge.
  static const double _margin = 1.03;
  static const double _drift = 14;

  @override
  void paint(Canvas canvas, Size size) {
    const scene = ArtCache.sceneSize;
    final scale =
        max(size.width / scene.width, size.height / scene.height) * _margin;
    final swing = sin(time.value * 2 * pi);
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - scene.width * scale) / 2 + swing * _drift * scale,
        (size.height - scene.height * scale) / 2,
      )
      ..scale(scale);
    LibraryScene.paint(
      canvas,
      art,
      t: time.value,
      sway: -swing * _drift * 0.7,
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => 
      oldDelegate.time != time || oldDelegate.art != art;
}
