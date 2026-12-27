import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// The Vestibule: a tall cold hall, a stopped clock, a row of Keepers.
void paintVestibule(Canvas canvas) {
  wallpaper(canvas, [0xFF0A1024, 0xFF1C2545, 0xFF141A33], 0x1A8C9BE0);
  panelling(canvas, 520, 716);
  _floor(canvas);
  _cornice(canvas);
  _stair(canvas);
  _portraits(canvas);
  _clock(canvas);
  _doors(canvas);
  _lampCard(canvas);
  _desk(canvas);
  _coatStand(canvas);
  _lantern(canvas);
  _light(canvas);
}

void _floor(Canvas canvas) {
  const floor = Rect.fromLTRB(0, 716, 2000, 900);
  canvas.drawRect(floor, down(floor, [0xFF1A1E33, 0xFF090B16]));
  // Black and pale tiles, narrowing toward the doors.
  const rows = [716.0, 738.0, 768.0, 810.0, 868.0, 940.0];
  for (var row = 0; row < 5; row++) {
    final top = rows[row];
    final bottom = rows[row + 1];
    final wide = 58 + (top - 716) * 0.52;
    final wider = 58 + (bottom - 716) * 0.52;
    for (var i = -18; i < 18; i++) {
      if ((i + row) % 2 != 0) continue;
      canvas.drawPath(
        Path()
          ..moveTo(1000 + i * wide, top)
          ..lineTo(1000 + (i + 1) * wide, top)
          ..lineTo(1000 + (i + 1) * wider, bottom)
          ..lineTo(1000 + i * wider, bottom)
          ..close(),
        solid(0x3DA9B4E0),
      );
    }
  }
  const skirting = Rect.fromLTRB(0, 700, 2000, 720);
  canvas.drawRect(skirting, down(skirting, [0xFF5A3D29, 0xFF150D11]));
  // A long carpet from the doors.
  canvas.drawPath(
    Path()
      ..moveTo(890, 720)
      ..lineTo(1110, 720)
      ..lineTo(1230, 900)
      ..lineTo(770, 900)
      ..close(),
    down(floor, [0xFF3C2A63, 0xFF1D1335]),
  );
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawLine(
      Offset(1000 + side * 98, 720),
      Offset(1000 + side * 208, 900),
      line(0xAAC9A45C, 3),
    );
  }
}

void _cornice(Canvas canvas) {
  const band = Rect.fromLTRB(0, 0, 2000, 46);
  canvas.drawRect(band, down(band, [0xFF1D1418, 0xFF4A3223]));
  canvas.drawRect(const Rect.fromLTRB(0, 46, 2000, 50), solid(0xFFB08D4E));
  for (var x = 20.0; x < 2000; x += 40) {
    canvas.drawRect(Rect.fromLTWH(x, 28, 20, 16), solid(0xFF22161A));
  }
}

/// The stair climbs behind the portraits. Six landings are painted on it.
void _stair(Canvas canvas) {
  const area = Rect.fromLTRB(440, 420, 850, 716);
  for (var i = 0; i < 11; i++) {
    final x = 440.0 + i * 37;
    final top = 694.0 - i * 24;
    final step = Rect.fromLTRB(x, top, 850, 716);
    canvas.drawRect(step, down(area, [0xFF4A3025, 0xFF1D1317]));
    canvas.drawRect(Rect.fromLTRB(x, top, x + 37, top + 5), solid(0xFF9A6B3E));
    canvas.drawRect(
      Rect.fromLTRB(x, top + 5, x + 37, top + 12),
      solid(0x66000000),
    );
    // Balusters.
    canvas.drawLine(Offset(x + 18, top), Offset(x + 18, top - 74), line(0xFF2C1C1B, 6));
    canvas.drawCircle(Offset(x + 18, top - 36), 6, solid(0xFF3A251E));
  }
  canvas.drawLine(const Offset(446, 622), const Offset(850, 360), line(0xFF7A5232, 11));
  canvas.drawLine(const Offset(446, 619), const Offset(850, 357), line(0x99E0A860, 2));
  const newel = Rect.fromLTRB(432, 604, 460, 716);
  canvas.drawRect(newel, across(newel, [0xFF24171A, 0xFF7A5232, 0xFF24171A]));
  canvas.drawCircle(const Offset(446, 596), 15, solid(0xFFB08D4E));
  canvas.drawPath(starPath(const Offset(446, 596), 10), solid(0xFFFFF3D0));
}

