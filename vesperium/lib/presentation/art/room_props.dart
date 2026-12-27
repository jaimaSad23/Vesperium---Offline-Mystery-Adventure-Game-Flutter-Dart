import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';

/// Furniture and fittings shared by the painted rooms.

/// Bookshelves filling [area], with a board every [row] units.
void shelves(Canvas canvas, Rect area, double row, int seed) {
  const spines = [
    0xFF3A2230,
    0xFF43291E,
    0xFF1F2F57,
    0xFF372B5C,
    0xFF4A3A20,
    0xFF1B2745,
    0xFF55342A,
    0xFF23403F,
  ];
  final random = Random(seed);
  final size = row / 128;
  final left = area.left;
  final right = area.right;
  canvas.save();
  canvas.clipRect(area);
  canvas.drawRect(area, solid(0xFF05070F));

  for (var base = area.top + 122 * size; base < area.bottom + 4; base += row) {
    var x = left + 12 * size;
    while (x < right - 34 * size) {
      final kind = random.nextInt(15);
      if (kind == 0) {
        // A gap, where someone used to be.
        x += (26 + random.nextDouble() * 20) * size;
        continue;
      }
      if (kind == 1 && x < right - 90 * size) {
        // A few books lying flat.
        for (var i = 0; i < 3; i++) {
          final width = (62.0 - i * 7) * size;
          final flat = Rect.fromLTWH(
            x,
            base - 15 * size * (i + 1),
            width,
            14 * size,
          );
          final shade = spines[random.nextInt(spines.length)];
          canvas.drawRect(flat, solid(shade));
          canvas.drawRect(flat, down(flat, [0x26FFFFFF, 0x00000000]));
        }
        x += 68 * size;
        continue;
      }
      final width = (13.0 + random.nextInt(21)) * size;
      final height = (72.0 + random.nextInt(38)) * size;
      final spine = Rect.fromLTWH(x, base - height, width, height);
      canvas.drawRect(spine, solid(spines[random.nextInt(spines.length)]));
      canvas.drawRect(
        spine,
        across(spine, [0x66000000, 0x24FFFFFF, 0x00000000, 0x80000000]),
      );
      if (random.nextInt(5) < 2) {
        const bands = [0.12, 0.17, 0.76, 0.81];
        for (var i = 0; i < 4; i++) {
          canvas.drawRect(
            Rect.fromLTWH(
              x + 1,
              spine.top + height * bands[i],
              width - 2,
              1.5 * size,
            ),
            solid(0x88D8B168),
          );
        }
        if (width > 22 * size) {
          canvas.drawPath(
            starPath(
              Offset(x + width / 2, spine.top + height * 0.45),
              5 * size,
            ),
            solid(0x99D8B168),
          );
        }
      }
      x += width + 1.2;
    }
    // Shadow under the shelf above, then the board itself.
    final gloom = Rect.fromLTRB(
      left,
      base - 115 * size,
      right,
      base - 60 * size,
    );
    canvas.drawRect(gloom, down(gloom, [0xC0000000, 0x00000000]));
    final board = Rect.fromLTRB(left, base, right, base + 13 * size);
    canvas.drawRect(board, down(board, [0xFF4B3323, 0xFF20151A]));
  }
  for (var x = left; x <= right; x += 306 * size) {
    final post = Rect.fromLTWH(x - 9 * size, area.top, 18 * size, area.height);
    canvas.drawRect(post, across(post, [0xFF120C10, 0xFF4A3223, 0xFF170F13]));
  }
  canvas.restore();
}

/// A wall over the whole scene, with a faint pattern of stars.
void wallpaper(Canvas canvas, List<int> colours, int star) {
  const wall = Rect.fromLTRB(0, 0, 2000, 900);
  canvas.drawRect(wall, down(wall, colours));
  for (var row = 0; row < 13; row++) {
    for (var column = 0; column < 34; column++) {
      final x = 20.0 + column * 60 + (row % 2) * 30;
      canvas.drawPath(starPath(Offset(x, 30.0 + row * 54), 8), solid(star));
    }
  }
}

/// Dark wooden panels along the wall, from [top] down to [bottom].
void panelling(Canvas canvas, double top, double bottom) {
  final band = Rect.fromLTRB(0, top, 2000, bottom);
  canvas.drawRect(band, down(band, [0xFF38251D, 0xFF1D1317]));
  for (var x = -20.0; x < 2000; x += 116) {
    final panel = Rect.fromLTRB(x + 14, top + 24, x + 102, bottom - 20);
    canvas.drawRect(panel, down(panel, [0xFF241619, 0xFF33211C]));
    canvas.drawRect(panel, line(0xFF0F090D, 3));
    canvas.drawLine(
      Offset(panel.left, panel.bottom),
      Offset(panel.right, panel.bottom),
      line(0x66A9743F, 1.6),
    );
  }
  final rail = Rect.fromLTRB(0, top - 8, 2000, top + 8);
  canvas.drawRect(rail, down(rail, [0xFF7A5232, 0xFF2A1A19]));
}

