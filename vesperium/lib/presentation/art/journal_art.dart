import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';

/// The open journal: leather, gold tooling, and two old pages.

/// The margin of leather around the pages, and half the width of the gutter.
const double journalMargin = 13;
const double journalGutter = 16;

void paintJournal(Canvas canvas, Size size) {
  final cover = RRect.fromRectAndRadius(
    Offset.zero & size,
    const Radius.circular(14),
  );
  canvas.drawRRect(cover.shift(const Offset(0, 8)), solid(0x99000000));
  canvas.drawRRect(
    cover,
    down(Offset.zero & size, [0xFF4A2A52, 0xFF2A1636, 0xFF170C20]),
  );
  canvas.drawRRect(cover.deflate(4), line(0xFFC9A45C, 1.4));
  for (var i = 0; i < 4; i++) {
    final at = Offset(
      i.isEven ? 11 : size.width - 11,
      i < 2 ? 11 : size.height - 11,
    );
    canvas.drawCircle(at, 9, solid(0xFF8A6838));
    canvas.drawPath(starPath(at, 8), solid(0xFFFFE9BC));
  }

  // The edges of the pages beneath, then the two that are open.
  final paper = Rect.fromLTRB(
    journalMargin,
    journalMargin,
    size.width - journalMargin,
    size.height - journalMargin,
  );
  for (var i = 3; i > 0; i--) {
    canvas.drawRect(
      paper.inflate(i * 1.6),
      solid(i.isEven ? 0xFFB59C6C : 0xFFD9C69C),
    );
  }
  canvas.drawRect(paper, down(paper, [0xFFF5ECD6, 0xFFEADFC8, 0xFFDCC9A2]));
  _stains(canvas, paper);

  // The gutter, where the pages fall into the binding.
  final middle = size.width / 2;
  final fold = Rect.fromLTRB(middle - 58, paper.top, middle + 58, paper.bottom);
  canvas.drawRect(
    fold,
    across(fold, [0x00301C10, 0x30301C10, 0x78301C10, 0x30301C10, 0x00301C10]),
  );
  for (var i = 0; i < 2; i++) {
    final page = Rect.fromLTRB(
      i == 0 ? paper.left + 7 : middle + 9,
      paper.top + 7,
      i == 0 ? middle - 9 : paper.right - 7,
      paper.bottom - 7,
    );
    canvas.drawRect(page, line(0x4D7A5528, 1));
  }
}

void _stains(Canvas canvas, Rect paper) {
  final random = Random(41);
  canvas.save();
  canvas.clipRect(paper);
  for (var i = 0; i < 12; i++) {
    final at = Offset(
      paper.left + random.nextDouble() * paper.width,
      paper.top + random.nextDouble() * paper.height,
    );
    final radius = 26 + random.nextDouble() * 80;
    canvas.drawCircle(at, radius, glow(at, radius, 0xFFA5824A, 0.13));
  }
  // Writing that has almost sunk into the paper.
  for (var i = 0; i < 40; i++) {
    canvas.save();
    canvas.translate(
      paper.left + random.nextDouble() * paper.width,
      paper.top + random.nextDouble() * paper.height,
    );
    canvas.rotate((random.nextDouble() - 0.5) * 0.8);
    canvas.scale(1.6 + random.nextDouble() * 2);
    canvas.drawPath(glyphPath(random.nextInt(400)), line(0x146E4A8A, 0.9));
    canvas.restore();
  }
  canvas.drawRect(paper, line(0x40613F18, 14));
  canvas.restore();
}

/// A silk ribbon that marks a section. The open one hangs lower.
void paintRibbon(Canvas canvas, Size size, int colour) {
  final area = Offset.zero & size;
  final silk = Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(size.width / 2, size.height - 7)
    ..lineTo(0, size.height)
    ..close();
  canvas.drawPath(silk.shift(const Offset(1, 3)), solid(0x66000000));
  canvas.drawPath(silk, solid(colour));
  canvas.drawPath(
    silk,
    across(area, [0x40000000, 0x26FFFFFF, 0x00000000, 0x40000000]),
  );
  canvas.drawPath(silk, line(0x99E4C27C, 1));
}

