import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/library_room_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';

/// The moving parts of the title scene. [t] runs from 0 to 1 and loops; every
/// movement repeats a whole number of times, so the loop has no visible join.

const double _turn = 2 * pi;

/// Beyond the glass: a ferry nobody remembers, a falling star, a visitor.
void paintBeyondGlass(Canvas canvas, double t) {
  final x = 330 + t * 460;
  final shown = min(1.0, swell(t, 0, 1) * 4);
  final y = 584 + sin(t * _turn * 9) * 1.2;
  canvas.drawPath(
    Path()
      ..moveTo(x - 26, y)
      ..lineTo(x + 26, y)
      ..lineTo(x + 20, y + 8)
      ..lineTo(x - 21, y + 8)
      ..close(),
    Paint()..color = const Color(0xFF070A18).withValues(alpha: shown),
  );
  canvas.drawRect(
    Rect.fromLTRB(x - 14, y - 8, x + 10, y),
    Paint()..color = const Color(0xFF070A18).withValues(alpha: shown),
  );
  for (var i = 0; i < 3; i++) {
    final port = Offset(x - 9 + i * 8, y - 4);
    canvas.drawCircle(port, 14, glow(port, 14, 0xFFFFC870, 0.5 * shown));
    canvas.drawCircle(port, 1.7, glow(port, 3, 0xFFFFF0CC, shown));
  }

  final fall = swell(t, 0.3, 0.325);
  if (fall > 0) {
    final along = (t - 0.3) / 0.025;
    final head = Offset(400 + along * 170, 130 + along * 70);
    canvas.drawLine(
      head,
      head.translate(-60, -25),
      line(0xFFFFFFFF, 1.6)
        ..color = const Color(0xFFFFFFFF).withValues(alpha: fall * 0.8),
    );
  }

  // For a few seconds in each loop, someone is standing outside.
  final presence = swell(t, 0.52, 0.72);
  if (presence > 0) {
    final figure = Path()
      // A long coat with the collar up, and a brimmed hat.
      ..moveTo(418, 700)
      ..quadraticBezierTo(420, 556, 446, 542)
      ..lineTo(457, 530)
      ..lineTo(464, 524)
      ..quadraticBezierTo(459, 513, 461, 502)
      ..quadraticBezierTo(446, 501, 437, 494)
      ..quadraticBezierTo(448, 492, 461, 487)
      ..quadraticBezierTo(462, 462, 482, 464)
      ..quadraticBezierTo(502, 462, 503, 487)
      ..quadraticBezierTo(516, 492, 527, 494)
      ..quadraticBezierTo(518, 501, 503, 502)
      ..quadraticBezierTo(505, 513, 500, 524)
      ..lineTo(507, 530)
      ..lineTo(518, 542)
      ..quadraticBezierTo(544, 556, 546, 700)
      ..close();
    canvas.drawPath(
      figure,
      Paint()..color = const Color(0xFF05070F).withValues(alpha: presence * 0.9),
    );
    canvas.drawPath(
      figure,
      line(0xFFB9C4FF, 1.5)
        ..color = const Color(0xFFB9C4FF).withValues(alpha: presence * 0.35),
    );
  }
}

/// Inside the room: moonbeams, lamplight, the door, mist, script and dust.
void paintInsideRoom(Canvas canvas, double t) {
  _moonbeams(canvas, t);
  _lights(canvas, t);
  _mist(canvas, t);
  _script(canvas, t);
  _dust(canvas, t);
}

void _moonbeams(Canvas canvas, double t) {
  const area = Rect.fromLTRB(150, 300, 760, 900);
  for (var i = 0; i < 4; i++) {
    final x = 392.0 + i * 88;
    final strength = 0.055 + 0.03 * sin((t * (2 + i) + i * 0.23) * _turn);
    final beam = Color(0xFFB9C4FF).withValues(alpha: strength);
    canvas.drawPath(
      Path()
        ..moveTo(x, 320)
        ..lineTo(x + 56, 320)
        ..lineTo(x - 90, 900)
        ..lineTo(x - 230, 900)
        ..close(),
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = Gradient.linear(
          area.topCenter,
          area.bottomCenter,
          [beam.withValues(alpha: 0), beam, beam.withValues(alpha: 0)],
          [0, 0.3, 1],
        ),
    );
  }
}

