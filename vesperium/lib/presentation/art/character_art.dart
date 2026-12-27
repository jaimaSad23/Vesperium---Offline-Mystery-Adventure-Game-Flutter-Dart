import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';

/// The people of the library: half-length for conversations, and standing in
/// their rooms.

/// The half-length pictures are drawn on a canvas of this size.
const double bustWidth = 300;
const double bustHeight = 340;

/// Paints the half-length picture of the character called [id].
void paintBust(Canvas canvas, Size size, String id) {
  final scale = min(size.width / bustWidth, size.height / bustHeight);
  canvas.save();
  canvas.translate(
    (size.width - bustWidth * scale) / 2,
    size.height - bustHeight * scale,
  );
  canvas.scale(scale);
  switch (id) {
    case 'lisle':
      _halo(canvas, 0xFF8E63E8);
      _lisle(canvas);
    case 'nerys':
      _halo(canvas, 0xFFFFA24A);
      _nerys(canvas);
    case 'matthias':
      _halo(canvas, 0xFFFFE2A3);
      _matthias(canvas);
    default:
      canvas.drawPath(starPath(const Offset(150, 170), 40), solid(0xFFC9A45C));
  }
  canvas.restore();
}

void _halo(Canvas canvas, int colour) {
  const at = Offset(150, 140);
  canvas.drawCircle(at, 190, glow(at, 190, colour, 0.5));
}

/// Shoulders that begin at [slope] and reach [wide] from the middle.
Path _shoulders(double wide, double slope) => Path()
  ..moveTo(150 - wide, 340)
  ..quadraticBezierTo(150 - wide + 4, slope + 34, 150 - 62, slope + 12)
  ..quadraticBezierTo(150 - 34, slope, 150 - 27, slope - 26)
  ..lineTo(150 + 27, slope - 26)
  ..quadraticBezierTo(150 + 34, slope, 150 + 62, slope + 12)
  ..quadraticBezierTo(150 + wide - 4, slope + 34, 150 + wide, 340)
  ..close();

/// A head seen a little from the left, with light from the right.
Path _head(double wide, double top, double chin) => Path()
  ..moveTo(150 - wide, top + 48)
  ..quadraticBezierTo(150 - wide, top, 150, top)
  ..quadraticBezierTo(150 + wide, top, 150 + wide, top + 48)
  ..quadraticBezierTo(150 + wide, chin - 34, 150 + 22, chin - 6)
  ..quadraticBezierTo(150, chin + 5, 150 - 22, chin - 6)
  ..quadraticBezierTo(150 - wide, chin - 34, 150 - wide, top + 48)
  ..close();

/// Fills [shape], darkens its left side and lights its right edge.
void _form(Canvas canvas, Path shape, List<int> shades, int rim) {
  const whole = Rect.fromLTRB(20, 20, 280, 340);
  canvas.drawPath(shape, down(whole, shades));
  canvas.save();
  canvas.clipPath(shape);
  canvas.drawRect(whole, across(whole, [0xAA05070F, 0x4405070F, 0x0005070F]));
  canvas.drawPath(shape.shift(const Offset(-3, 1)), line(rim, 7));
  canvas.restore();
}

