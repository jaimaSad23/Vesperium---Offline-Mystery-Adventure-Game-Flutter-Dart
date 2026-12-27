import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The Keeper's Study: orderly, and abandoned in the middle of an evening.
void paintStudy(Canvas canvas) {
  wallpaper(canvas, [0xFF12101F, 0xFF2C2340, 0xFF1F1930], 0x18B48CFF);
  panelling(canvas, 560, 700);
  floorboards(canvas, 700, [0xFF3A2620, 0xFF1A1116, 0xFF0A070C]);
  _rug(canvas);

  singleDoor(
    canvas,
    const Rect.fromLTRB(216, 332, 346, 700),
    [0xFF2A1A1C, 0xFF5E3B26, 0xFF2A1A1C],
    0xFF8C9BE0,
  );
  _brokenPlate(canvas);
  _sketch(canvas);
  _evidenceBoard(canvas);
  shelves(canvas, const Rect.fromLTRB(1250, 130, 1560, 370), 80, 83);
  _landingDoor(canvas);
  _teaTable(canvas);
  _writingDesk(canvas);
  _ferry(canvas);

  shine(canvas, const Offset(1130, 480), 430, 0xFFFFB05A, 0.6);
  shine(canvas, const Offset(1718, 500), 330, 0xFF8E63E8, 0.42);
  gloom(canvas, const Offset(1000, 440), 0.9);
}

void _rug(Canvas canvas) {
  const rug = Rect.fromLTRB(540, 740, 1460, 890);
  canvas.drawOval(rug, down(rug, [0xFF3C2A63, 0xFF1F1438]));
  canvas.drawOval(rug.deflate(14), line(0xAAC9A45C, 3));
  canvas.drawOval(rug.deflate(34), line(0x66C9A45C, 2));
  canvas.save();
  canvas.translate(1000, 815);
  canvas.scale(1, 0.24);
  canvas.drawPath(starPath(Offset.zero, 190), solid(0x99C9A45C));
  canvas.restore();
}

void _brokenPlate(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(384, 402)
      ..lineTo(452, 402)
      ..lineTo(444, 414)
      ..lineTo(456, 424)
      ..lineTo(446, 434)
      ..lineTo(454, 446)
      ..lineTo(384, 446)
      ..close(),
    down(const Rect.fromLTRB(384, 402, 456, 446), [0xFFFFE2A3, 0xFF9A7636]),
  );
  for (var i = 0; i < 4; i++) {
    canvas.drawLine(
      Offset(396.0 + i * 13, 416),
      Offset(396.0 + i * 13, 432),
      line(0xFF4A3218, 4),
    );
  }
}

void _sketch(Canvas canvas) {
  const area = Rect.fromLTRB(522, 224, 652, 404);
  sheet(canvas, area, 0, -0.03);
  for (var i = 0; i < 6; i++) {
    final y = 246.0 + i * 25;
    final x = 546.0 + (i % 2) * 46;
    canvas.drawRect(Rect.fromLTRB(x, y, x + 36, y + 9), line(0xFF503A5C, 2.4));
    canvas.drawPath(
      Path()
        ..moveTo(x + 36, y + 5)
        ..quadraticBezierTo(x + 62, y + 24, x + 10 + (i % 3) * 12, y + 26),
      line(0xAA7A2F50, 1.8),
    );
  }
  canvas.drawCircle(const Offset(587, 228), 5, solid(0xFFB04048));
}

void _evidenceBoard(Canvas canvas) {
  const board = Rect.fromLTRB(772, 162, 1178, 388);
  canvas.drawRect(board.inflate(10), solid(0xFF5A3D29));
  canvas.drawRect(board, down(board, [0xFF8A6440, 0xFF5E4230]));
  const pins = [
    Offset(822, 206),
    Offset(940, 192),
    Offset(1112, 208),
    Offset(830, 326),
    Offset(1008, 346),
    Offset(1126, 322),
  ];
  const middle = Offset(975, 268);
  for (var i = 0; i < 6; i++) {
    final pin = pins[i];
    final note = Rect.fromCenter(
      center: pin.translate(0, 16),
      width: 64,
      height: 46,
    );
    sheet(canvas, note, 3, (i % 3 - 1) * 0.09);
    canvas.drawLine(pin, middle, line(0xFFB03848, 2.4));
    canvas.drawCircle(pin, 5, solid(0xFFD85060));
  }
  canvas.drawCircle(middle, 6, solid(0xFFD85060));
}

