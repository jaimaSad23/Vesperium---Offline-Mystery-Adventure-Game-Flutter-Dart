import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';

/// The still parts of the title scene, on a canvas of 2000 x 900.
///
/// [paintView] is what lies beyond the glass. [paintRoom] is the library,
/// with the window left open so the view shows through. The right side is
/// kept dark for titles and menus.

const double sceneWidth = 2000;
const double sceneHeight = 900;

const Offset lampCentre = Offset(792, 560);
const Offset bookCentre = Offset(580, 664);
const Offset doorCentre = Offset(975, 560);
const Offset moonCentre = Offset(650, 236);

/// The opening of the window. A negative [inset] gives the frame around it.
Path windowArch(double inset) {
  final radius = 206 - inset;
  return Path()
    ..moveTo(560 - radius, 690 - inset)
    ..lineTo(560 - radius, 330)
    ..arcTo(
      Rect.fromCircle(center: const Offset(560, 330), radius: radius),
      pi,
      pi,
      false,
    )
    ..lineTo(560 + radius, 690 - inset)
    ..close();
}

/// The opening of the forbidden door.
Path doorArch(double inset) {
  final radius = 72 - inset;
  return Path()
    ..moveTo(975 - radius, 770)
    ..lineTo(975 - radius, 430)
    ..arcTo(
      Rect.fromCircle(center: const Offset(975, 430), radius: radius),
      pi,
      pi,
      false,
    )
    ..lineTo(975 + radius, 770)
    ..close();
}

void paintView(Canvas canvas) {
  const sky = Rect.fromLTRB(300, 60, 820, 600);
  canvas.drawRect(
    sky,
    down(sky, [0xFF070D24, 0xFF16224E, 0xFF3C3A74, 0xFF7A5C93]),
  );
  final random = Random(3);
  for (var i = 0; i < 120; i++) {
    canvas.drawCircle(
      Offset(300 + random.nextDouble() * 520, 60 + random.nextDouble() * 380),
      0.5 + random.nextDouble() * 1.3,
      solid(random.nextInt(4) == 0 ? 0xFFF4EAD2 : 0x88C9D2FF),
    );
  }

  // The moon, with a halo and thin cloud.
  canvas.drawCircle(moonCentre, 330, glow(moonCentre, 330, 0xFFB9C4FF, 0.42));
  canvas.drawCircle(moonCentre, 130, glow(moonCentre, 130, 0xFFFFF0CC, 0.6));
  canvas.drawCircle(moonCentre, 50, solid(0xFFFBF0D2));
  for (var i = 0; i < 9; i++) {
    canvas.drawCircle(
      Offset(
        622 + random.nextDouble() * 52,
        208 + random.nextDouble() * 54,
      ),
      3 + random.nextDouble() * 8,
      solid(0x1E6D5F7C),
    );
  }
  for (var i = 0; i < 7; i++) {
    final cloud = Rect.fromCenter(
      center: Offset(380 + i * 72, 262 + (i % 3) * 34),
      width: 230,
      height: 16,
    );
    canvas.drawOval(cloud, solid(0x166E5A8A));
  }

  // Hills in three distances, then the sea.
  const heights = [470.0, 498.0, 530.0];
  const shades = [0xFF4A4378, 0xFF2D2F5C, 0xFF161B3A];
  for (var i = 0; i < 3; i++) {
    final y = heights[i];
    final lean = i * 46.0;
    canvas.drawPath(
      Path()
        ..moveTo(300, y + 30)
        ..quadraticBezierTo(370 + lean, y - 50, 470 + lean, y + 6)
        ..quadraticBezierTo(560, y + 34, 640 - lean, y - 8)
        ..quadraticBezierTo(740, y - 46, 820, y + 18)
        ..lineTo(820, 620)
        ..lineTo(300, 620)
        ..close(),
      solid(shades[i]),
    );
  }
  const sea = Rect.fromLTRB(300, 566, 820, 730);
  canvas.drawRect(sea, down(sea, [0xFF3A3D70, 0xFF151C3B, 0xFF090E1F]));
  for (var i = 0; i < 26; i++) {
    final y = 571.0 + i * 5;
    final half = 10 + random.nextDouble() * (12 + i * 1.5);
    final drift = (random.nextDouble() - 0.5) * 22;
    canvas.drawRect(
      Rect.fromLTRB(650 - half + drift, y, 650 + half + drift, y + 1.8),
      solid(0x70FBEBC4),
    );
  }

  // Carrow, asleep under the hill.
  for (var i = 0; i < 13; i++) {
    final x = 372.0 + i * 13 + random.nextDouble() * 6;
    final top = 548 - random.nextDouble() * 14;
    canvas.drawRect(Rect.fromLTRB(x, top, x + 10, 568), solid(0xFF0D1228));
    if (i % 3 == 0) {
      canvas.drawCircle(Offset(x + 5, top + 7), 1.9, solid(0xFFFFD890));
      canvas.drawCircle(
        Offset(x + 5, top + 7),
        12,
        glow(Offset(x + 5, top + 7), 12, 0xFFFFC870, 0.5),
      );
    }
  }
}

