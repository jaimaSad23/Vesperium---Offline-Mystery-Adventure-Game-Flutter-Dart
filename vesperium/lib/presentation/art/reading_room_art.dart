import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/character_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The Great Reading Room: galleries of books over seven dark desks.
void paintReadingRoom(Canvas canvas) {
  const wall = Rect.fromLTRB(0, 0, 2000, 900);
  canvas.drawRect(wall, down(wall, [0xFF0A0F20, 0xFF161D38]));
  shelves(canvas, const Rect.fromLTRB(-20, 0, 2020, 318), 80, 31);
  _windows(canvas);
  shelves(canvas, const Rect.fromLTRB(-20, 352, 2020, 640), 72, 57);
  floorboards(canvas, 640, [0xFF3A2620, 0xFF1C1216, 0xFF0B080E]);
  _gallery(canvas);
  _studyDoor(canvas);

  singleDoor(
    canvas,
    const Rect.fromLTRB(212, 400, 330, 640),
    [0xFF2A1A1C, 0xFF5E3B26, 0xFF2A1A1C],
    0xFF8C9BE0,
  );
  singleDoor(
    canvas,
    const Rect.fromLTRB(932, 378, 1068, 640),
    [0xFF1D1420, 0xFF4B3323, 0xFF1D1420],
    0xFFFFC870,
  );
  _painting(canvas);
  _rules(canvas);
  _case(canvas);
  paintStandingLisle(canvas, 1146, 716);
  _desks(canvas);
  lectern(canvas, 485, 566, 210);

  shine(canvas, const Offset(1000, 150), 620, 0xFF8C9BE0, 0.34);
  shine(canvas, const Offset(485, 570), 200, 0xFFFFD890, 0.3);
  shine(canvas, const Offset(1565, 500), 210, 0xFF8E63E8, 0.4);
  gloom(canvas, const Offset(1000, 440), 0.88);
}

void _windows(Canvas canvas) {
  for (var i = 0; i < 3; i++) {
    final x = 830.0 + i * 170;
    final arch = Path()
      ..moveTo(x - 58, 320)
      ..lineTo(x - 58, 90)
      ..arcTo(
        Rect.fromCircle(center: Offset(x, 90), radius: 58),
        pi,
        pi,
        false,
      )
      ..lineTo(x + 58, 320)
      ..close();
    canvas.drawPath(arch, line(0xFF3A251E, 26));
    canvas.drawPath(
      arch,
      down(const Rect.fromLTRB(700, 30, 1300, 320), [
        0xFF1C2A5E,
        0xFF5A5C9E,
        0xFF9A86C4,
      ]),
    );
    canvas.save();
    canvas.clipPath(arch);
    canvas.drawLine(Offset(x, 20), Offset(x, 320), line(0xFF1C1417, 6));
    for (var bar = 0; bar < 4; bar++) {
      final y = 90.0 + bar * 62;
      canvas.drawLine(Offset(x - 60, y), Offset(x + 60, y), line(0xFF1C1417, 5));
    }
    canvas.restore();
    canvas.drawPath(arch, line(0xFFB08D4E, 3));
  }
}

void _gallery(Canvas canvas) {
  const deck = Rect.fromLTRB(0, 316, 2000, 354);
  canvas.drawRect(deck, down(deck, [0xFF8A5C36, 0xFF33201D, 0xFF150D11]));
  canvas.drawRect(const Rect.fromLTRB(0, 330, 2000, 333), solid(0xFFC9A45C));
  for (var x = 14.0; x < 2000; x += 34) {
    canvas.drawLine(Offset(x, 268), Offset(x, 316), line(0xFF4B3323, 4));
  }
  canvas.drawLine(const Offset(0, 266), const Offset(2000, 266), line(0xFF9A6B3E, 8));
  // A spiral stair up to the Study.
  canvas.drawLine(const Offset(1712, 200), const Offset(1712, 650), line(0xFF6E5228, 12));
  for (var i = 0; i < 13; i++) {
    final reach = cos(i * 0.62) * 58;
    final y = 636.0 - i * 24;
    canvas.drawLine(Offset(1712, y), Offset(1712 + reach, y), line(0xFF7A5232, 9));
    canvas.drawLine(
      Offset(1712 + reach, y),
      Offset(1712 + reach, y - 44),
      line(0xFFB08D4E, 2.4),
    );
  }
}