/// Eyes, brows, nose and mouth. [y] is the height of the eyes.
void _features(
  Canvas canvas, {
  required double y,
  required double spread,
  required int skin,
  required int brow,
  required int iris,
  required double lid,
  required double smile,
}) {
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    final x = 153 + side * spread;
    // The hollow of the eye, the eye, and a heavy lid.
    canvas.drawCircle(
      Offset(x, y),
      16,
      glow(Offset(x, y), 16, 0xFF2A1420, 0.5),
    );
    final eye = Path()
      ..moveTo(x - 10, y + 1)
      ..quadraticBezierTo(x, y - 7, x + 10, y + 1)
      ..quadraticBezierTo(x, y + 7, x - 10, y + 1)
      ..close();
    canvas.drawPath(eye, solid(0xFFF0E8DC));
    canvas.save();
    canvas.clipPath(eye);
    canvas.drawCircle(Offset(x + 1, y), 4.8, solid(iris));
    canvas.drawCircle(Offset(x + 1, y), 2.3, solid(0xFF0B0810));
    canvas.drawCircle(Offset(x + 2.8, y - 1.6), 1.2, solid(0xFFFFFFFF));
    canvas.drawRect(Rect.fromLTRB(x - 12, y - 8, x + 12, y - 4 + lid), solid(skin));
    canvas.restore();
    canvas.drawPath(
      Path()
        ..moveTo(x - 11, y + 1)
        ..quadraticBezierTo(x, y - 7 + lid, x + 11, y + 1),
      line(0xFF2A1A1C, 2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(x - 13, y - 11)
        ..quadraticBezierTo(x - side * 2, y - 18, x + 13, y - 12),
      line(brow, 4),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(151, y + 2)
      ..quadraticBezierTo(147, y + 20, 143, y + 30)
      ..quadraticBezierTo(150, y + 36, 158, y + 31),
    line(0x883A1C1C, 2.4),
  );
  canvas.drawLine(
    Offset(155, y + 6),
    Offset(156, y + 26),
    line(0x44FFF3D0, 3),
  );
  canvas.drawPath(
    Path()
      ..moveTo(137, y + 48 - smile)
      ..quadraticBezierTo(152, y + 48 + smile, 168, y + 47 - smile),
    line(0xCC5A2A2C, 2.6),
  );
}

void _lisle(Canvas canvas) {
  _form(
    canvas,
    _shoulders(112, 214),
    [0xFF3A3F68, 0xFF1C2040, 0xFF0D1024],
    0x99A9B4FF,
  );
  canvas.drawRect(
    const Rect.fromLTRB(126, 170, 174, 216),
    down(const Rect.fromLTRB(126, 170, 174, 216), [0xFF6E6478, 0xFFB0A4B0]),
  );
  // A white shirt, a high collar and a violet cravat.
  canvas.drawPath(
    Path()
      ..moveTo(118, 208)
      ..lineTo(150, 340)
      ..lineTo(182, 208)
      ..close(),
    solid(0xFFE8E4EE),
  );
  canvas.drawPath(
    Path()
      ..moveTo(136, 214)
      ..quadraticBezierTo(150, 206, 164, 214)
      ..lineTo(160, 236)
      ..lineTo(170, 296)
      ..lineTo(150, 318)
      ..lineTo(130, 296)
      ..lineTo(140, 236)
      ..close(),
    down(const Rect.fromLTRB(130, 206, 170, 318), [0xFF6B4CB4, 0xFF2C1D55]),
  );
  canvas.drawPath(starPath(const Offset(150, 234), 9), solid(0xFFF2D9A0));
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    // Lapels, then the points of the collar.
    canvas.drawPath(
      Path()
        ..moveTo(150 + side * 30, 200)
        ..lineTo(150 + side * 66, 232)
        ..lineTo(150 + side * 48, 256)
        ..lineTo(150 + side * 8, 340)
        ..lineTo(150 + side * 26, 226)
        ..close(),
      solid(i == 0 ? 0xFF10132A : 0xFF2A2F55),
    );
    canvas.drawPath(
      Path()
        ..moveTo(150 + side * 30, 186)
        ..lineTo(150 + side * 34, 216)
        ..lineTo(150 + side * 10, 222)
        ..lineTo(150 + side * 20, 192)
        ..close(),
      solid(i == 0 ? 0xFFB8B6C8 : 0xFFF6F4FA),
    );
  }
  _form(canvas, _head(46, 62, 196), [0xFFE2D8DC, 0xFFC4B4C0], 0xCCEAE6FF);
  _features(
    canvas,
    y: 126,
    spread: 20,
    skin: 0xFFCFC2CA,
    brow: 0xFF5A5670,
    iris: 0xFF6B5AB0,
    lid: 2.6,
    smile: 1,
  );
  // Hair combed flat and grey, with a part that never moves.
  canvas.drawPath(
    Path()
      ..moveTo(102, 128)
      ..quadraticBezierTo(92, 44, 150, 46)
      ..quadraticBezierTo(208, 44, 198, 128)
      ..quadraticBezierTo(194, 92, 176, 84)
      ..quadraticBezierTo(140, 86, 124, 74)
      ..quadraticBezierTo(108, 90, 102, 128)
      ..close(),
    across(const Rect.fromLTRB(96, 44, 204, 128), [
      0xFF2C2A42,
      0xFF77738F,
      0xFFC9C6DC,
    ]),
  );
  canvas.drawPath(
    Path()
      ..moveTo(124, 74)
      ..quadraticBezierTo(130, 58, 150, 50),
    line(0x992C2A42, 2),
  );
}