void _portraits(Canvas canvas) {
  portrait(canvas, const Rect.fromLTRB(446, 338, 508, 420), 0xFF2A3350, 0xFF9C7A62, 1);
  portrait(canvas, const Rect.fromLTRB(528, 270, 598, 364), 0xFF15131F, 0xFFC4B3A4, 1);
  portrait(canvas, const Rect.fromLTRB(622, 212, 688, 300), 0xFF43291E, 0xFFA98468, 1);
  portrait(canvas, const Rect.fromLTRB(714, 162, 794, 266), 0xFF39405E, 0xFFB08E74, 0);
  for (var i = 0; i < 4; i++) {
    final x = [477.0, 563.0, 655.0, 754.0][i];
    final y = [438.0, 382.0, 317.0, 283.0][i];
    final plaque = Rect.fromCenter(center: Offset(x, y), width: 44, height: 11);
    canvas.drawRect(plaque, solid(i == 3 ? 0xFFE6CF9A : 0xFFB08D4E));
    if (i < 3) {
      canvas.drawLine(Offset(x - 15, y), Offset(x + 15, y), line(0xFF3A2A1C, 2));
    }
  }
}

void _clock(Canvas canvas) {
  const body = Rect.fromLTRB(284, 336, 390, 640);
  const hood = Rect.fromLTRB(268, 206, 406, 344);
  const foot = Rect.fromLTRB(266, 632, 408, 716);
  canvas.drawOval(const Rect.fromLTRB(250, 706, 426, 736), solid(0x88000000));
  for (final part in [foot, body, hood]) {
    canvas.drawRect(part, across(part, [0xFF1D1115, 0xFF6E4529, 0xFF3A241D]));
    canvas.drawRect(part, line(0xFF120A0E, 2.5));
  }
  // The hood's swan neck.
  canvas.drawPath(
    Path()
      ..moveTo(262, 208)
      ..quadraticBezierTo(300, 206, 316, 178)
      ..quadraticBezierTo(326, 166, 332, 184)
      ..lineTo(342, 184)
      ..quadraticBezierTo(348, 166, 358, 178)
      ..quadraticBezierTo(374, 206, 412, 208)
      ..close(),
    solid(0xFF5A3825),
  );
  canvas.drawPath(starPath(const Offset(337, 176), 13), solid(0xFFD8B168));

  const face = Offset(337, 274);
  canvas.drawCircle(face, 58, solid(0xFF8A6838));
  clockFace(canvas, face, 53, 8, 0);

  // The pendulum, hanging still.
  _pendulum(canvas, 0);
}

/// The case window, with the pendulum leaning by [angle].
void _pendulum(Canvas canvas, double angle) {
  const window = Rect.fromLTRB(304, 366, 370, 600);
  canvas.drawRect(window, down(window, [0xFF0A0B14, 0xFF1D1A24]));
  canvas.save();
  canvas.clipRect(window);
  canvas.translate(337, 368);
  canvas.rotate(angle);
  canvas.drawLine(Offset.zero, const Offset(0, 172), line(0xFFC9A45C, 3));
  const bob = Offset(0, 180);
  canvas.drawCircle(bob, 22, solid(0xFFB98A45));
  canvas.drawCircle(bob, 22, glow(const Offset(-7, 172), 22, 0xFFFFF3D0, 0.8));
  canvas.restore();
  canvas.drawPath(
    Path()
      ..moveTo(306, 368)
      ..lineTo(330, 368)
      ..lineTo(306, 470)
      ..close(),
    solid(0x1CC9D2FF),
  );
  canvas.drawRect(window, line(0xFFB08D4E, 3));
}