void paintRoom(Canvas canvas) {
  _paintWall(canvas);
  _paintShelves(canvas, -30, 276, 7);
  _paintShelves(canvas, 1080, 2030, 21);
  _paintLadder(canvas);
  _paintWindowFrame(canvas);
  _paintDoor(canvas);
  _paintFloor(canvas);
  _paintCurtain(canvas, 1);
  _paintCurtain(canvas, -1);
  _paintRod(canvas);
  _paintDesk(canvas);
  _paintLightAndShade(canvas);
}

void _paintWall(Canvas canvas) {
  const wall = Rect.fromLTRB(0, 0, 2000, 900);
  canvas.drawRect(wall, down(wall, [0xFF070A15, 0xFF141A30, 0xFF0F1222]));
  // A faint pattern of stars on the wallpaper.
  for (var row = 0; row < 14; row++) {
    for (var column = 0; column < 17; column++) {
      final x = 270.0 + column * 50 + (row.isOdd ? 25 : 0);
      canvas.drawPath(
        starPath(Offset(x, 40 + row * 54), 7),
        solid(0x146E5A8A),
      );
    }
  }
}

void _paintShelves(Canvas canvas, double left, double right, int seed) {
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
  canvas.drawRect(Rect.fromLTRB(left, 0, right, 770), solid(0xFF05070F));

  for (var shelf = 0; shelf < 6; shelf++) {
    final base = 122.0 + shelf * 128;
    var x = left + 12;
    while (x < right - 34) {
      final kind = random.nextInt(15);
      if (kind == 0) {
        // A gap, where someone used to be.
        x += 26 + random.nextDouble() * 20;
        continue;
      }
      if (kind == 1 && x < right - 90) {
        // A few books lying flat.
        for (var i = 0; i < 3; i++) {
          final width = 62.0 - i * 7;
          final flat = Rect.fromLTWH(x, base - 15.0 * (i + 1), width, 14);
          final shade = spines[random.nextInt(spines.length)];
          canvas.drawRect(flat, solid(shade));
          canvas.drawRect(flat, down(flat, [0x26FFFFFF, 0x00000000]));
        }
        x += 68;
        continue;
      }
      final width = 13.0 + random.nextInt(21);
      final height = 72.0 + random.nextInt(38);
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
            Rect.fromLTWH(x + 1, spine.top + height * bands[i], width - 2, 1.5),
            solid(0x88D8B168),
          );
        }
        if (width > 22) {
          canvas.drawPath(
            starPath(Offset(x + width / 2, spine.top + height * 0.45), 5),
            solid(0x99D8B168),
          );
        }
      }
      x += width + 1.2;
    }
    // Shadow under the shelf above, then the board itself.
    final gloom = Rect.fromLTRB(left, base - 115, right, base - 60);
    canvas.drawRect(gloom, down(gloom, [0xC0000000, 0x00000000]));
    final board = Rect.fromLTRB(left, base, right, base + 13);
    canvas.drawRect(board, down(board, [0xFF4B3323, 0xFF20151A]));
  }
  for (var x = left; x <= right; x += 306) {
    final post = Rect.fromLTWH(x - 9, 0, 18, 770);
    canvas.drawRect(post, across(post, [0xFF120C10, 0xFF4A3223, 0xFF170F13]));
  }
}