/// Floorboards from [horizon] to the bottom, meeting at the middle.
void floorboards(Canvas canvas, double horizon, List<int> colours) {
  final floor = Rect.fromLTRB(0, horizon, 2000, 900);
  canvas.drawRect(floor, down(floor, colours));
  for (var i = -16; i < 17; i++) {
    canvas.drawLine(
      Offset(1000.0 + i * 78, horizon),
      Offset(1000.0 + i * 170, 900),
      line(0x66000000, 2),
    );
  }
  final skirting = Rect.fromLTRB(0, horizon - 14, 2000, horizon + 2);
  canvas.drawRect(skirting, down(skirting, [0xFF4B3323, 0xFF1B1115]));
}

/// A single door filling [area]. [seam] is the light around its edges.
void singleDoor(Canvas canvas, Rect area, List<int> wood, int seam) {
  final frame = area.inflate(16);
  canvas.drawRect(
    Rect.fromLTRB(frame.left, frame.top, frame.right, area.bottom),
    across(frame, [0xFF24171A, 0xFF5A3D29, 0xFF24171A]),
  );
  canvas.drawRect(
    Rect.fromLTRB(area.left - 4, area.top - 4, area.right + 4, area.bottom),
    solid(seam),
  );
  canvas.drawRect(area, across(area, wood));
  final width = area.width;
  final height = area.height;
  for (var i = 0; i < 4; i++) {
    final x = area.left + width * (i.isEven ? 0.14 : 0.55);
    final top = area.top + height * (i < 2 ? 0.08 : 0.54);
    final panel = Rect.fromLTWH(x, top, width * 0.31, height * 0.38);
    canvas.drawRect(panel, down(panel, [0x55000000, 0x18FFFFFF]));
    canvas.drawRect(panel, line(0x99140C10, 2.4));
  }
  final knob = Offset(area.right - width * 0.1, area.top + height * 0.51);
  canvas.drawCircle(knob, 6, solid(0xFFD8B168));
  canvas.drawCircle(knob.translate(-1.6, -1.8), 2, solid(0xFFFFF3D0));
}

/// A gilded picture frame around [area]. Paint the picture inside first.
void gildedFrame(Canvas canvas, Rect area) {
  canvas.drawRect(area.inflate(5), line(0xFF6E5228, 10));
  canvas.drawRect(area.inflate(9), line(0xFFE0BB74, 1.8));
  canvas.drawRect(area, line(0xFFB08D4E, 1.8));
}

/// A head-and-shoulders portrait. [face] turns it aside when below 1.
void portrait(Canvas canvas, Rect area, int coat, int skin, double face) {
  canvas.drawRect(area, down(area, [0xFF1D1A2A, 0xFF3A2A2C]));
  canvas.save();
  canvas.clipRect(area);
  final x = area.center.dx;
  final unit = area.width / 100;
  final chin = area.top + area.height * 0.56;
  canvas.drawPath(
    Path()
      ..moveTo(x - 44 * unit, area.bottom)
      ..quadraticBezierTo(
        x - 40 * unit,
        chin + 14 * unit,
        x - 10 * unit,
        chin + 6 * unit,
      )
      ..lineTo(x + 10 * unit, chin + 6 * unit)
      ..quadraticBezierTo(
        x + 40 * unit,
        chin + 14 * unit,
        x + 44 * unit,
        area.bottom,
      )
      ..close(),
    solid(coat),
  );
  canvas.drawPath(
    Path()
      ..moveTo(x - 9 * unit, chin + 5 * unit)
      ..lineTo(x + 9 * unit, chin + 5 * unit)
      ..lineTo(x, chin + 30 * unit)
      ..close(),
    solid(0xFFD9D2C4),
  );
  final head = Rect.fromCenter(
    center: Offset(x + (1 - face) * 12 * unit, chin - 18 * unit),
    width: 36 * unit * (0.7 + face * 0.3),
    height: 48 * unit,
  );
  canvas.drawOval(head, solid(skin));
  canvas.drawOval(
    head,
    across(head, [0x00000000, 0x00000000, 0x99100A14]),
  );
  canvas.drawArc(
    head.inflate(2 * unit),
    pi,
    pi,
    false,
    line(0xFF2A2024, 9 * unit),
  );
  canvas.restore();
  gildedFrame(canvas, area);
}