void _nerys(Canvas canvas) {
  _form(
    canvas,
    _shoulders(126, 218),
    [0xFF8A4B32, 0xFF5E2F28, 0xFF2A1518],
    0x99FFB870,
  );
  // A scarf, and a leather apron with a strap over each shoulder.
  canvas.drawPath(
    Path()
      ..moveTo(96, 340)
      ..lineTo(104, 262)
      ..quadraticBezierTo(150, 280, 196, 262)
      ..lineTo(204, 340)
      ..close(),
    down(const Rect.fromLTRB(96, 262, 204, 340), [0xFF9A6638, 0xFF5A3620]),
  );
  canvas.drawLine(const Offset(106, 266), const Offset(94, 226), line(0xFF7A4C2A, 11));
  canvas.drawLine(const Offset(194, 266), const Offset(206, 226), line(0xFFA8713E, 11));
  for (var i = 0; i < 9; i++) {
    canvas.drawLine(
      Offset(112.0 + i * 9, 276 + sin(i * pi / 8) * 5),
      Offset(116.0 + i * 9, 276 + sin(i * pi / 8) * 5),
      line(0xFFE6C079, 1.8),
    );
  }
  // Two bone folders and a brush in the bib.
  canvas.drawLine(const Offset(134, 312), const Offset(130, 286), line(0xFFF0E4C8, 6));
  canvas.drawLine(const Offset(148, 312), const Offset(148, 290), line(0xFFC9A45C, 5));
  canvas.drawRect(const Rect.fromLTRB(122, 304, 162, 340), solid(0xFF6E4527));
  canvas.drawPath(
    Path()
      ..moveTo(108, 206)
      ..quadraticBezierTo(150, 236, 192, 206)
      ..quadraticBezierTo(206, 226, 186, 242)
      ..quadraticBezierTo(150, 262, 112, 240)
      ..quadraticBezierTo(94, 224, 108, 206)
      ..close(),
    across(const Rect.fromLTRB(98, 206, 202, 256), [0xFF23404A, 0xFF4F8C8E]),
  );
  // The bun behind, then the head.
  canvas.drawCircle(const Offset(150, 46), 30, solid(0xFF77706E));
  canvas.drawCircle(
    const Offset(158, 40),
    24,
    glow(const Offset(158, 40), 24, 0xFFFFE9C8, 0.6),
  );
  canvas.drawLine(const Offset(116, 32), const Offset(186, 56), line(0xFFE6C079, 4));
  _form(canvas, _head(53, 64, 204), [0xFFE0AE8C, 0xFFB87E62], 0xCCFFD9A8);
  _features(
    canvas,
    y: 132,
    spread: 22,
    skin: 0xFFC98F70,
    brow: 0xFF6A5C58,
    iris: 0xFF4A6A58,
    lid: 1.2,
    smile: -1.4,
  );
  // Lines that laughing left.
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(153 + side * 20, 160)
        ..quadraticBezierTo(153 + side * 28, 172, 153 + side * 24, 186),
      line(0x66502A22, 2),
    );
    canvas.drawCircle(
      Offset(153 + side * 30, 160),
      16,
      glow(Offset(153 + side * 30, 160), 16, 0xFFD0604A, 0.34),
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(94, 140)
      ..quadraticBezierTo(84, 50, 150, 52)
      ..quadraticBezierTo(216, 50, 206, 140)
      ..quadraticBezierTo(202, 98, 162, 84)
      ..quadraticBezierTo(112, 92, 94, 140)
      ..close(),
    across(const Rect.fromLTRB(90, 50, 210, 140), [
      0xFF4A4446,
      0xFF99908C,
      0xFFE6DCD0,
    ]),
  );
  // One strand that will not be told.
  canvas.drawPath(
    Path()
      ..moveTo(186, 92)
      ..quadraticBezierTo(208, 118, 198, 156),
    line(0xFFD9CFC4, 2.4),
  );
}

