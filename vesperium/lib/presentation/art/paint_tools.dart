import 'dart:math';
import 'dart:ui';

/// Short names for the paints used by the scene painters.

Paint solid(int colour) => Paint()..color = Color(colour);

Paint line(int colour, double width) => Paint()
  ..color = Color(colour)
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = width;

/// Colours spread evenly from the top of [area] to the bottom.
Paint down(Rect area, List<int> colours) =>
    _linear(area.topCenter, area.bottomCenter, colours);

/// Colours spread evenly from the left of [area] to the right.
Paint across(Rect area, List<int> colours) =>
    _linear(area.centerLeft, area.centerRight, colours);

Paint _linear(Offset from, Offset to, List<int> colours) {
  final steps = colours.length - 1;
  final stops = <double>[];
  final shades = <Color>[];
  for (var i = 0; i <= steps; i++) {
    stops.add(i / steps);
    shades.add(Color(colours[i]));
  }
  return Paint()..shader = Gradient.linear(from, to, shades, stops);
}

/// A soft round light that fades to nothing at [radius].
Paint glow(Offset centre, double radius, int colour, double strength) {
  final light = Color(colour);
  return Paint()
    ..shader = Gradient.radial(
      centre,
      radius,
      [
        light.withValues(alpha: strength),
        light.withValues(alpha: strength * 0.36),
        light.withValues(alpha: 0),
      ],
      [0, 0.42, 1],
    );
}

final Map<int, Shader> _lights = {};

/// Draws the same light as [glow], for things painted in every frame.
///
/// One gradient is kept for each colour, and moved, sized and dimmed as
/// needed, instead of making a new one each time.
void drawGlow(
  Canvas canvas,
  Offset centre,
  double radius,
  int colour,
  double strength, {
  BlendMode blendMode = BlendMode.srcOver,
}) {
  if (strength <= 0 || radius <= 0) return;
  final light = _lights[colour] ??= glow(Offset.zero, 1, colour, 1).shader!;
  canvas
    ..save()
    ..translate(centre.dx, centre.dy)
    ..scale(radius)
    ..drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = light
        ..blendMode = blendMode
        ..color = Color.fromRGBO(0, 0, 0, strength > 1 ? 1 : strength),
    )
    ..restore();
}

/// A four-pointed star, the recurring mark of the library.
Path starPath(Offset centre, double radius) {
  final waist = radius * 0.2;
  final x = centre.dx;
  final y = centre.dy;
  return Path()
    ..moveTo(x, y - radius)
    ..lineTo(x + waist, y - waist)
    ..lineTo(x + radius, y)
    ..lineTo(x + waist, y + waist)
    ..lineTo(x, y + radius)
    ..lineTo(x - waist, y + waist)
    ..lineTo(x - radius, y)
    ..lineTo(x - waist, y - waist)
    ..close();
}

/// One letter of the library's own script, about ten units tall.
///
/// It is decoration only: no puzzle asks the player to read it.
Path glyphPath(int seed) {
  final random = Random(seed);
  final path = Path()
    ..moveTo(0, -5)
    ..lineTo(0, 5);
  for (var i = 0; i < 3; i++) {
    final y = -4.0 + random.nextInt(4) * 2.6;
    final side = random.nextBool() ? 1.0 : -1.0;
    path.moveTo(0, y);
    if (random.nextBool()) {
      path.quadraticBezierTo(side * 5, y - 1, side * 3.4, y + 3.4);
    } else {
      path.lineTo(side * 3.6, y - 2.2);
    }
  }
  return path;
}

/// Rises from 0 to 1 and back between [start] and [end], and is 0 elsewhere.
double swell(double t, double start, double end) {
  if (t <= start || t >= end) return 0;
  return sin((t - start) / (end - start) * pi);
}