/// A desk or table lamp standing on [base]. [size] 1 is about 130 tall.
void tableLamp(Canvas canvas, double x, double base, double size, bool lit) {
  canvas.save();
  canvas.translate(x, base);
  canvas.scale(size);
  canvas.drawOval(const Rect.fromLTRB(-30, -12, 30, 4), solid(0xFF8A6838));
  const stem = Rect.fromLTRB(-5, -70, 5, -6);
  canvas.drawRect(stem, across(stem, [0xFF5A3F1E, 0xFFE6C079, 0xFF5A3F1E]));
  const glass = Rect.fromLTRB(-52, -124, 52, -68);
  canvas.drawPath(
    Path()
      ..moveTo(-24, -122)
      ..lineTo(24, -122)
      ..quadraticBezierTo(34, -90, 52, -70)
      ..lineTo(-52, -70)
      ..quadraticBezierTo(-34, -90, -24, -122)
      ..close(),
    down(
      glass,
      lit
          ? [0xFFA96A28, 0xFFFFCF7A, 0xFFFFF1C4]
          : [0xFF1D4A40, 0xFF2F6B5A, 0xFF17352F],
    ),
  );
  canvas.drawLine(const Offset(-22, -120), const Offset(-32, -92), line(0x55FFFFFF, 3));
  canvas.restore();
}

/// A clock face with its hands at [hour] and [minute]. Hours may be parts of
/// an hour, so that the short hand stands where it should.
void clockFace(
  Canvas canvas,
  Offset centre,
  double radius,
  double hour,
  double minute,
) {
  Offset at(double turn, double reach) => centre.translate(
    sin(turn * 2 * pi) * radius * reach,
    -cos(turn * 2 * pi) * radius * reach,
  );
  final unit = radius / 53;
  canvas.drawCircle(centre, radius, solid(0xFFEFE2C2));
  canvas.drawCircle(centre, radius, glow(centre, radius, 0xFFFFF8E4, 0.7));
  for (var i = 0; i < 12; i++) {
    canvas.drawLine(
      at(i / 12, 0.76),
      at(i / 12, 0.9),
      line(0xFF2A1C1B, (i % 3 == 0 ? 4.0 : 2.0) * unit),
    );
  }
  canvas.drawLine(centre, at(minute / 60, 0.76), line(0xFF1B1115, 3 * unit));
  canvas.drawLine(centre, at(hour / 12, 0.54), line(0xFF1B1115, 5 * unit));
  canvas.drawCircle(centre, 4.5 * unit, solid(0xFF8A6838));
}

/// A sheet of paper with [rows] lines of writing, turned by [angle].
void sheet(Canvas canvas, Rect area, int rows, double angle) {
  canvas.save();
  canvas.translate(area.center.dx, area.center.dy);
  canvas.rotate(angle);
  final page = Rect.fromCenter(
    center: Offset.zero,
    width: area.width,
    height: area.height,
  );
  canvas.drawRect(page.shift(const Offset(3, 5)), solid(0x66000000));
  canvas.drawRect(page, down(page, [0xFFF0E4C6, 0xFFCDB98E]));
  for (var i = 0; i < rows; i++) {
    final y = page.top + page.height * (i + 1) / (rows + 1);
    final end = page.right - page.width * (i % 3 == 2 ? 0.4 : 0.14);
    canvas.drawLine(
      Offset(page.left + page.width * 0.14, y),
      Offset(end, y),
      line(0x88503A3C, 1.6),
    );
  }
  canvas.restore();
}

/// A solid table: [area] is the top and front together.
void table(Canvas canvas, Rect area, double legs) {
  final floor = area.bottom + legs;
  for (var i = 0; i < 2; i++) {
    final x = i == 0 ? area.left + 14 : area.right - 44;
    final leg = Rect.fromLTWH(x, area.bottom, 30, legs);
    canvas.drawRect(leg, across(leg, [0xFF150D11, 0xFF442C20, 0xFF150D11]));
  }
  canvas.drawOval(
    Rect.fromLTRB(area.left - 10, floor - 10, area.right + 10, floor + 16),
    solid(0x55000000),
  );
  canvas.drawRect(area, down(area, [0xFF6B4629, 0xFF3A251E, 0xFF22151A]));
  final edge = Rect.fromLTRB(
    area.left - 12,
    area.top - 6,
    area.right + 12,
    area.top + 10,
  );
  canvas.drawRect(edge, down(edge, [0xFFA06C3E, 0xFF472E22]));
}

