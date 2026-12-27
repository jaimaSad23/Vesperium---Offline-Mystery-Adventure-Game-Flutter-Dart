import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The pieces of puzzles, seen close up.

/// The clock face, large enough to set by hand.
void paintPuzzleClock(Canvas canvas, Size size, double hour, double minute) {
  final centre = size.center(Offset.zero);
  final radius = size.shortestSide / 2 - 4;
  final ring = Rect.fromCircle(center: centre, radius: radius);
  canvas.drawCircle(centre.translate(0, 5), radius, solid(0x99000000));
  canvas.drawCircle(centre, radius, down(ring, [0xFFF2D08A, 0xFF6E4A22]));
  canvas.drawCircle(centre, radius * 0.95, solid(0xFF1B1115));
  // Stars around the case, one for each hour.
  for (var i = 0; i < 12; i++) {
    final angle = i * pi / 6;
    final at = centre.translate(
      sin(angle) * radius * 0.9,
      -cos(angle) * radius * 0.9,
    );
    canvas.drawPath(starPath(at, radius * 0.045), solid(0xFFE4C27C));
  }
  clockFace(canvas, centre, radius * 0.84, hour, minute);
  for (var i = 0; i < 60; i++) {
    if (i % 5 == 0) continue;
    final angle = i * pi / 30;
    canvas.drawCircle(
      centre.translate(sin(angle) * radius * 0.72, -cos(angle) * radius * 0.72),
      max(0.7, radius * 0.008),
      solid(0x99503A2C),
    );
  }
  canvas.drawPath(
    starPath(centre.translate(0, radius * 0.34), radius * 0.09),
    solid(0x668A6838),
  );
}

/// One desk lamp on the shared pipe. [light] runs from 0, dark, to 1, lit.
void paintPuzzleLamp(Canvas canvas, Size size, double light) {
  final middle = size.width / 2;
  final base = size.height * 0.8;
  final scale = min(size.width / 122, base / 138);
  final pipe = Rect.fromLTRB(0, base + 9, size.width, base + 16);
  canvas.drawRect(pipe, down(pipe, [0xFFE6C079, 0xFF6E4A22]));
  canvas.drawLine(
    Offset(middle, base),
    Offset(middle, base + 12),
    line(0xFFB08D4E, 6),
  );
  canvas.drawCircle(Offset(middle, base + 12), 8, solid(0xFF8A6838));
  canvas.drawPath(
    starPath(Offset(middle, base + 12), 6),
    solid(light > 0.5 ? 0xFFFFF3D0 : 0xFFC9A45C),
  );
  if (light > 0) {
    final at = Offset(middle, base - 74 * scale);
    final reach = size.width * 0.82;
    canvas.drawCircle(at, reach, glow(at, reach, 0xFFFFB95E, 0.55 * light));
  }
  tableLamp(canvas, middle, base, scale, light > 0.5);
  if (light > 0) {
    final pool = Offset(middle, base);
    canvas.save();
    canvas.translate(pool.dx, pool.dy);
    canvas.scale(1, 0.22);
    canvas.drawCircle(
      Offset.zero,
      size.width * 0.5,
      glow(Offset.zero, size.width * 0.5, 0xFFFFE2A3, 0.7 * light),
    );
    canvas.restore();
  }
}

/// Light and stars passing over a solved puzzle. [progress] runs 0 to 1.
void paintSolved(Canvas canvas, Size size, double progress) {
  if (progress <= 0 || progress >= 1) return;
  final centre = size.center(Offset.zero);
  final far = size.longestSide * 0.62;
  final reach = far * sin(progress * pi / 2);
  final fade = 1 - progress;
  canvas.drawCircle(centre, far, glow(centre, far, 0xFFFFD890, fade * 0.55));
  canvas.drawCircle(
    centre,
    reach,
    line(0, 2)..color = const Color(0xFFF2D9A0).withValues(alpha: fade * 0.8),
  );
  for (var i = 0; i < 28; i++) {
    final angle = i * 2.399963;
    final distance = reach * (0.35 + (i * 37 % 65) / 100);
    canvas.drawPath(
      starPath(
        centre.translate(cos(angle) * distance, sin(angle) * distance),
        (6.0 + i % 4 * 3) * fade,
      ),
      Paint()
        ..color = (i.isEven ? const Color(0xFFFFF3D0) : const Color(0xFFC9A8FF))
            .withValues(alpha: fade),
    );
  }
}
