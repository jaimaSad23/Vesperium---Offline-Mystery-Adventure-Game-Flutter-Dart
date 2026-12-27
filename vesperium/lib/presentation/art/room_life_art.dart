import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';

/// A light that breathes, or flickers when [pulses] is high.
class RoomLight {
  const RoomLight(
    this.x,
    this.y,
    this.radius,
    this.colour,
    this.strength,
    this.pulses,
  );

  final double x;
  final double y;
  final double radius;
  final int colour;
  final double strength;

  /// Whole beats in one loop, so the loop has no visible join.
  final int pulses;
}

const Color _dustColour = Color(0xFFFFE9BC);

/// Where each grain of dust starts. Worked out once, not in every frame.
final List<({double from, double across, double phase, double size})> _dust =
    _scatter(17);

List<({double from, double across, double phase, double size})> _scatter(
  int seed,
) {
  final random = Random(seed);
  return [
    for (var i = 0; i < 54; i++)
      (
        from: random.nextDouble() * 900,
        across: random.nextDouble() * 2000,
        phase: random.nextDouble(),
        size: 0.9 + random.nextDouble() * 1.8,
      ),
  ];
}

/// Living light and drifting dust. [t] runs from 0 to 1 and loops.
///
/// [rise] is how many times the dust crosses the room, upward when positive.
void paintRoomLife(Canvas canvas, double t, List<RoomLight> lights, int rise) {
  const turn = 2 * pi;
  for (final light in lights) {
    final beat = 0.75 + 0.25 * sin(t * turn * light.pulses + light.x);
    drawGlow(
      canvas,
      Offset(light.x, light.y),
      light.radius,
      light.colour,
      light.strength * beat,
      blendMode: BlendMode.plus,
    );
  }
  final paint = Paint();
  for (final (:from, :across, :phase, :size) in _dust) {
    final y = (from - t * 900 * rise + 900 * 8) % 900;
    final x = across + sin((t * 4 + phase) * turn) * 30;
    final shimmer = 0.5 + 0.5 * sin((t * 9 + phase) * turn);
    final strength = (0.12 + 0.42 * shimmer) * sin(y / 900 * pi);
    paint.color = _dustColour.withValues(alpha: strength);
    canvas.drawCircle(Offset(x, y), size, paint);
  }
}

/// Rain running down the Vestibule's fanlight.
void paintFanlightRain(Canvas canvas, double t) {
  canvas.save();
  canvas.clipPath(
    Path()
      ..moveTo(866, 354)
      ..arcTo(
        Rect.fromCircle(center: const Offset(1000, 354), radius: 134),
        pi,
        pi,
        false,
      )
      ..close(),
  );
  final random = Random(23);
  for (var i = 0; i < 34; i++) {
    final x = 866 + random.nextDouble() * 268;
    final speed = 14 + random.nextInt(12);
    final fall = (random.nextDouble() + t * speed) % 1;
    final y = 214 + fall * 146;
    canvas.drawLine(Offset(x, y), Offset(x - 2, y + 13), line(0x99E6ECFF, 1.6));
  }
  canvas.restore();
}

/// Warm light under a door that has been unlocked, and spilling from it.
void paintUnlocked(Canvas canvas, Rect door) {
  final sill = Rect.fromLTRB(
    door.left + 12,
    door.bottom - 9,
    door.right - 12,
    door.bottom - 3,
  );
  canvas.drawRect(sill, solid(0xFFFFE2A3));
  canvas.save();
  canvas.translate(door.center.dx, door.bottom);
  canvas.scale(1, 0.26);
  canvas.drawCircle(
    Offset.zero,
    door.width,
    glow(Offset.zero, door.width, 0xFFFFC870, 0.55),
  );
  canvas.restore();
}
