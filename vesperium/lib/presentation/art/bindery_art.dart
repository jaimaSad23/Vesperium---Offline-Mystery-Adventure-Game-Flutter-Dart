import 'dart:ui';

import 'package:vesperium/presentation/art/character_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The Bindery: warm, cluttered, and the only room that feels lived in.
void paintBindery(Canvas canvas) {
  wallpaper(canvas, [0xFF24140F, 0xFF4A2C1E, 0xFF33201A], 0x12FFC870);
  _beams(canvas);
  floorboards(canvas, 700, [0xFF5A3825, 0xFF24161A, 0xFF0E090D]);
  _stove(canvas);
  _dryingSheets(canvas);

  singleDoor(
    canvas,
    const Rect.fromLTRB(214, 362, 336, 700),
    [0xFF2A1A1C, 0xFF6E4529, 0xFF2A1A1C],
    0xFFFFC870,
  );
  _inkChart(canvas);
  _toolRack(canvas);
  _foldedSheet(canvas);
  _cups(canvas);

  table(canvas, const Rect.fromLTRB(660, 614, 1360, 660), 96);
  _bottles(canvas);
  _sortingMat(canvas);
  _sewingFrame(canvas);
  paintStandingNerys(canvas, 1458, 712);
  tableLamp(canvas, 1120, 612, 0.72, true);

  shine(canvas, const Offset(1120, 550), 420, 0xFFFFB95E, 0.56);
  shine(canvas, const Offset(1660, 600), 430, 0xFFFF7A2C, 0.56);
  gloom(canvas, const Offset(1050, 460), 0.84);
}

void _beams(Canvas canvas) {
  const beam = Rect.fromLTRB(0, 74, 2000, 122);
  canvas.drawRect(beam, down(beam, [0xFF6B4629, 0xFF24161A]));
  for (var i = 0; i < 6; i++) {
    final x = 130.0 + i * 350;
    final post = Rect.fromLTRB(x, 0, x + 40, 700);
    canvas.drawRect(post, across(post, [0xFF24161A, 0xFF5E3B26, 0xFF24161A]));
  }
}

void _dryingSheets(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(360, 122)
      ..quadraticBezierTo(1000, 176, 1660, 122),
    line(0xFFB9A27A, 2),
  );
  for (var i = 0; i < 9; i++) {
    final x = 420.0 + i * 132;
    sheet(canvas, Rect.fromLTWH(x, 134, 48, 48), 3, (i % 3 - 1) * 0.07);
  }
}

void _stove(Canvas canvas) {
  const pipe = Rect.fromLTRB(1642, 0, 1682, 420);
  canvas.drawRect(pipe, across(pipe, [0xFF0F0D12, 0xFF3A3640, 0xFF0F0D12]));
  const body = Rect.fromLTRB(1556, 410, 1768, 700);
  canvas.drawOval(const Rect.fromLTRB(1530, 686, 1794, 730), solid(0x88000000));
  canvas.drawRect(body, across(body, [0xFF15131A, 0xFF44404C, 0xFF15131A]));
  canvas.drawRect(const Rect.fromLTRB(1540, 400, 1784, 418), solid(0xFF2A2730));
  const mouth = Rect.fromLTRB(1592, 510, 1732, 640);
  canvas.drawRect(mouth, down(mouth, [0xFF7A1F0C, 0xFFFF8A2C, 0xFFFFE08A]));
  for (var i = 0; i < 5; i++) {
    final x = 1606.0 + i * 28;
    canvas.drawPath(
      Path()
        ..moveTo(x - 12, 640)
        ..quadraticBezierTo(x - 16, 590, x + 2, 548.0 + (i % 2) * 22)
        ..quadraticBezierTo(x + 20, 594, x + 14, 640)
        ..close(),
      solid(0xCCFFE9A0),
    );
    canvas.drawLine(Offset(x, 510), Offset(x, 640), line(0xFF15131A, 6));
  }
  canvas.drawRect(mouth, line(0xFF0F0D12, 8));
  // A kettle, just off the boil.
  canvas.drawOval(const Rect.fromLTRB(1690, 348, 1764, 404), solid(0xFF2B3E6E));
  canvas.drawArc(
    const Rect.fromLTRB(1700, 318, 1754, 380),
    3.14,
    3.14,
    false,
    line(0xFF8A6838, 5),
  );
}

void _inkChart(Canvas canvas) {
  const area = Rect.fromLTRB(424, 202, 590, 428);
  canvas.drawRect(area.inflate(8), solid(0xFF33211C));
  sheet(canvas, area, 0, 0);
  const stains = [
    0x99A98A5A, 0xCC3A2A20, 0xCC3A2A20, //
    0xCC16141C, 0xCC16141C, 0x7716141C,
    0xCCA03048, 0xCC301848, 0x77602848,
  ];
  for (var i = 0; i < 9; i++) {
    final at = Offset(470.0 + (i % 3) * 42, 250.0 + (i ~/ 3) * 44);
    canvas.drawCircle(at, 13, solid(stains[i]));
  }
  for (var i = 0; i < 4; i++) {
    final y = 272.0 + i * 44;
    canvas.drawLine(Offset(438, y), Offset(576, y), line(0x66503A3C, 1.6));
  }
}

