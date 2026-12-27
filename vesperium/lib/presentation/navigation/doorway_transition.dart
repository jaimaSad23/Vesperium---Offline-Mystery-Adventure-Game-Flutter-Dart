import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';

/// The way into the library: a narrow door of light that opens until the room
/// fills the screen. It closes again on the way out.
class DoorwayTransition extends StatelessWidget {
  const DoorwayTransition({
    required this.opening,
    required this.child,
    super.key,
  });

  final Animation<double> opening;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: FadeTransition(
            opacity: opening.drive(CurveTween(curve: const Interval(0, 0.4))),
            child: const ColoredBox(color: VesperiumColors.midnight),
          ),
        ),
        ClipPath(clipper: _Doorway(opening), child: child),
        IgnorePointer(child: CustomPaint(painter: _DoorLight(opening))),
      ],
    );
  }
}

/// An arched door standing on the bottom edge. At 1 it covers the screen.
Path doorwayPath(Size size, double progress) {
  final opened = Curves.easeInOutCubic.transform(progress);
  final widest = size.width * 0.62;
  final half = lerpDouble(size.width * 0.012, widest, opened)!;
  final height = lerpDouble(
    size.height * 0.5,
    size.height * 1.06 + widest,
    opened,
  )!;
  final middle = size.width / 2;
  final shoulder = size.height - height + half;
  return Path()
    ..moveTo(middle - half, size.height)
    ..lineTo(middle - half, shoulder)
    ..arcToPoint(
      Offset(middle + half, shoulder),
      radius: Radius.circular(half),
    )
    ..lineTo(middle + half, size.height)
    ..close();
}

class _Doorway extends CustomClipper<Path> {
  _Doorway(this.opening) : super(reclip: opening);

  final Animation<double> opening;

  @override
  Path getClip(Size size) => opening.isCompleted
      ? (Path()..addRect(Offset.zero & size))
      : doorwayPath(size, opening.value);

  @override
  bool shouldReclip(_Doorway oldClipper) => oldClipper.opening != opening;
}

class _DoorLight extends CustomPainter {
  _DoorLight(this.opening) : super(repaint: opening);

  final Animation<double> opening;

  @override
  void paint(Canvas canvas, Size size) {
    final light = sin(opening.value * pi);
    if (light < 0.01) return;
    final door = doorwayPath(size, opening.value);
    for (final (colour, width, strength) in const [
      (VesperiumColors.violetLight, 26.0, 0.22),
      (VesperiumColors.candlelight, 10.0, 0.4),
      (VesperiumColors.gleam, 2.5, 1.0),
    ]) {
      canvas.drawPath(
        door,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = colour.withValues(alpha: strength * light),
      );
    }
  }

  @override
  bool shouldRepaint(_DoorLight oldDelegate) => oldDelegate.opening != opening;
}
