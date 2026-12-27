import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';

/// Frames, paper, the wax seal and the loading emblem.

Path _notched(Rect area, double notch) {
  final corner = Radius.circular(notch);
  return Path()
    ..moveTo(area.left + notch, area.top)
    ..lineTo(area.right - notch, area.top)
    ..arcToPoint(
      Offset(area.right, area.top + notch),
      radius: corner,
      clockwise: false,
    )
    ..lineTo(area.right, area.bottom - notch)
    ..arcToPoint(
      Offset(area.right - notch, area.bottom),
      radius: corner,
      clockwise: false,
    )
    ..lineTo(area.left + notch, area.bottom)
    ..arcToPoint(
      Offset(area.left, area.bottom - notch),
      radius: corner,
      clockwise: false,
    )
    ..lineTo(area.left, area.top + notch)
    ..arcToPoint(
      Offset(area.left + notch, area.top),
      radius: corner,
      clockwise: false,
    )
    ..close();
}

/// A dark gilded panel with a scroll in each corner.
void paintPanel(Canvas canvas, Size size) {
  final area = (Offset.zero & size).deflate(1);
  final outline = _notched(area, 16);
  canvas.drawPath(outline, down(area, [0xF21E2948, 0xF2141B33, 0xF20D1224]));
  canvas.save();
  canvas.clipPath(outline);
  final top = Offset(size.width / 2, 0);
  final reach = size.width * 0.5;
  canvas.drawCircle(top, reach, glow(top, reach, 0xFF6E5A8A, 0.34));
  canvas.restore();
  canvas.drawPath(outline, line(0xFFC9A45C, 1.6));
  canvas.drawPath(_notched(area.deflate(6), 16), line(0x66C9A45C, 0.8));

  for (var i = 0; i < 4; i++) {
    canvas.save();
    canvas.translate(
      i.isEven ? 11 : size.width - 11,
      i < 2 ? 11 : size.height - 11,
    );
    canvas.scale(i.isEven ? 1 : -1, i < 2 ? 1 : -1);
    _paintScroll(canvas);
    canvas.restore();
  }
  canvas.drawPath(starPath(Offset(size.width / 2, 1), 11), solid(0xFFE4C27C));
}

void _paintScroll(Canvas canvas) {
  final gold = line(0xFFD8B168, 1.4);
  canvas.drawPath(
    Path()
      ..moveTo(14, 8)
      ..quadraticBezierTo(44, 4, 52, 13)
      ..quadraticBezierTo(54, 23, 44, 22)
      ..quadraticBezierTo(38, 19, 43, 15),
    gold,
  );
  canvas.drawPath(
    Path()
      ..moveTo(8, 14)
      ..quadraticBezierTo(4, 44, 13, 52)
      ..quadraticBezierTo(23, 54, 22, 44)
      ..quadraticBezierTo(19, 38, 15, 43),
    gold,
  );
  canvas.drawPath(starPath(const Offset(16, 16), 7), solid(0xFFE4C27C));
}

/// Old paper: uneven colour, dark edges, two folds and a few stains.
void paintPaper(Canvas canvas, Size size) {
  final area = Offset.zero & size;
  final random = Random(5);
  final sheet = Path()..moveTo(2, 3);
  // A slightly torn edge, the same on every visit.
  const steps = 22;
  for (var side = 0; side < 4; side++) {
    for (var i = 1; i <= steps; i++) {
      final along = i / steps;
      final wear = 1 + random.nextDouble() * 3.2;
      if (side == 0) sheet.lineTo(size.width * along, wear);
      if (side == 1) sheet.lineTo(size.width - wear, size.height * along);
      if (side == 2) sheet.lineTo(size.width * (1 - along), size.height - wear);
      if (side == 3) sheet.lineTo(wear, size.height * (1 - along));
    }
  }
  sheet.close();

  canvas.drawPath(sheet.shift(const Offset(0, 7)), solid(0x66000000));
  canvas.drawPath(sheet, down(area, [0xFFF3E9D0, 0xFFEADFC8, 0xFFDDCBA6]));
  canvas.save();
  canvas.clipPath(sheet);
  for (var i = 0; i < 9; i++) {
    final centre = Offset(
      random.nextDouble() * size.width,
      random.nextDouble() * size.height,
    );
    final radius = 24 + random.nextDouble() * 80;
    canvas.drawCircle(centre, radius, glow(centre, radius, 0xFFA5824A, 0.13));
  }
  for (var i = 1; i < 3; i++) {
    final y = size.height * i / 3;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), line(0x2E6B4A22, 1));
    canvas.drawLine(
      Offset(0, y + 1.4),
      Offset(size.width, y + 1.4),
      line(0x70FFF8E4, 1),
    );
  }
  canvas.drawPath(sheet, line(0x33613F18, 16));
  canvas.drawPath(sheet, line(0x55613F18, 5));
  canvas.restore();
}