void _paintLadder(Canvas canvas) {
  final rail = line(0xFF6B4A2E, 7);
  canvas.drawLine(const Offset(96, 800), const Offset(140, 40), rail);
  canvas.drawLine(const Offset(178, 800), const Offset(204, 40), rail);
  for (var i = 0; i < 11; i++) {
    final along = (i + 0.7) / 11.6;
    canvas.drawLine(
      Offset(96 + 44 * along, 800 - 760 * along),
      Offset(178 + 26 * along, 800 - 760 * along),
      line(0xFF553A26, 5),
    );
  }
}

void _paintWindowFrame(Canvas canvas) {
  canvas.drawPath(windowArch(-44), solid(0xFF0D0B14));
  canvas.drawPath(windowArch(-38), solid(0xFF2A1D1B));
  canvas.drawPath(windowArch(-30), line(0xFF7A5A34, 2));
  canvas.drawPath(windowArch(-16), solid(0xFF3D2A20));
  canvas.drawPath(windowArch(-12), line(0xCCD8B168, 2.4));

  // Leave the glass open, so the view behind shows through.
  canvas.drawPath(windowArch(0), Paint()..blendMode = BlendMode.clear);

  canvas.save();
  canvas.clipPath(windowArch(0));
  final lead = line(0xFF1C1417, 8);
  const middle = Offset(560, 330);
  canvas.drawLine(const Offset(560, 330), const Offset(560, 690), lead);
  canvas.drawLine(const Offset(350, 330), const Offset(770, 330), lead);
  canvas.drawLine(const Offset(350, 510), const Offset(770, 510), lead);
  for (var i = 1; i < 8; i++) {
    final angle = pi + i * pi / 8;
    canvas.drawLine(
      Offset(560 + cos(angle) * 58, 330 + sin(angle) * 58),
      Offset(560 + cos(angle) * 210, 330 + sin(angle) * 210),
      line(0xFF1C1417, 5),
    );
  }
  canvas.drawCircle(middle, 58, line(0xFF1C1417, 7));
  canvas.drawCircle(middle, 132, line(0xFF1C1417, 5));
  // Stained glass at the heart of the fan.
  canvas.drawCircle(middle, 54, glow(middle, 54, 0xFF9A78D0, 0.75));
  canvas.drawPath(starPath(middle, 40), solid(0xD9F2D9A0));
  canvas.restore();
  canvas.drawPath(windowArch(0), line(0xFF1C1417, 10));

  // The sill.
  const sill = Rect.fromLTRB(306, 690, 814, 714);
  canvas.drawRect(sill, down(sill, [0xFF5A3E2A, 0xFF23171A]));
}

void _paintDoor(Canvas canvas) {
  canvas.drawPath(doorArch(-26), solid(0xFF0B0911));
  canvas.drawPath(doorArch(-22), solid(0xFF2C1F1E));
  canvas.drawPath(doorArch(-8), line(0xFF8A6838, 2));

  // What is behind it: only light.
  canvas.save();
  canvas.clipPath(doorArch(0));
  const inside = Rect.fromLTRB(900, 350, 1050, 770);
  canvas.drawRect(inside, down(inside, [0xFF6B4CB4, 0xFFC9A8FF, 0xFF8B66D9]));

  // The leaf of the door, standing slightly open.
  final leaf = Path()
    ..moveTo(934, 350)
    ..lineTo(1050, 340)
    ..lineTo(1050, 772)
    ..lineTo(934, 786)
    ..close();
  const wood = Rect.fromLTRB(934, 340, 1050, 786);
  canvas.drawPath(leaf, across(wood, [0xFF3B2832, 0xFF1D1420, 0xFF120D16]));
  canvas.drawLine(const Offset(935, 350), const Offset(935, 784), line(0xFFD9BFFF, 2));
  for (var i = 0; i < 2; i++) {
    final top = 462.0 + i * 156;
    canvas.drawRect(Rect.fromLTRB(954, top, 1032, top + 130), line(0xFF5A4030, 2));
  }
  canvas.restore();

  // Seven studs, and the seventh is lit.
  for (var i = 0; i < 7; i++) {
    final angle = pi + (i + 1) * pi / 8;
    final stud = Offset(975 + cos(angle) * 85, 430 + sin(angle) * 85);
    canvas.drawPath(
      starPath(stud, i == 6 ? 9 : 6),
      solid(i == 6 ? 0xFFE3CCFF : 0xFFB08D4E),
    );
  }
  canvas.drawCircle(const Offset(948, 590), 5, solid(0xFFD8B168));
}