/// The hand-ruled border around a pasted picture.
void paintPictureEdge(Canvas canvas, Size size) {
  final area = Offset.zero & size;
  canvas.drawRect(area.deflate(0.8), line(0xFF5A3F1E, 1.6));
  canvas.drawRect(area.deflate(4), line(0x995A3F1E, 0.8));
  for (var i = 0; i < 4; i++) {
    final x = i.isEven ? 1.0 : -1.0;
    final y = i < 2 ? 1.0 : -1.0;
    canvas.save();
    canvas.translate(x > 0 ? 0 : size.width, y > 0 ? 0 : size.height);
    canvas.scale(x, y);
    canvas.drawPath(
      Path()
        ..moveTo(-2, -2)
        ..lineTo(15, -2)
        ..lineTo(-2, 15)
        ..close(),
      solid(0xFF8A6838),
    );
    canvas.restore();
  }
}

/// A thread drawn between two pinned clues, ending in a star of light.
void paintThread(Canvas canvas, Size size, double progress) {
  final from = Offset(size.width * 0.22, size.height * 0.4);
  final to = Offset(size.width * 0.78, size.height * 0.4);
  final sag = Offset(size.width / 2, size.height * 0.94);
  final reach = min(1.0, progress * 1.6);
  final thread = Path()..moveTo(from.dx, from.dy);
  for (var i = 1; i <= 40; i++) {
    final t = i / 40 * reach;
    final left = 1 - t;
    thread.lineTo(
      from.dx * left * left + sag.dx * 2 * left * t + to.dx * t * t,
      from.dy * left * left + sag.dy * 2 * left * t + to.dy * t * t,
    );
  }
  canvas.drawPath(thread, line(0x40000000, 5));
  canvas.drawPath(thread, line(0xFFA8324A, 2.6));
  canvas.drawPath(thread, line(0x66FFC0C8, 0.9));
  for (final pin in [from, to]) {
    canvas.drawCircle(pin.translate(1, 2), 6, solid(0x66000000));
    canvas.drawCircle(pin, 6, solid(0xFFC9A45C));
    canvas.drawCircle(pin.translate(-1.6, -1.8), 2, solid(0xFFFFF3D0));
  }
  final bloom = ((progress - 0.6) / 0.4).clamp(0, 1).toDouble();
  if (bloom <= 0) return;
  final middle = Offset(size.width / 2, size.height * 0.67);
  canvas.drawCircle(middle, 60, glow(middle, 60, 0xFF8E63E8, bloom * 0.6));
  canvas.drawPath(starPath(middle, 20 * bloom), solid(0xFF6B4CB4));
  canvas.drawPath(starPath(middle, 13 * bloom), solid(0xFFF6E7FF));
}

/// A gilded button face with a dark centre.
void paintMedallion(Canvas canvas, Size size) {
  final centre = size.center(Offset.zero);
  final radius = size.width / 2 - 2;
  canvas.drawCircle(centre.translate(0, 2), radius, solid(0x80000000));
  final face = Rect.fromCircle(center: centre, radius: radius);
  canvas.drawCircle(centre, radius, down(face, [0xFFF2D08A, 0xFF7A5528]));
  canvas.drawCircle(centre, radius - 2.4, solid(0xFF120E1E));
  canvas.drawCircle(
    centre,
    radius - 3,
    glow(centre, radius, 0xFF6E5A8A, 0.7),
  );
  for (var i = 0; i < 8; i++) {
    final angle = i * pi / 4;
    canvas.drawCircle(
      centre.translate(cos(angle) * (radius - 1), sin(angle) * (radius - 1)),
      1.3,
      solid(0xFFFFF3D0),
    );
  }
}