void _doors(Canvas canvas) {
  // The stone surround.
  canvas.drawPath(
    Path()
      ..moveTo(836, 716)
      ..lineTo(836, 356)
      ..arcTo(
        Rect.fromCircle(center: const Offset(1000, 356), radius: 164),
        pi,
        pi,
        false,
      )
      ..lineTo(1164, 716)
      ..close(),
    down(const Rect.fromLTRB(836, 190, 1164, 716), [0xFF4A4C68, 0xFF23243A]),
  );
  // The fanlight, with rain on it.
  final fan = Path()
    ..moveTo(864, 356)
    ..arcTo(
      Rect.fromCircle(center: const Offset(1000, 356), radius: 136),
      pi,
      pi,
      false,
    )
    ..close();
  const sky = Rect.fromLTRB(864, 220, 1136, 356);
  canvas.drawPath(fan, down(sky, [0xFF24366E, 0xFF5A5C9E, 0xFF8C7AB8]));
  canvas.save();
  canvas.clipPath(fan);
  final random = Random(9);
  for (var i = 0; i < 46; i++) {
    final x = 864 + random.nextDouble() * 272;
    final y = 220 + random.nextDouble() * 130;
    canvas.drawLine(
      Offset(x, y),
      Offset(x - 1.5, y + 5 + random.nextDouble() * 16),
      line(0x66DCE4FF, 1.4),
    );
  }
  for (var i = 1; i < 6; i++) {
    final angle = pi + i * pi / 6;
    canvas.drawLine(
      const Offset(1000, 356),
      Offset(1000 + cos(angle) * 140, 356 + sin(angle) * 140),
      line(0xFF1C1417, 6),
    );
  }
  canvas.drawCircle(const Offset(1000, 356), 52, solid(0xFF1C1417));
  canvas.drawCircle(const Offset(1000, 356), 46, solid(0xFF6B4CB4));
  canvas.drawPath(starPath(const Offset(1000, 338), 17), solid(0xFFF2D9A0));
  canvas.restore();
  canvas.drawPath(fan, line(0xFFB08D4E, 4));

  // Two leaves, with warm light between them.
  const both = Rect.fromLTRB(864, 362, 1136, 716);
  canvas.drawRect(both, solid(0xFFFFC870));
  for (var i = 0; i < 2; i++) {
    final left = 866.0 + i * 136;
    final leaf = Rect.fromLTRB(left, 364, left + 132, 716);
    canvas.drawRect(leaf, across(leaf, [0xFF2A1A1C, 0xFF6E4529, 0xFF33201D]));
    for (var row = 0; row < 3; row++) {
      final top = 384.0 + row * 108;
      final panel = Rect.fromLTRB(left + 20, top, left + 112, top + 90);
      canvas.drawRect(panel, down(panel, [0x66000000, 0x1FFFFFFF]));
      canvas.drawRect(panel, line(0xFF1B1115, 2.5));
      canvas.drawPath(
        starPath(panel.center, row == 1 ? 24 : 15),
        solid(0xFFB08D4E),
      );
    }
    final handle = Offset(i == 0 ? 984 : 1016, 552);
    canvas.drawCircle(handle, 9, solid(0xFFD8B168));
    canvas.drawCircle(handle.translate(0, 16), 11, line(0xFFD8B168, 3.4));
  }
}

void _lampCard(Canvas canvas) {
  const board = Rect.fromLTRB(1180, 334, 1250, 438);
  canvas.drawRect(board.inflate(5), solid(0xFF33211C));
  sheet(canvas, board, 5, 0);
  canvas.drawCircle(const Offset(1215, 340), 4.5, solid(0xFFD8B168));
}

void _desk(Canvas canvas) {
  const front = Rect.fromLTRB(1262, 544, 1656, 716);
  canvas.drawOval(const Rect.fromLTRB(1240, 700, 1680, 744), solid(0x88000000));
  canvas.drawRect(front, down(front, [0xFF5E3B26, 0xFF23151A]));
  for (var i = 0; i < 3; i++) {
    final left = 1280.0 + i * 124;
    final panel = Rect.fromLTRB(left, 574, left + 110, 696);
    canvas.drawRect(panel, down(panel, [0x55000000, 0x18FFFFFF]));
    canvas.drawRect(panel, line(0xFF8A6838, 2));
    canvas.drawPath(starPath(panel.center, 18), solid(0x99C9A45C));
  }
  const top = Rect.fromLTRB(1246, 528, 1672, 548);
  canvas.drawRect(top, down(top, [0xFFA97241, 0xFF442B20]));

  tableLamp(canvas, 1348, 530, 1.05, false);
  // The register, lying open, with its ribbon.
  canvas.save();
  canvas.translate(1520, 498);
  canvas.scale(1.18, 1);
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, 30)
        ..lineTo(0, 2)
        ..quadraticBezierTo(side * 36, -20, side * 76, -4)
        ..lineTo(side * 82, 28)
        ..quadraticBezierTo(side * 38, 14, 0, 30)
        ..close(),
      down(const Rect.fromLTRB(-82, -20, 82, 32), [0xFFFFF3D4, 0xFFC7AE7E]),
    );
    for (var row = 0; row < 4; row++) {
      canvas.drawLine(
        Offset(side * 12, 4.0 + row * 6),
        Offset(side * 66, -3.0 + row * 6),
        line(0x77503A5C, 1.4),
      );
    }
  }
  canvas.drawLine(const Offset(6, 2), const Offset(10, 46), line(0xFF7A55B0, 5));
  canvas.restore();
  // A bell, for a clerk who will not come.
  canvas.drawArc(
    const Rect.fromLTRB(1624, 506, 1656, 546),
    pi,
    pi,
    true,
    solid(0xFFD8B168),
  );
}