void _lights(Canvas canvas, double t) {
  final flicker =
      0.34 + 0.05 * sin(t * _turn * 47) + 0.035 * sin(t * _turn * 113 + 1);
  canvas.drawCircle(
    lampCentre,
    210,
    glow(lampCentre, 210, 0xFFFFB95E, flicker)..blendMode = BlendMode.plus,
  );
  canvas.drawCircle(
    bookCentre,
    170,
    glow(bookCentre, 170, 0xFFFFD890, 0.2 + 0.08 * sin(t * _turn * 6))
      ..blendMode = BlendMode.plus,
  );

  // The door breathes.
  const crack = Offset(920, 580);
  final breath = 0.34 + 0.2 * sin(t * _turn * 7);
  canvas.save();
  canvas.translate(crack.dx, crack.dy);
  canvas.scale(0.42, 1);
  canvas.drawCircle(
    Offset.zero,
    300,
    glow(Offset.zero, 300, 0xFF9A6CFF, breath)..blendMode = BlendMode.plus,
  );
  canvas.restore();
}

void _mist(Canvas canvas, double t) {
  for (var i = 0; i < 6; i++) {
    final sway = sin((t * (1 + i % 2) + i * 0.17) * _turn) * 90;
    canvas.save();
    canvas.translate(120.0 + i * 190 + sway, 872);
    canvas.scale(1, 0.2);
    canvas.drawCircle(
      Offset.zero,
      270,
      glow(Offset.zero, 270, i.isEven ? 0xFF8C9BE0 : 0xFF8E6BD0, 0.17),
    );
    canvas.restore();
  }
}

final List<Path> _glyphs = List.generate(12, (i) => glyphPath(i * 31 + 5));

/// Writing that leaves the open book and drifts away.
void _script(Canvas canvas, double t) {
  for (var i = 0; i < 30; i++) {
    final life = (t * 4 + i / 30) % 1;
    final spin = (life * 1.3 + i * 0.37) * _turn;
    final spread = 16 + life * 112;
    final x = bookCentre.dx + sin(spin) * spread + life * life * 130;
    final y = bookCentre.dy - 20 - life * 440;
    final strength = min(1.0, life * 7) * (1 - life * life);
    final tint = Color.lerp(
      const Color(0xFFFFE2A3),
      const Color(0xFFB48CFF),
      life,
    )!;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(sin(spin) * 0.6);
    canvas.scale(1.1 + life * 1.1);
    final glyph = _glyphs[i % 12];
    canvas.drawPath(
      glyph,
      line(0, 4)..color = tint.withValues(alpha: strength * 0.34),
    );
    canvas.drawPath(
      glyph,
      line(0, 1.15)..color = tint.withValues(alpha: strength * 0.95),
    );
    canvas.restore();
  }
}

final List<double> _scatter = _scatterDust();

List<double> _scatterDust() {
  final random = Random(11);
  return List.generate(60 * 4, (_) => random.nextDouble());
}

void _dust(Canvas canvas, double t) {
  for (var i = 0; i < 60; i++) {
    final phase = _scatter[i * 4 + 2];
    final rises = 1 + i % 2;
    final y = (_scatter[i * 4 + 1] * 900 - t * 900 * rises + 1800) % 900;
    final x =
        220 +
        _scatter[i * 4] * 880 +
        sin((t * 5 + phase) * _turn) * (10 + 26 * _scatter[i * 4 + 3]);
    final shimmer = 0.5 + 0.5 * sin((t * 9 + phase) * _turn);
    final strength = (0.15 + 0.5 * shimmer) * sin(y / 900 * pi);
    canvas.drawCircle(
      Offset(x, y),
      0.9 + 1.9 * _scatter[i * 4 + 3],
      Paint()..color = const Color(0xFFFFE9BC).withValues(alpha: strength),
    );
  }
}