void _paintFloor(Canvas canvas) {
  const floor = Rect.fromLTRB(0, 770, 2000, 900);
  canvas.drawRect(floor, down(floor, [0xFF2A1C1C, 0xFF140D13, 0xFF07060B]));
  for (var i = -12; i < 34; i++) {
    canvas.drawLine(
      Offset(560 + (i * 90 - 480) * 0.8, 770),
      Offset(560 + (i * 90 - 480) * 1.5, 900),
      line(0x55000000, 2),
    );
  }
  canvas.drawRect(const Rect.fromLTRB(0, 764, 2000, 772), solid(0xFF3B2820));

  // Moonlight through the panes.
  for (var i = 0; i < 2; i++) {
    final x = 372.0 + i * 190;
    canvas.drawPath(
      Path()
        ..moveTo(x, 776)
        ..lineTo(x + 172, 776)
        ..lineTo(x + 122, 900)
        ..lineTo(x - 96, 900)
        ..close(),
      solid(0x1CB9C4FF),
    );
  }

  // Violet light from the door.
  canvas.drawPath(
    Path()
      ..moveTo(906, 772)
      ..lineTo(934, 772)
      ..lineTo(900, 900)
      ..lineTo(720, 900)
      ..close(),
    down(floor, [0xB0A982FF, 0x18A982FF]),
  );
}

/// One curtain. [side] is 1 for the left of the window and -1 for the right.
void _paintCurtain(Canvas canvas, double side) {
  canvas.save();
  canvas.translate(560, 0);
  canvas.scale(side, 1);
  const cloth = Rect.fromLTRB(-292, 78, -96, 770);
  final drape = Path()
    ..moveTo(-288, 78)
    ..lineTo(-104, 78)
    ..quadraticBezierTo(-150, 330, -236, 480)
    ..quadraticBezierTo(-222, 640, -206, 768)
    ..lineTo(-292, 768)
    ..close();
  canvas.drawPath(drape, down(cloth, [0xFF4A3470, 0xFF33254F, 0xFF1D1632]));
  canvas.save();
  canvas.clipPath(drape);
  for (var i = 0; i < 9; i++) {
    final top = -280.0 + i * 22;
    final tie = -286.0 + i * 6;
    final fold = Path()
      ..moveTo(top, 78)
      ..quadraticBezierTo(tie + (top - tie) * 0.62, 330, tie, 480)
      ..quadraticBezierTo(tie + 4, 640, -288.0 + i * 11, 768);
    canvas.drawPath(fold, line(0x70100A20, 9));
    canvas.drawPath(fold.shift(const Offset(6, 0)), line(0x2EB79CEB, 3));
  }
  canvas.restore();
  // The tie, and a gold hem.
  canvas.drawPath(
    Path()
      ..moveTo(-290, 468)
      ..quadraticBezierTo(-262, 494, -234, 480),
    line(0xFF9A7636, 7),
  );
  canvas.drawPath(starPath(const Offset(-262, 486), 13), solid(0xFFE4C27C));
  canvas.drawLine(const Offset(-290, 762), const Offset(-208, 762), line(0x99C9A45C, 3));
  canvas.restore();
}

void _paintRod(Canvas canvas) {
  canvas.drawLine(const Offset(258, 76), const Offset(862, 76), line(0xFF6E5228, 9));
  canvas.drawLine(const Offset(258, 74), const Offset(862, 74), line(0xFFE4C27C, 2));
  canvas.drawPath(starPath(const Offset(250, 76), 17), solid(0xFFD8B168));
  canvas.drawPath(starPath(const Offset(870, 76), 17), solid(0xFFD8B168));
}