void _coatStand(Canvas canvas) {
  canvas.drawOval(const Rect.fromLTRB(1692, 700, 1800, 726), solid(0x88000000));
  canvas.drawLine(const Offset(1746, 300), const Offset(1746, 704), line(0xFF5A3825, 11));
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    canvas.drawPath(
      Path()
        ..moveTo(1746, 700)
        ..quadraticBezierTo(1746 + side * 26, 696, 1746 + side * 46, 714),
      line(0xFF5A3825, 9),
    );
    canvas.drawPath(
      Path()
        ..moveTo(1746, 344)
        ..quadraticBezierTo(1746 + side * 34, 346, 1746 + side * 42, 316),
      line(0xFF8A6838, 7),
    );
  }
  canvas.drawCircle(const Offset(1746, 298), 10, solid(0xFFB08D4E));
  // The coat keeps the shape of the man who wore it.
  const cloth = Rect.fromLTRB(1696, 344, 1798, 664);
  final coat = Path()
    ..moveTo(1732, 348)
    ..quadraticBezierTo(1700, 362, 1698, 420)
    ..quadraticBezierTo(1704, 540, 1694, 660)
    ..quadraticBezierTo(1746, 676, 1798, 660)
    ..quadraticBezierTo(1788, 540, 1794, 420)
    ..quadraticBezierTo(1792, 362, 1762, 348)
    ..close();
  canvas.drawPath(coat, across(cloth, [0xFF39405E, 0xFF5E6788, 0xFF2C3150]));
  canvas.drawLine(const Offset(1747, 372), const Offset(1747, 664), line(0x88141830, 3));
  for (var i = 0; i < 4; i++) {
    canvas.drawCircle(Offset(1756, 420.0 + i * 44), 4, solid(0xFFC9A45C));
  }
  canvas.drawPath(
    Path()
      ..moveTo(1730, 348)
      ..lineTo(1747, 402)
      ..lineTo(1764, 348)
      ..close(),
    solid(0xFF1D2138),
  );
  canvas.drawRect(const Rect.fromLTRB(1738, 352, 1756, 362), solid(0xFFEADFC8));
}

void _lantern(Canvas canvas) {
  canvas.drawLine(const Offset(1000, 0), const Offset(1000, 84), line(0xFF8A6838, 4));
  const cage = Rect.fromLTRB(972, 84, 1028, 158);
  canvas.drawRect(cage, down(cage, [0xFFFFE9B0, 0xFFFFB95E]));
  for (var i = 0; i < 3; i++) {
    canvas.drawLine(Offset(972.0 + i * 28, 84), Offset(972.0 + i * 28, 158), line(0xFF3A2A1C, 4));
  }
  canvas.drawPath(
    Path()
      ..moveTo(962, 86)
      ..lineTo(1000, 60)
      ..lineTo(1038, 86)
      ..close(),
    solid(0xFF8A6838),
  );
  canvas.drawRect(const Rect.fromLTRB(964, 156, 1036, 164), solid(0xFF8A6838));
}

void _light(Canvas canvas) {
  shine(canvas, const Offset(1000, 122), 520, 0xFFFFB05A, 0.36);
  shine(canvas, const Offset(1000, 320), 330, 0xFF7C8CF0, 0.26);
  shine(canvas, const Offset(1000, 740), 260, 0xFFFFB05A, 0.22);
  shine(canvas, const Offset(1540, 480), 240, 0xFF8E63E8, 0.14);
  gloom(canvas, const Offset(1000, 430), 0.86);
}

/// The desk lamp once it has been lit, painted over the still picture.
void paintLitDeskLamp(Canvas canvas, double t) {
  final flicker = 0.42 + 0.05 * sin(t * 2 * pi * 47);
  tableLamp(canvas, 1348, 530, 1.05, true);
  shine(canvas, const Offset(1348, 430), 300, 0xFFFFB95E, flicker);
  shine(canvas, const Offset(1440, 520), 220, 0xFFFFC870, 0.24);
}

/// The clock once it is going, and the light behind the unlocked doors.
void paintRunningClock(Canvas canvas, double t) {
  clockFace(canvas, const Offset(337, 274), 53, 9 + 1 / 6, 10);
  _pendulum(canvas, sin(t * 2 * pi * 20) * 0.06);
  shine(canvas, const Offset(337, 274), 120, 0xFFFFD890, 0.26);
  final breath = 0.4 + 0.08 * sin(t * 2 * pi * 9);
  canvas.save();
  canvas.translate(1000, 540);
  canvas.scale(0.3, 1);
  shine(canvas, Offset.zero, 250, 0xFFFFC870, breath);
  canvas.restore();
}
