import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// Draws the item called [id], filling a square of any [size].
void paintItem(Canvas canvas, Size size, String id) {
  canvas.save();
  canvas.scale(size.width / 100, size.height / 100);
  const middle = Offset(50, 50);
  canvas.drawCircle(middle, 50, glow(middle, 50, 0xFFFFD890, 0.3));
  switch (id) {
    case 'invitation':
      _invitation(canvas);
    case 'matches':
      _matches(canvas);
    case 'blotting_sheet':
      _blottingSheet(canvas);
    case 'capsule':
      _capsule(canvas);
    case 'study_key':
      _key(canvas);
    case 'lantern':
      _lantern(canvas);
    case 'keepers_pen':
      _pen(canvas);
    default:
      canvas.drawPath(starPath(middle, 30), solid(0xFFC9A45C));
  }
  canvas.restore();
}

void _invitation(Canvas canvas) {
  sheet(canvas, const Rect.fromLTRB(24, 12, 76, 84), 4, -0.08);
  const wax = Offset(64, 74);
  canvas.drawCircle(wax, 11, solid(0xFF553A80));
  canvas.drawCircle(wax, 11, glow(const Offset(61, 71), 11, 0xFFB79CEB, 0.8));
  canvas.drawPath(starPath(wax, 7), solid(0xFFCDB4F2));
}

void _matches(Canvas canvas) {
  canvas.save();
  canvas.translate(50, 54);
  canvas.rotate(-0.16);
  // Three matches standing out of the open box.
  for (var i = 0; i < 3; i++) {
    final x = -14.0 + i * 13;
    canvas.drawLine(Offset(x, -8), Offset(x + 3, -36), line(0xFFE8D3A2, 3.4));
    canvas.drawCircle(Offset(x + 3, -37), 4, solid(0xFFB03A34));
  }
  const box = Rect.fromLTRB(-34, -14, 34, 26);
  canvas.drawRect(box.shift(const Offset(2, 4)), solid(0x66000000));
  canvas.drawRect(box, down(box, [0xFF3A5590, 0xFF1D2C54]));
  canvas.drawRect(const Rect.fromLTRB(-34, 16, 34, 26), solid(0xFF5A3A30));
  canvas.drawRect(box.deflate(4), line(0xFFC9A45C, 1.4));
  canvas.drawPath(starPath(const Offset(0, 1), 11), solid(0xFFF2D9A0));
  canvas.restore();
}

void _blottingSheet(Canvas canvas) {
  sheet(canvas, const Rect.fromLTRB(20, 24, 80, 78), 0, 0.07);
  canvas.save();
  canvas.translate(50, 51);
  canvas.rotate(0.07);
  // A name in reverse, leaning the wrong way.
  final ink = line(0xAA8A6238, 2.4);
  for (var i = 0; i < 6; i++) {
    final x = 20.0 - i * 8;
    canvas.drawPath(
      Path()
        ..moveTo(x, 5)
        ..quadraticBezierTo(x - 1, -9.0 - (i % 2) * 5, x - 5, -4)
        ..quadraticBezierTo(x - 7, 3, x - 8, 5),
      ink,
    );
  }
  canvas.drawLine(const Offset(24, 11), const Offset(-27, 10), ink);
  canvas.restore();
}

void _capsule(Canvas canvas) {
  canvas.save();
  canvas.translate(50, 50);
  canvas.rotate(-0.6);
  const tube = Rect.fromLTRB(-30, -13, 30, 13);
  canvas.drawRect(tube.shift(const Offset(2, 5)), solid(0x66000000));
  canvas.drawRect(tube, down(tube, [0xFFF2D08A, 0xFFB08D4E, 0xFF6E4A22]));
  for (var i = 0; i < 2; i++) {
    final x = i == 0 ? -38.0 : 28.0;
    final collar = Rect.fromLTWH(x, -16, 10, 32);
    canvas.drawRect(collar, down(collar, [0xFF7A3B4A, 0xFF3A1A26]));
  }
  const pane = Rect.fromLTRB(-16, -6, 16, 7);
  canvas.drawRect(pane, solid(0xFFF5ECD6));
  canvas.drawLine(const Offset(-12, -2), const Offset(11, -2), line(0xFF503A5C, 1.6));
  canvas.drawLine(const Offset(-12, 3), const Offset(5, 3), line(0xFF503A5C, 1.6));
  canvas.drawRect(pane, line(0xFF6E4A22, 1.6));
  canvas.restore();
}