void _matthias(Canvas canvas) {
  _form(
    canvas,
    _shoulders(116, 220),
    [0xFF6E7694, 0xFF464D6C, 0xFF22263E],
    0xAAFFE9C0,
  );
  canvas.drawPath(
    Path()
      ..moveTo(122, 214)
      ..lineTo(150, 300)
      ..lineTo(178, 214)
      ..close(),
    solid(0xFFEADFC8),
  );
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(150 + side * 28, 204)
        ..lineTo(150 + side * 70, 236)
        ..lineTo(150 + side * 4, 340)
        ..lineTo(150 + side * 2, 296)
        ..close(),
      solid(i == 0 ? 0xFF2C3150 : 0xFF5E6788),
    );
  }
  for (var i = 0; i < 2; i++) {
    canvas.drawCircle(Offset(158, 312.0 + i * 20), 4, solid(0xFFC9A45C));
  }
  _form(canvas, _head(47, 66, 196), [0xFFE6C4A8, 0xFFC29A80], 0xCCFFF0D0);
  // The beard, short and white.
  canvas.drawPath(
    Path()
      ..moveTo(104, 138)
      ..quadraticBezierTo(108, 168, 132, 160)
      ..quadraticBezierTo(152, 150, 174, 160)
      ..quadraticBezierTo(194, 168, 197, 138)
      ..quadraticBezierTo(204, 196, 172, 220)
      ..quadraticBezierTo(150, 234, 128, 220)
      ..quadraticBezierTo(98, 196, 104, 138)
      ..close(),
    across(const Rect.fromLTRB(100, 138, 202, 230), [
      0xFF8A8894,
      0xFFDAD6D6,
      0xFFFFFBF2,
    ]),
  );
  _features(
    canvas,
    y: 126,
    spread: 20,
    skin: 0xFFD2AC90,
    brow: 0xFFDAD6D6,
    iris: 0xFF4A6AA0,
    lid: 1.6,
    smile: 2.6,
  );
  // Round spectacles.
  for (var i = 0; i < 2; i++) {
    final at = Offset(i == 0 ? 133 : 173, 127);
    canvas.drawCircle(at, 16, line(0xFFD8B168, 2.4));
    canvas.drawCircle(at, 15, glow(at.translate(5, -6), 15, 0xFFFFFFFF, 0.3));
  }
  canvas.drawLine(const Offset(149, 125), const Offset(157, 125), line(0xFFD8B168, 2.4));
  canvas.drawPath(
    Path()
      ..moveTo(101, 126)
      ..quadraticBezierTo(92, 56, 140, 54)
      ..quadraticBezierTo(152, 46, 164, 54)
      ..quadraticBezierTo(210, 58, 199, 126)
      ..quadraticBezierTo(194, 96, 180, 90)
      ..quadraticBezierTo(150, 72, 120, 90)
      ..quadraticBezierTo(106, 98, 101, 126)
      ..close(),
    across(const Rect.fromLTRB(96, 48, 204, 126), [
      0xFF7E7C8A,
      0xFFCFCBCC,
      0xFFFFFBF2,
    ]),
  );
}

/// Someone standing on [base] in a room, about 270 tall. The body is a coat or
/// a skirt that hides behind the furniture.
void _standing(Canvas canvas, double x, double base, String id) {
  canvas.save();
  canvas.translate(x - 57, base - 282);
  canvas.scale(0.38);
  final isLisle = id == 'lisle';
  if (isLisle) {
    _lisle(canvas);
  } else {
    _nerys(canvas);
  }
  canvas.drawPath(
    Path()
      ..moveTo(30, 306)
      ..quadraticBezierTo(62, 540, 40, 742)
      ..lineTo(260, 742)
      ..quadraticBezierTo(238, 540, 270, 306)
      ..quadraticBezierTo(150, 340, 30, 306)
      ..close(),
    across(
      const Rect.fromLTRB(30, 306, 270, 742),
      isLisle
          ? [0xFF080A18, 0xFF181C38, 0xFF2E3460]
          : [0xFF1F1114, 0xFF4E2A24, 0xFF7E4A30],
    ),
  );
  if (!isLisle) {
    canvas.drawPath(
      Path()
        ..moveTo(94, 312)
        ..lineTo(84, 640)
        ..lineTo(216, 640)
        ..lineTo(206, 312)
        ..close(),
      down(const Rect.fromLTRB(84, 312, 216, 640), [0xFF7A4C2A, 0xFF8A5A32]),
    );
  }
  // Arms, with the hands folded in front.
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(150 + side * 98, 270)
        ..quadraticBezierTo(150 + side * 122, 400, 150 + side * 32, 436),
      line(
        isLisle
            ? (i == 0 ? 0xFF10132A : 0xFF30365E)
            : (i == 0 ? 0xFF4A2622 : 0xFF8A4B32),
        40,
      ),
    );
    canvas.drawCircle(
      Offset(150 + side * 14, 440),
      19,
      solid(isLisle ? 0xFFC4B4C0 : 0xFFC98F70),
    );
  }
  canvas.restore();
}

/// Mr. Lisle, behind the desks. Nothing is painted on the floor beneath him.
void paintStandingLisle(Canvas canvas, double x, double base) =>
    _standing(canvas, x, base, 'lisle');

/// Nerys, between the sewing frame and the stove.
void paintStandingNerys(Canvas canvas, double x, double base) {
  canvas.drawOval(
    Rect.fromCenter(center: Offset(x - 8, base), width: 130, height: 18),
    solid(0x88000000),
  );
  _standing(canvas, x, base, 'nerys');
}
