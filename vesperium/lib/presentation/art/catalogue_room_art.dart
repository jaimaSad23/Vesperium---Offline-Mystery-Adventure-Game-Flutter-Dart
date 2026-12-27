import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The Catalogue Room: a canyon of brass-fronted drawers.
void paintCatalogueRoom(Canvas canvas) {
  wallpaper(canvas, [0xFF0B1512, 0xFF1D2A2A, 0xFF141B24], 0x148FD0B8);
  _drawers(canvas, const Rect.fromLTRB(-40, 60, 180, 690), 4, 14);
  _drawers(canvas, const Rect.fromLTRB(1820, 60, 2040, 690), 4, 14);
  floorboards(canvas, 690, [0xFF33241F, 0xFF150E13, 0xFF08060B]);
  _tubes(canvas);

  singleDoor(
    canvas,
    const Rect.fromLTRB(214, 362, 336, 690),
    [0xFF2A1A1C, 0xFF5E3B26, 0xFF2A1A1C],
    0xFF8C9BE0,
  );
  singleDoor(
    canvas,
    const Rect.fromLTRB(1672, 362, 1790, 690),
    [0xFF2A1A1C, 0xFF6E4529, 0xFF2A1A1C],
    0xFFFF9A3C,
  );
  _cabinet(canvas);
  _tally(canvas);
  _filingPlate(canvas);
  _valveBoard(canvas);
  _tubeLog(canvas);

  tableLamp(canvas, 760, 180, 0.7, true);
  tableLamp(canvas, 1220, 180, 0.7, true);
  shine(canvas, const Offset(760, 120), 360, 0xFFFFB95E, 0.5);
  shine(canvas, const Offset(1220, 120), 360, 0xFFFFB95E, 0.5);
  shine(canvas, const Offset(990, 430), 420, 0xFFE8A050, 0.2);
  shine(canvas, const Offset(1731, 660), 220, 0xFFFF8A3C, 0.26);
  gloom(canvas, const Offset(1000, 420), 0.9);
}

void _drawers(Canvas canvas, Rect area, int columns, int rows) {
  canvas.drawRect(area, down(area, [0xFF3A251E, 0xFF1B1115]));
  final width = area.width / columns;
  final height = area.height / rows;
  for (var row = 0; row < rows; row++) {
    for (var column = 0; column < columns; column++) {
      final drawer = Rect.fromLTWH(
        area.left + column * width + 3,
        area.top + row * height + 3,
        width - 6,
        height - 6,
      );
      canvas.drawRect(drawer, down(drawer, [0xFF7A4E2E, 0xFF44291F]));
      final label = Rect.fromCenter(
        center: drawer.center.translate(0, -height * 0.1),
        width: width * 0.46,
        height: height * 0.28,
      );
      canvas.drawRect(label.inflate(2), solid(0xFFB08D4E));
      canvas.drawRect(label, solid(0xFFE6D7B2));
      canvas.drawCircle(
        drawer.center.translate(0, height * 0.24),
        2.8,
        solid(0xFFE6C079),
      );
    }
  }
}

void _cabinet(Canvas canvas) {
  const area = Rect.fromLTRB(650, 186, 1330, 690);
  canvas.drawRect(area.inflate(14), solid(0xFF24171A));
  _drawers(canvas, const Rect.fromLTRB(650, 186, 1330, 430), 10, 6);
  _drawers(canvas, const Rect.fromLTRB(650, 520, 1330, 690), 10, 4);
  // The locking plate with its three dials.
  const plate = Rect.fromLTRB(650, 432, 1330, 518);
  canvas.drawRect(plate, down(plate, [0xFFC9A45C, 0xFF7A5528]));
  canvas.drawRect(plate.deflate(6), line(0xFF4A3218, 2));
  for (var i = 0; i < 3; i++) {
    final at = Offset(890.0 + i * 100, 475);
    canvas.drawCircle(at, 32, solid(0xFF3A2A1C));
    canvas.drawCircle(at, 27, solid(0xFFEFE2C2));
    canvas.drawCircle(at, 9, solid(0xFF7A5528));
    canvas.drawLine(at, at.translate(0, -22), line(0xFF2A1C1B, 4));
  }
  canvas.drawPath(starPath(const Offset(740, 475), 22), solid(0xFF4A3218));
  canvas.drawPath(starPath(const Offset(1240, 475), 22), solid(0xFF4A3218));
  canvas.drawRect(
    const Rect.fromLTRB(632, 168, 1348, 188),
    solid(0xFF8A5C36),
  );
}

