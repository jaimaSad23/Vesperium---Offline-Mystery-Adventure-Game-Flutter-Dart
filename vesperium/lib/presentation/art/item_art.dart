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
