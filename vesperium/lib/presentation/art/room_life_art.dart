import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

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

/// Living light and drifting dust. [t] runs from 0 to 1 and loops.
///
/// [rise] is how many times the dust crosses the room, upward when positive.
void paintRoomLife(Canvas canvas, double t, List<RoomLight> lights, int rise) {
  const turn = 2 * pi;
  for (final light in lights) {
    final beat = 0.75 + 0.25 * sin(t * turn * light.pulses + light.x);
    shine(
      canvas,
      Offset(light.x, light.y),
      light.radius,
      light.colour,
      light.strength * beat,
    );
  }
  final random = Random(17);
  for (var i = 0; i < 54; i++) {
    final from = random.nextDouble() * 900;
    final across = random.nextDouble() * 2000;
    final phase = random.nextDouble();
    final size = 0.9 + random.nextDouble() * 1.8;
    final y = (from - t * 900 * rise + 900 * 8) % 900;
    final x = across + sin((t * 4 + phase) * turn) * 30;
    final shimmer = 0.5 + 0.5 * sin((t * 9 + phase) * turn);
    final strength = (0.12 + 0.42 * shimmer) * sin(y / 900 * pi);
    canvas.drawCircle(
      Offset(x, y),
      size,
      Paint()..color = const Color(0xFFFFE9BC).withValues(alpha: strength),
    );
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