/// A reading stand with an open book, its top at [y].
void lectern(Canvas canvas, double x, double y, double height) {
  final post = Rect.fromLTRB(x - 14, y + 30, x + 14, y + height);
  canvas.drawRect(post, across(post, [0xFF1B1115, 0xFF6B4629, 0xFF1B1115]));
  canvas.drawOval(
    Rect.fromLTRB(x - 58, y + height - 16, x + 58, y + height + 12),
    solid(0xFF2C1C1B),
  );
  canvas.drawPath(
    Path()
      ..moveTo(x - 84, y + 44)
      ..lineTo(x + 84, y + 44)
      ..lineTo(x + 70, y - 2)
      ..lineTo(x - 70, y - 2)
      ..close(),
    solid(0xFF54382A),
  );
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    final leaf = Rect.fromLTRB(x - 66, y - 10, x + 66, y + 36);
    canvas.drawPath(
      Path()
        ..moveTo(x, y + 34)
        ..lineTo(x, y)
        ..quadraticBezierTo(x + side * 30, y - 16, x + side * 60, y - 4)
        ..lineTo(x + side * 70, y + 32)
        ..quadraticBezierTo(x + side * 34, y + 18, x, y + 34)
        ..close(),
      down(leaf, [0xFFFFF3D4, 0xFFCDB586]),
    );
    for (var row = 0; row < 3; row++) {
      canvas.drawLine(
        Offset(x + side * 12, y + 6 + row * 8),
        Offset(x + side * 52, y + 1 + row * 8),
        line(0x77503A5C, 1.5),
      );
    }
  }
}

/// A closed book standing or lying in [area].
void book(Canvas canvas, Rect area, int cover) {
  canvas.drawRect(area, solid(cover));
  canvas.drawRect(
    area,
    across(area, [0x66000000, 0x2EFFFFFF, 0x00000000, 0x77000000]),
  );
  for (var i = 0; i < 2; i++) {
    final y = area.top + area.height * (i == 0 ? 0.14 : 0.82);
    canvas.drawRect(
      Rect.fromLTWH(area.left + 1, y, area.width - 2, 2.4),
      solid(0xCCD8B168),
    );
  }
}

/// Added light, for lamps and glowing things.
void shine(Canvas canvas, Offset at, double radius, int colour, double strength) {
  canvas.drawCircle(
    at,
    radius,
    glow(at, radius, colour, strength)..blendMode = BlendMode.plus,
  );
}

/// Darkens the corners of the scene around [centre].
void gloom(Canvas canvas, Offset centre, double strength) {
  canvas.drawRect(
    const Rect.fromLTRB(0, 0, 2000, 900),
    Paint()
      ..shader = Gradient.radial(
        centre,
        1180,
        [
          const Color(0x0004060D),
          const Color(0x0004060D),
          const Color(0xFF04060D).withValues(alpha: strength),
        ],
        [0, 0.34, 1],
      ),
  );
}

/// Someone in a long coat and a brimmed hat, standing on [base].
/// [size] 1 is about 236 tall.
void visitor(Canvas canvas, double x, double base, double size, double alpha) {
  final figure = Path()
    // A long coat with the collar up, and a brimmed hat.
    ..moveTo(-64, 0)
    ..quadraticBezierTo(-62, -144, -36, -158)
    ..lineTo(-25, -170)
    ..lineTo(-18, -176)
    ..quadraticBezierTo(-23, -187, -21, -198)
    ..quadraticBezierTo(-36, -199, -45, -206)
    ..quadraticBezierTo(-34, -208, -21, -213)
    ..quadraticBezierTo(-20, -238, 0, -236)
    ..quadraticBezierTo(20, -238, 21, -213)
    ..quadraticBezierTo(34, -208, 45, -206)
    ..quadraticBezierTo(36, -199, 21, -198)
    ..quadraticBezierTo(23, -187, 18, -176)
    ..lineTo(25, -170)
    ..lineTo(36, -158)
    ..quadraticBezierTo(62, -144, 64, 0)
    ..close();
  canvas.save();
  canvas.translate(x, base);
  canvas.scale(size);
  canvas.drawPath(
    figure,
    Paint()..color = const Color(0xFF05070F).withValues(alpha: alpha),
  );
  canvas.drawPath(
    figure,
    line(0, 1.5)
      ..color = const Color(0xFFB9C4FF).withValues(alpha: alpha * 0.4),
  );
  canvas.restore();
}