void _paintDesk(Canvas canvas) {
  // Pedestals, apron and top.
  for (var i = 0; i < 2; i++) {
    final x = 292.0 + i * 418;
    final block = Rect.fromLTRB(x, 720, x + 132, 872);
    canvas.drawRect(block, down(block, [0xFF3A2520, 0xFF130C11]));
    for (var drawer = 0; drawer < 2; drawer++) {
      final top = 752.0 + drawer * 56;
      canvas.drawRect(
        Rect.fromLTRB(x + 12, top, x + 120, top + 44),
        line(0xFF6B4A2E, 1.6),
      );
      canvas.drawCircle(Offset(x + 66, top + 22), 4, solid(0xFFC9A45C));
    }
  }
  const apron = Rect.fromLTRB(282, 704, 852, 746);
  canvas.drawRect(apron, down(apron, [0xFF4A2F22, 0xFF22151A]));
  const top = Rect.fromLTRB(262, 684, 872, 706);
  canvas.drawRect(top, down(top, [0xFF8A5C36, 0xFF3B251E]));
  canvas.drawLine(const Offset(264, 685), const Offset(870, 685), line(0xFFE0A860, 1.6));

  _paintStackAndHourglass(canvas);
  _paintOpenBook(canvas);
  _paintInkAndQuill(canvas);
  _paintLamp(canvas);
}

void _paintStackAndHourglass(Canvas canvas) {
  const lefts = [296.0, 306.0, 300.0];
  const rights = [420.0, 408.0, 398.0];
  const shades = [0xFF5B2F30, 0xFF2B3E6E, 0xFF4B3B78];
  for (var i = 0; i < 3; i++) {
    final base = 684.0 - i * 22;
    final book = Rect.fromLTRB(lefts[i], base - 21, rights[i], base);
    canvas.drawRect(book, solid(shades[i]));
    canvas.drawRect(book, down(book, [0x40FFFFFF, 0x00000000, 0x60000000]));
    canvas.drawRect(
      Rect.fromLTRB(rights[i] - 7, base - 18, rights[i], base - 3),
      solid(0xFFD9C9A4),
    );
    canvas.drawRect(
      Rect.fromLTRB(lefts[i] + 16, base - 21, lefts[i] + 19, base),
      solid(0xFFC9A45C),
    );
  }
  // An hourglass, nearly run out.
  final glass = Path()
    ..moveTo(334, 562)
    ..lineTo(372, 562)
    ..quadraticBezierTo(372, 582, 355, 590)
    ..quadraticBezierTo(372, 598, 372, 616)
    ..lineTo(334, 616)
    ..quadraticBezierTo(334, 598, 351, 590)
    ..quadraticBezierTo(334, 582, 334, 562)
    ..close();
  canvas.drawPath(glass, solid(0x38C9D2FF));
  canvas.drawPath(
    Path()
      ..moveTo(337, 615)
      ..quadraticBezierTo(353, 592, 369, 615)
      ..close(),
    solid(0xFFE8C27A),
  );
  canvas.drawLine(const Offset(353, 584), const Offset(353, 606), line(0xFFE8C27A, 1.2));
  canvas.drawPath(glass, line(0x99E6ECFF, 1.4));
  canvas.drawRect(const Rect.fromLTRB(328, 556, 378, 562), solid(0xFFB08D4E));
  canvas.drawRect(const Rect.fromLTRB(328, 614, 378, 620), solid(0xFFB08D4E));
}