void _studyDoor(Canvas canvas) {
  singleDoor(
    canvas,
    const Rect.fromLTRB(1514, 136, 1616, 316),
    [0xFF24171A, 0xFF5E3B26, 0xFF24171A],
    0xFFFFB95E,
  );
}

void _painting(Canvas canvas) {
  const area = Rect.fromLTRB(618, 384, 784, 500);
  canvas.drawRect(area.inflate(26), solid(0xFF24171A));
  canvas.drawRect(area, down(area, [0xFF1D2138, 0xFF43302A]));
  // Seven small desks. The third and fifth are dark.
  for (var i = 0; i < 7; i++) {
    final at = Offset(634.0 + i * 22, 464);
    final lit = i != 2 && i != 4;
    canvas.drawRect(Rect.fromLTRB(at.dx - 8, 470, at.dx + 8, 480), solid(0xFF7A5232));
    if (lit) {
      canvas.drawCircle(at, 15, glow(at, 15, 0xFFFFC870, 0.9));
      canvas.drawOval(
        Rect.fromLTRB(at.dx - 5, 446, at.dx + 5, 470),
        solid(0xFF120C14),
      );
    }
    canvas.drawCircle(at, 3, solid(lit ? 0xFFFFF1C4 : 0xFF2F4A44));
  }
  gildedFrame(canvas, area);
}

void _rules(Canvas canvas) {
  const area = Rect.fromLTRB(1222, 384, 1328, 510);
  canvas.drawRect(area.inflate(24), solid(0xFF24171A));
  sheet(canvas, area, 7, 0);
  gildedFrame(canvas, area);
}

void _case(Canvas canvas) {
  const area = Rect.fromLTRB(1478, 384, 1652, 618);
  canvas.drawRect(area.inflate(10), solid(0xFF4B3323));
  canvas.drawRect(area, down(area, [0xFF17142C, 0xFF2A2148]));
  const shades = [0xFF5B2F30, 0xFF2B3E6E, 0xFF4A3A20, 0xFF23403F, 0xFF55342A, 0xFF372B5C];
  for (var i = 0; i < 6; i++) {
    final height = [118.0, 104.0, 126.0, 110.0, 98.0, 120.0][i];
    final x = 1492.0 + i * 21;
    book(canvas, Rect.fromLTRB(x, 560 - height, x + 19, 560), shades[i]);
  }
  canvas.drawRect(const Rect.fromLTRB(1478, 560, 1652, 570), solid(0xFF8A5C36));
  canvas.drawPath(
    Path()
      ..moveTo(1482, 388)
      ..lineTo(1548, 388)
      ..lineTo(1482, 520)
      ..close(),
    solid(0x1FC9D2FF),
  );
  canvas.drawRect(area, line(0xFFC9A45C, 4));
  canvas.drawLine(const Offset(1565, 384), const Offset(1565, 618), line(0xFFC9A45C, 3));
  canvas.drawCircle(const Offset(1574, 504), 5, solid(0xFFFFF3D0));
}

void _desks(Canvas canvas) {
  // One pipe joins all seven lamps.
  canvas.drawLine(const Offset(630, 762), const Offset(1390, 762), line(0xFFB08D4E, 4));
  for (var i = 0; i < 7; i++) {
    final x = 672.0 + i * 113;
    table(canvas, Rect.fromLTRB(x - 44, 718, x + 44, 748), 34);
    tableLamp(canvas, x, 716, 0.6, false);
  }
}

/// The desk lamps that burn, painted over the still picture. [lamps] holds 1
/// for each lit lamp.
void paintDeskLamps(Canvas canvas, double t, List<int> lamps) {
  for (var i = 0; i < lamps.length; i++) {
    if (lamps[i] == 0) continue;
    final x = 672.0 + i * 113;
    tableLamp(canvas, x, 716, 0.6, true);
    final flicker = 0.4 + 0.05 * sin((t * 41 + i * 0.3) * 2 * pi);
    shine(canvas, Offset(x, 664), 130, 0xFFFFB95E, flicker);
  }
}

/// The panel door ajar and the glazed case unlocked.
void paintOpenPanel(Canvas canvas, double t) {
  final breath = 0.42 + 0.08 * sin(t * 2 * pi * 9);
  const gap = Rect.fromLTRB(932, 378, 950, 640);
  canvas.drawRect(gap, across(gap, [0xFFFFE9B0, 0xFFFFB95E]));
  shine(canvas, const Offset(945, 510), 190, 0xFFFFC870, breath);
  shine(canvas, const Offset(1565, 490), 170, 0xFFC9A8FF, breath);
}