/// A broken seal in violet wax. It carries a star, and no initials.
void paintSeal(Canvas canvas, Size size) {
  final centre = Offset(size.width / 2, size.height / 2);
  final radius = size.width * 0.44;
  final wax = Path();
  for (var i = 0; i <= 48; i++) {
    final angle = i / 48 * 2 * pi;
    final reach = radius * (0.93 + 0.055 * sin(angle * 5) + 0.03 * cos(angle * 8));
    final x = centre.dx + cos(angle) * reach;
    final y = centre.dy + sin(angle) * reach;
    i == 0 ? wax.moveTo(x, y) : wax.lineTo(x, y);
  }
  wax.close();
  canvas.drawPath(wax.shift(const Offset(1, 4)), solid(0x55200F10));
  canvas.drawPath(
    wax,
    down(Offset.zero & size, [0xFF8A6BB8, 0xFF553A80, 0xFF332050]),
  );
  canvas.drawCircle(centre, radius * 0.7, line(0x66200F38, 3));
  canvas.drawCircle(
    centre.translate(0, 1.4),
    radius * 0.7,
    line(0x55CDB4F2, 1),
  );
  canvas.drawPath(starPath(centre.translate(0, 1.5), radius * 0.54), solid(0x88200F38));
  canvas.drawPath(starPath(centre, radius * 0.52), solid(0xFFB79CEB));
  final crack = Path()
    ..moveTo(centre.dx - radius * 0.2, centre.dy - radius)
    ..lineTo(centre.dx + radius * 0.06, centre.dy - radius * 0.4)
    ..lineTo(centre.dx - radius * 0.12, centre.dy + radius * 0.1)
    ..lineTo(centre.dx + radius * 0.14, centre.dy + radius);
  canvas.drawPath(crack, line(0xCC1C0E30, 2));
}

/// The loading emblem: a star in a ring of script, with an arch around it.
///
/// [progress] draws it from nothing to complete; [turn] rotates the ring.
void paintEmblem(Canvas canvas, Size size, double progress, double turn) {
  final centre = Offset(size.width / 2, size.height / 2);
  final radius = size.width * 0.5;
  canvas.drawCircle(centre, radius, glow(centre, radius, 0xFF8E63E8, 0.4 * progress));

  final sweep = 2 * pi * progress;
  final outer = Rect.fromCircle(center: centre, radius: radius * 0.78);
  final inner = Rect.fromCircle(center: centre, radius: radius * 0.54);
  canvas.drawArc(outer, -pi / 2, sweep, false, line(0xFFC9A45C, 1.6));
  canvas.drawArc(inner, -pi / 2, -sweep, false, line(0x99C9A45C, 1));

  for (var i = 0; i < 12; i++) {
    final shown = (progress * 12 - i).clamp(0, 1).toDouble();
    if (shown == 0) continue;
    final angle = (i / 12 + turn) * 2 * pi - pi / 2;
    canvas.save();
    canvas.translate(
      centre.dx + cos(angle) * radius * 0.66,
      centre.dy + sin(angle) * radius * 0.66,
    );
    canvas.rotate(angle + pi / 2);
    canvas.scale(radius / 95);
    canvas.drawPath(
      glyphPath(i * 31 + 5),
      line(0, 1.2)..color = const Color(0xFFF2D9A0).withValues(alpha: shown),
    );
    canvas.restore();
  }

  final bloom = radius * 0.46 * (0.2 + 0.8 * progress);
  canvas.drawCircle(centre, bloom, glow(centre, bloom, 0xFFFFE2A3, 0.6 * progress));
  canvas.save();
  canvas.translate(centre.dx, centre.dy);
  canvas.rotate(pi / 4);
  canvas.drawPath(
    starPath(Offset.zero, bloom * 0.55),
    line(0, 1)..color = const Color(0xFFC9A45C).withValues(alpha: progress),
  );
  canvas.restore();
  canvas.drawPath(
    starPath(centre, bloom),
    Paint()..color = const Color(0xFFFFE9BC).withValues(alpha: progress),
  );
}