void _landingDoor(Canvas canvas) {
  const area = Rect.fromLTRB(1652, 314, 1784, 700);
  singleDoor(canvas, area, [0xFF1D1420, 0xFF3B2832, 0xFF120D16], 0xFFC9A8FF);
  for (var i = 0; i < 7; i++) {
    canvas.drawPath(
      starPath(Offset(1664.0 + i * 18, 288), i == 6 ? 9 : 6),
      solid(i == 6 ? 0xFFE3CCFF : 0xFFB08D4E),
    );
  }
}

void _teaTable(Canvas canvas) {
  canvas.drawLine(const Offset(635, 652), const Offset(635, 756), line(0xFF5A3825, 14));
  canvas.drawOval(const Rect.fromLTRB(590, 744, 680, 768), solid(0xFF33201D));
  const top = Rect.fromLTRB(552, 634, 718, 664);
  canvas.drawOval(top, down(top, [0xFFA97241, 0xFF442B20]));
  for (var i = 0; i < 2; i++) {
    final x = 602.0 + i * 66;
    canvas.drawOval(Rect.fromLTRB(x - 26, 636, x + 26, 650), solid(0xFF24427A));
    final cup = Rect.fromLTRB(x - 15, 604, x + 15, 642);
    canvas.drawCircle(Offset(x + 16, 620), 8, line(0xFF4A78C0, 4));
    canvas.drawRect(cup, across(cup, [0xFF2B4A8A, 0xFF7AA8E8, 0xFF2B4A8A]));
    canvas.drawOval(
      Rect.fromLTRB(x - 15, 598, x + 15, 610),
      solid(i == 0 ? 0xFFDCE8FA : 0xFF5A3420),
    );
  }
}

void _writingDesk(Canvas canvas) {
  table(canvas, const Rect.fromLTRB(810, 582, 1196, 640), 90);
  for (var i = 0; i < 5; i++) {
    sheet(
      canvas,
      Rect.fromLTWH(856.0 + i * 38, 514.0 + (i % 2) * 7, 50, 58),
      5 - i ~/ 2,
      (i - 2) * 0.07,
    );
  }
  tableLamp(canvas, 1130, 580, 0.86, true);
}

void _ferry(Canvas canvas) {
  table(canvas, const Rect.fromLTRB(1272, 610, 1524, 640), 88);
  const glass = Rect.fromLTRB(1282, 428, 1514, 606);
  canvas.drawRect(glass, solid(0x1FC9D2FF));
  const hull = Rect.fromLTRB(1300, 540, 1496, 590);
  canvas.drawPath(
    Path()
      ..moveTo(1296, 542)
      ..lineTo(1502, 536)
      ..quadraticBezierTo(1494, 580, 1466, 590)
      ..lineTo(1326, 590)
      ..quadraticBezierTo(1304, 576, 1296, 542)
      ..close(),
    down(hull, [0xFF2B3E6E, 0xFF10182E]),
  );
  canvas.drawLine(const Offset(1300, 548), const Offset(1498, 543), line(0xFFC9A45C, 3));
  canvas.drawRect(const Rect.fromLTRB(1352, 504, 1446, 540), solid(0xFFE6D7B2));
  canvas.drawRect(const Rect.fromLTRB(1386, 462, 1408, 506), solid(0xFF7A2F30));
  for (var i = 0; i < 7; i++) {
    final x = 1318.0 + i * 26;
    canvas.drawRect(
      Rect.fromLTRB(x, 526, x + 12, 540),
      solid(i == 4 ? 0xFFB48CFF : 0xFF9A6B3E),
    );
  }
  canvas.drawRect(glass, line(0xAAE6ECFF, 3));
  canvas.drawPath(
    Path()
      ..moveTo(1286, 432)
      ..lineTo(1350, 432)
      ..lineTo(1286, 540)
      ..close(),
    solid(0x26FFFFFF),
  );
}
