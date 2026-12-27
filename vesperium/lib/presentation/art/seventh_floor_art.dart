import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The Seventh Floor: a low quiet room, one shelf, and a gap.
void paintSeventhFloor(Canvas canvas) {
  wallpaper(canvas, [0xFF080512, 0xFF22163F, 0xFF150E2A], 0x22B48CFF);
  _ceiling(canvas);
  floorboards(canvas, 740, [0xFF2A1D3A, 0xFF140E20, 0xFF07050C]);
  _doorway(canvas);
  _shelf(canvas);
  _keepersBook(canvas);
  lectern(canvas, 1000, 520, 230);
  _yourBook(canvas);

  shine(canvas, const Offset(1000, 310), 460, 0xFF9A6CFF, 0.6);
  shine(canvas, const Offset(550, 540), 260, 0xFFFFF0CC, 0.42);
  shine(canvas, const Offset(1450, 560), 220, 0xFF8E63E8, 0.5);
  gloom(canvas, const Offset(1000, 430), 0.92);
}

void _ceiling(Canvas canvas) {
  for (var i = 0; i < 9; i++) {
    final x = 1000 + (i - 4) * 150.0;
    final far = 1000 + (i - 4) * 290.0;
    canvas.drawPath(
      Path()
        ..moveTo(far - 26, 0)
        ..lineTo(far + 26, 0)
        ..lineTo(x + 13, 122)
        ..lineTo(x - 13, 122)
        ..close(),
      solid(0xFF1D1230),
    );
  }
  const beam = Rect.fromLTRB(0, 118, 2000, 142);
  canvas.drawRect(beam, down(beam, [0xFF4A3470, 0xFF150E22]));
}

/// The way out is a stair going up, which is how you came down.
void _doorway(Canvas canvas) {
  const area = Rect.fromLTRB(218, 344, 366, 740);
  canvas.drawRect(area.inflate(12), solid(0xFF33254F));
  canvas.drawRect(area, down(area, [0xFFFFC870, 0xFF6B4629, 0xFF1D1317]));
  for (var i = 0; i < 9; i++) {
    final top = 716.0 - i * 40;
    final inset = i * 5.0;
    final step = Rect.fromLTRB(218 + inset, top, 366 - inset, top + 24);
    canvas.drawRect(step, down(step, [0xFF8A5C36, 0xFF2A1A1C]));
  }
}

void _shelf(Canvas canvas) {
  const board = Rect.fromLTRB(560, 372, 1440, 392);
  canvas.drawRect(board, down(board, [0xFFB98050, 0xFF3A251E]));
  canvas.drawRect(const Rect.fromLTRB(560, 372, 1440, 375), solid(0xFFFFE2A3));
  for (var i = 0; i < 2; i++) {
    final x = 640.0 + i * 700;
    canvas.drawPath(
      Path()
        ..moveTo(x, 392)
        ..lineTo(x + 20, 392)
        ..lineTo(x + 20, 440)
        ..quadraticBezierTo(x + 4, 420, x, 392)
        ..close(),
      solid(0xFF7A5232),
    );
  }
  // Three books on each side, leaning toward the gap.
  const shades = [0xFF5B2F30, 0xFF2B3E6E, 0xFF4A3A20, 0xFF23403F, 0xFF55342A, 0xFF372B5C];
  for (var i = 0; i < 6; i++) {
    final before = i < 3;
    final foot = before ? 800.0 + i * 52 : 1096.0 + (i - 3) * 52;
    canvas.save();
    canvas.translate(foot, 372);
    canvas.rotate(before ? 0.2 : -0.2);
    book(
      canvas,
      Rect.fromLTRB(-19, -146.0 + (i % 3) * 12, 19, 0),
      shades[i],
    );
    canvas.restore();
  }
}

void _keepersBook(Canvas canvas) {
  table(canvas, const Rect.fromLTRB(466, 596, 634, 622), 100);
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    const leaf = Rect.fromLTRB(470, 550, 630, 598);
    canvas.drawPath(
      Path()
        ..moveTo(550, 596)
        ..lineTo(550, 568)
        ..quadraticBezierTo(550 + side * 36, 546, 550 + side * 72, 562)
        ..lineTo(550 + side * 80, 592)
        ..quadraticBezierTo(550 + side * 38, 578, 550, 596)
        ..close(),
      down(leaf, [0xFFFFFFFF, 0xFFD9CFE6]),
    );
  }
  // What is left of the writing, and what has gone.
  for (var i = 0; i < 4; i++) {
    canvas.drawLine(
      Offset(490, 566.0 + i * 6),
      Offset(536.0 - i * 10, 570.0 + i * 6),
      line(0x99503A5C, 1.8),
    );
  }
  for (var i = 0; i < 9; i++) {
    canvas.save();
    canvas.translate(570 + (i * 37 % 60) * 1.0, 536 - i * 7.0);
    canvas.scale(1.3);
    canvas.drawPath(glyphPath(i * 31 + 5), line(0x88F2D9A0, 1.2));
    canvas.restore();
  }
}

void _yourBook(Canvas canvas) {
  table(canvas, const Rect.fromLTRB(1366, 616, 1534, 642), 84);
  const cover = Rect.fromLTRB(1408, 494, 1492, 614);
  book(canvas, cover, 0xFF4B3B78);
  canvas.drawRect(const Rect.fromLTRB(1408, 552, 1492, 561), solid(0xFF7A2F45));
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(1450, 556)
        ..quadraticBezierTo(1450 + side * 20, 534, 1450 + side * 25, 554)
        ..quadraticBezierTo(1450 + side * 18, 566, 1450, 556)
        ..close(),
      solid(0xFF9A4058),
    );
  }
  canvas.drawPath(starPath(const Offset(1450, 524), 10), solid(0xFFE6CF9A));
}