void _tally(Canvas canvas) {
  const board = Rect.fromLTRB(420, 224, 560, 394);
  canvas.drawRect(board.inflate(9), solid(0xFF5A3D29));
  canvas.drawRect(board, solid(0xFF16201F));
  for (var row = 0; row < 3; row++) {
    for (var i = 0; i < 5; i++) {
      final x = 440.0 + i * 13;
      final y = 252.0 + row * 44;
      canvas.drawLine(Offset(x, y), Offset(x + 2, y + 26), line(0xCCE8EEE8, 3));
    }
  }
  canvas.drawOval(const Rect.fromLTRB(512, 332, 552, 376), solid(0x30E8EEE8));
}

void _filingPlate(Canvas canvas) {
  const plate = Rect.fromLTRB(412, 478, 566, 560);
  canvas.drawRect(plate, down(plate, [0xFFD8B168, 0xFF8A6030]));
  canvas.drawRect(plate.deflate(6), line(0xFF5A3F1E, 2));
  for (var i = 0; i < 3; i++) {
    canvas.drawLine(
      Offset(434, 502.0 + i * 17),
      Offset(544, 502.0 + i * 17),
      line(0xFF4A3218, 3),
    );
    sheet(
      canvas,
      Rect.fromLTWH(418.0 + i * 50, 584, 44, 60),
      3,
      (i - 1) * 0.06,
    );
  }
}

void _tubes(Canvas canvas) {
  for (var i = 0; i < 4; i++) {
    final y = 34.0 + i * 24;
    final pipe = Rect.fromLTRB(0, y - 8, 2000, y + 8);
    canvas.drawRect(pipe, down(pipe, [0xFF6E5228, 0xFFE6C079, 0xFF5A3F1E]));
    final turn = 1452.0 + i * 46;
    final fall = Rect.fromLTRB(turn - 8, y, turn + 8, 230);
    canvas.drawRect(fall, across(fall, [0xFF6E5228, 0xFFE6C079, 0xFF5A3F1E]));
    for (var x = 160.0; x < 2000; x += 300) {
      canvas.drawRect(Rect.fromLTWH(x + i * 40, y - 11, 14, 22), solid(0xFF8A6838));
    }
  }
}

void _valveBoard(Canvas canvas) {
  const board = Rect.fromLTRB(1424, 226, 1620, 486);
  canvas.drawRect(board, down(board, [0xFF2F4A44, 0xFF17262A]));
  canvas.drawRect(board, line(0xFFB08D4E, 5));
  const xs = [1522.0, 1470.0, 1574.0, 1470.0, 1574.0];
  const ys = [270.0, 336.0, 336.0, 410.0, 410.0];
  const links = [0, 1, 0, 2, 1, 3, 2, 1, 2, 4, 3, 4];
  for (var i = 0; i < 6; i++) {
    final from = links[i * 2];
    final to = links[i * 2 + 1];
    canvas.drawLine(
      Offset(xs[from], ys[from]),
      Offset(xs[to], ys[to]),
      line(0xFFE6D7B2, 4),
    );
  }
  for (var i = 0; i < 5; i++) {
    final at = Offset(xs[i], ys[i]);
    canvas.drawCircle(at, 17, solid(0xFFD8B168));
    canvas.drawCircle(at, 12, solid(0xFF7A2F30));
    canvas.drawLine(at.translate(-11, 0), at.translate(11, 0), line(0xFFF2D9A0, 4));
  }
  const gauge = Offset(1522, 456);
  canvas.drawCircle(gauge, 17, solid(0xFFEFE2C2));
  canvas.drawLine(gauge, gauge.translate(-11, 7), line(0xFF7A2F30, 3));
}

void _tubeLog(Canvas canvas) {
  table(canvas, const Rect.fromLTRB(1430, 622, 1616, 648), 42);
  canvas.drawRect(const Rect.fromLTRB(1476, 556, 1570, 618), solid(0xFF7A5232));
  canvas.drawOval(const Rect.fromLTRB(1470, 548, 1576, 578), solid(0xFFE6D7B2));
  sheet(canvas, const Rect.fromLTRB(1488, 566, 1558, 634), 5, 0);
}