void _toolRack(Canvas canvas) {
  const board = Rect.fromLTRB(692, 214, 1002, 234);
  canvas.drawRect(board, down(board, [0xFF8A5C36, 0xFF33201D]));
  for (var i = 0; i < 13; i++) {
    final x = 710.0 + i * 23;
    final long = 66.0 + (i * 7 % 4) * 9;
    canvas.drawLine(Offset(x, 232), Offset(x, 232 + long * 0.55), line(0xFF6B3F28, 9));
    canvas.drawLine(
      Offset(x, 232 + long * 0.55),
      Offset(x, 232 + long),
      line(i == 8 ? 0xFFFFE2A3 : 0xFFC9A45C, 6),
    );
  }
}

void _foldedSheet(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(1092, 224)
      ..lineTo(1148, 214)
      ..lineTo(1148, 340)
      ..lineTo(1092, 350)
      ..close(),
    solid(0xFFD9C69C),
  );
  canvas.drawPath(
    Path()
      ..moveTo(1148, 214)
      ..lineTo(1204, 224)
      ..lineTo(1204, 350)
      ..lineTo(1148, 340)
      ..close(),
    solid(0xFFF3E9D0),
  );
  canvas.drawCircle(const Offset(1148, 218), 5, solid(0xFFB04048));
}

void _cups(Canvas canvas) {
  const rail = Rect.fromLTRB(1284, 226, 1500, 244);
  canvas.drawRect(rail, down(rail, [0xFF8A5C36, 0xFF33201D]));
  for (var i = 0; i < 6; i++) {
    final x = 1304.0 + i * 35;
    canvas.drawLine(Offset(x, 244), Offset(x, 262), line(0xFFC9A45C, 3));
    if (i == 2 || i == 5) continue;
    final cup = Rect.fromLTRB(x - 14, 268, x + 14, 302);
    canvas.drawCircle(Offset(x, 266), 8, line(0xFF4A78C0, 4));
    canvas.drawRect(cup, across(cup, [0xFF2B4A8A, 0xFF7AA8E8, 0xFF2B4A8A]));
  }
}

void _bottles(Canvas canvas) {
  const inks = [0xFF6A2440, 0xFF8F86B0, 0xFF3A2A20, 0xFF16141C];
  for (var i = 0; i < 4; i++) {
    final x = 706.0 + i * 34;
    final glass = Rect.fromLTRB(x, 552, x + 26, 608);
    canvas.drawRect(Rect.fromLTRB(x + 8, 532, x + 18, 554), solid(0x99C9D2FF));
    canvas.drawRect(glass, solid(0x55C9D2FF));
    canvas.drawRect(Rect.fromLTRB(x + 2, 570, x + 24, 606), solid(inks[i]));
    canvas.drawRect(Rect.fromLTRB(x + 3, 556, x + 6, 600), solid(0x88FFFFFF));
    canvas.drawRect(Rect.fromLTRB(x + 6, 524, x + 20, 534), solid(0xFF8A5C36));
  }
  canvas.drawRect(const Rect.fromLTRB(846, 594, 886, 608), solid(0xFFEFE8DC));
}

void _sortingMat(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(946, 608)
      ..lineTo(1094, 608)
      ..lineTo(1080, 580)
      ..lineTo(960, 580)
      ..close(),
    solid(0xFF2F5A4C),
  );
  canvas.drawPath(
    Path()
      ..moveTo(960, 604)
      ..lineTo(1080, 604)
      ..lineTo(1070, 585)
      ..lineTo(970, 585)
      ..close(),
    line(0x88E6D7B2, 1.6),
  );
}

void _sewingFrame(Canvas canvas) {
  for (var i = 0; i < 2; i++) {
    final x = 1172.0 + i * 146;
    canvas.drawLine(Offset(x, 456), Offset(x, 610), line(0xFF9A6B3E, 11));
  }
  canvas.drawLine(const Offset(1160, 462), const Offset(1330, 462), line(0xFFB98050, 12));
  for (var i = 0; i < 4; i++) {
    final x = 1206.0 + i * 26;
    canvas.drawLine(Offset(x, 466), Offset(x, 606), line(0xFFE6D7B2, 2.4));
  }
  const spine = Rect.fromLTRB(1192, 500, 1298, 606);
  book(canvas, spine, 0xFF5B2F30);
  // The pattern of stitches.
  const points = [
    Offset(1222, 520),
    Offset(1268, 520),
    Offset(1284, 552),
    Offset(1268, 586),
    Offset(1222, 586),
    Offset(1206, 552),
  ];
  const order = [0, 1, 2, 3, 4, 5, 0, 2, 4, 1];
  for (var i = 0; i < 9; i++) {
    canvas.drawLine(points[order[i]], points[order[i + 1]], line(0xFFF2D9A0, 2.2));
  }
}