void _key(Canvas canvas) {
  canvas.save();
  canvas.translate(50, 50);
  canvas.rotate(0.7);
  canvas.drawCircle(const Offset(-20, 0), 13, line(0xFF4A5068, 9));
  canvas.drawCircle(const Offset(-20, 0), 13, line(0xFFC9D2E6, 5));
  canvas.drawLine(const Offset(-7, 0), const Offset(36, 0), line(0xFF4A5068, 9));
  canvas.drawLine(const Offset(-7, 0), const Offset(36, 0), line(0xFFC9D2E6, 5));
  for (var i = 0; i < 2; i++) {
    final x = 24.0 + i * 10;
    canvas.drawLine(Offset(x, 0), Offset(x, 11), line(0xFFC9D2E6, 5));
  }
  // A scrap of binder's thread.
  canvas.drawPath(
    Path()
      ..moveTo(-33, 2)
      ..quadraticBezierTo(-46, 14, -36, 24)
      ..quadraticBezierTo(-28, 30, -34, 38),
    line(0xFFA8324A, 2.4),
  );
  canvas.restore();
}

void _lantern(Canvas canvas) {
  canvas.drawArc(
    const Rect.fromLTRB(34, 6, 66, 42),
    3.3,
    2.8,
    false,
    line(0xFFC9A45C, 3),
  );
  const flame = Offset(50, 56);
  canvas.drawCircle(flame, 40, glow(flame, 40, 0xFFFFC870, 0.8));
  const cage = Rect.fromLTRB(33, 32, 67, 76);
  canvas.drawRect(cage, down(cage, [0xFFFFE9B0, 0xFFFFB95E]));
  canvas.drawPath(starPath(flame, 13), solid(0xFFFFFBF0));
  for (var i = 0; i < 3; i++) {
    canvas.drawLine(Offset(33.0 + i * 17, 32), Offset(33.0 + i * 17, 76), line(0xFF3A2A1C, 3));
  }
  canvas.drawPath(
    Path()
      ..moveTo(28, 34)
      ..lineTo(50, 20)
      ..lineTo(72, 34)
      ..close(),
    solid(0xFF8A6838),
  );
  canvas.drawRect(const Rect.fromLTRB(28, 75, 72, 84), solid(0xFF8A6838));
}

void _pen(Canvas canvas) {
  canvas.save();
  canvas.translate(50, 50);
  canvas.rotate(-0.8);
  const barrel = Rect.fromLTRB(-12, -4.5, 40, 4.5);
  canvas.drawRect(barrel.shift(const Offset(2, 4)), solid(0x66000000));
  canvas.drawRect(barrel, down(barrel, [0xFF8E63E8, 0xFF4A2F78, 0xFF221540]));
  canvas.drawRect(const Rect.fromLTRB(-16, -5.5, -8, 5.5), solid(0xFFD8B168));
  canvas.drawPath(
    Path()
      ..moveTo(-16, -5)
      ..quadraticBezierTo(-30, -6, -42, 0)
      ..quadraticBezierTo(-30, 6, -16, 5)
      ..close(),
    solid(0xFFF2D08A),
  );
  canvas.drawLine(const Offset(-40, 0), const Offset(-22, 0), line(0xFF3A2A1C, 1.4));
  canvas.drawCircle(const Offset(-21, 0), 1.8, solid(0xFF3A2A1C));
  canvas.restore();
}