void _paintOpenBook(Canvas canvas) {
  canvas.drawPath(
    Path()
      ..moveTo(462, 686)
      ..lineTo(472, 668)
      ..lineTo(688, 668)
      ..lineTo(698, 686)
      ..close(),
    solid(0xFF3A2233),
  );
  const page = Rect.fromLTRB(470, 640, 690, 684);
  for (var i = 0; i < 2; i++) {
    final side = i == 0 ? -1.0 : 1.0;
    final leaf = Path()
      ..moveTo(580, 682)
      ..lineTo(580, 666)
      ..quadraticBezierTo(580 + side * 50, 636, 580 + side * 106, 662)
      ..lineTo(580 + side * 110, 680)
      ..quadraticBezierTo(580 + side * 50, 660, 580, 682)
      ..close();
    canvas.drawPath(leaf, down(page, [0xFFFFF3D4, 0xFFD2BC8E]));
    for (var row = 0; row < 3; row++) {
      final y = 659.0 + row * 5;
      canvas.drawLine(
        Offset(580 + side * 20, y + 1),
        Offset(580 + side * 88, y - 1),
        line(0x66503A5C, 1.2),
      );
    }
  }
  // One page, lifting by itself.
  canvas.drawPath(
    Path()
      ..moveTo(580, 666)
      ..quadraticBezierTo(596, 606, 652, 604)
      ..quadraticBezierTo(618, 628, 580, 666)
      ..close(),
    solid(0xF2FFF8E4),
  );
}

void _paintInkAndQuill(Canvas canvas) {
  canvas.drawRect(const Rect.fromLTRB(708, 660, 736, 684), solid(0xFF1B2444));
  canvas.drawRect(const Rect.fromLTRB(713, 653, 731, 661), solid(0xFFB08D4E));
  canvas.drawPath(
    Path()
      ..moveTo(722, 656)
      ..quadraticBezierTo(712, 606, 684, 566)
      ..quadraticBezierTo(726, 588, 730, 632)
      ..close(),
    solid(0xFFD9D2E6),
  );
  canvas.drawPath(
    Path()
      ..moveTo(722, 658)
      ..quadraticBezierTo(714, 610, 686, 568),
    line(0xFF8D7FA8, 1.4),
  );
}

void _paintLamp(Canvas canvas) {
  canvas.drawOval(const Rect.fromLTRB(752, 672, 832, 688), solid(0xFFA47C3F));
  final stem = Path()
    ..moveTo(787, 676)
    ..quadraticBezierTo(778, 640, 789, 600)
    ..lineTo(795, 600)
    ..quadraticBezierTo(806, 640, 797, 676)
    ..close();
  const brass = Rect.fromLTRB(776, 600, 808, 676);
  canvas.drawPath(stem, across(brass, [0xFF6B4A22, 0xFFF0CB83, 0xFF7A5528]));
  const shade = Rect.fromLTRB(728, 528, 856, 604);
  canvas.drawPath(
    Path()
      ..moveTo(764, 532)
      ..lineTo(820, 532)
      ..quadraticBezierTo(830, 578, 856, 602)
      ..lineTo(728, 602)
      ..quadraticBezierTo(754, 578, 764, 532)
      ..close(),
    down(shade, [0xFF9C5F22, 0xFFFFCB73, 0xFFFFF1C4]),
  );
  for (var i = -2; i < 3; i++) {
    canvas.drawLine(
      Offset(792 + i * 11, 533),
      Offset(792 + i * 26, 601),
      line(0x55803F10, 1.4),
    );
  }
}

void _paintLightAndShade(Canvas canvas) {
  // Everything here is drawn over the room but not over the window.
  canvas.save();
  canvas.clipPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(const Rect.fromLTRB(0, 0, 2000, 900))
      ..addPath(windowArch(0), Offset.zero),
  );
  canvas.drawCircle(
    doorCentre,
    250,
    glow(doorCentre, 250, 0xFF8E63E8, 0.3)..blendMode = BlendMode.plus,
  );
  canvas.restore();
  canvas.drawCircle(
    lampCentre,
    430,
    glow(lampCentre, 430, 0xFFFF9A3C, 0.34)..blendMode = BlendMode.plus,
  );

  const all = Rect.fromLTRB(0, 0, 2000, 900);
  canvas.drawRect(
    all,
    Paint()
      ..shader = Gradient.linear(
        const Offset(1040, 0),
        const Offset(1230, 0),
        [const Color(0x000A0F1E), const Color(0xD60A0F1E)],
      ),
  );
  canvas.drawRect(
    all,
    Paint()
      ..shader = Gradient.radial(
        const Offset(680, 470),
        1120,
        [
          const Color(0x0004060D),
          const Color(0x0004060D),
          const Color(0xE604060D),
        ],
        [0, 0.36, 1],
      ),
  );
}
