import 'dart:math';
import 'dart:ui';

import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';

/// Small wrong things that happen in each room, once or twice in a loop.
///
/// They are never needed to solve anything, and the game never mentions them.
/// At [t] 0, where the scene rests with reduced motion, none is showing.

const double _turn = 2 * pi;

/// Someone walks past the Vestibule's fanlight, outside, on the upper floor.
void vestibuleMystery(Canvas canvas, double t) {
  final shown = swell(t, 0.3, 0.44);
  if (shown > 0) {
    canvas.save();
    canvas.clipPath(
      Path()
        ..moveTo(866, 354)
        ..arcTo(
          Rect.fromCircle(center: const Offset(1000, 354), radius: 134),
          pi,
          pi,
          false,
        )
        ..close(),
    );
    final x = 850 + (t - 0.3) / 0.14 * 300;
    visitor(canvas, x, 424, 0.78, min(1.0, shown * 2) * 0.8);
    canvas.restore();
  }
  // The last portrait's plaque catches a light that is not there.
  final glint = swell(t, 0.7, 0.78);
  if (glint > 0) {
    shine(canvas, const Offset(754, 283), 60, 0xFFFFE2A3, glint * 0.8);
  }
}

/// A reader crosses the gallery, and a lamp remembers being lit.
void readingRoomMystery(Canvas canvas, double t) {
  final shown = swell(t, 0.26, 0.56);
  if (shown > 0) {
    final x = 250 + (t - 0.26) / 0.3 * 520;
    visitor(canvas, x, 316, 0.5, min(1.0, shown * 3) * 0.78);
  }
  final lamp = swell(t, 0.7, 0.82);
  if (lamp > 0) {
    shine(canvas, const Offset(1011, 676), 120, 0xFF8FF0C8, lamp * 0.7);
    shine(canvas, const Offset(1011, 664), 34, 0xFFFFFFFF, lamp * 0.7);
  }
}

/// A drawer slides open by itself, and something in it glows.
void catalogueRoomMystery(Canvas canvas, double t) {
  final open = min(1.0, swell(t, 0.34, 0.58) * 1.8);
  if (open <= 0) return;
  final front = Rect.fromLTWH(1129, 270 + open * 15, 62, 35);
  canvas.drawRect(const Rect.fromLTWH(1129, 270, 62, 35), solid(0xFF05070F));
  shine(canvas, const Offset(1160, 268), 120, 0xFFB48CFF, open * 0.7);
  sheet(
    canvas,
    Rect.fromLTWH(1142, 262 - open * 24, 36, 34),
    2,
    sin(t * _turn * 6) * 0.05,
  );
  canvas.drawRect(front, down(front, [0xFF9A6438, 0xFF5A3626]));
  canvas.drawRect(
    Rect.fromLTWH(1145, front.top + 8, 30, 11),
    solid(0xFFE6D7B2),
  );
  canvas.drawCircle(Offset(1160, front.top + 27), 3, solid(0xFFE6C079));
}

/// A shadow stands by the stove, and the missing cups are back for a moment.
void binderyMystery(Canvas canvas, double t) {
  final shadow = swell(t, 0.2, 0.4);
  if (shadow > 0) {
    final waver = 1 + 0.02 * sin(t * _turn * 53);
    visitor(canvas, 1430, 702, 1.62 * waver, shadow * 0.42);
  }
  final cups = swell(t, 0.56, 0.74);
  if (cups <= 0) return;
  for (var i = 0; i < 2; i++) {
    final x = 1304.0 + (i == 0 ? 2 : 5) * 35;
    final cup = Rect.fromLTRB(x - 14, 268, x + 14, 302);
    final ghost = const Color(0xFFA9C8FF).withValues(alpha: cups * 0.6);
    canvas.drawCircle(Offset(x, 266), 8, line(0, 3)..color = ghost);
    canvas.drawRect(cup, line(0, 2)..color = ghost);
    shine(canvas, Offset(x, 284), 44, 0xFF7AA8E8, cups * 0.5);
  }
}

/// The untouched tea still steams, and the ferry's lights come on.
void studyMystery(Canvas canvas, double t) {
  for (var i = 0; i < 3; i++) {
    final life = (t * 9 + i / 3) % 1;
    if (t == 0) break;
    final x = 668 + sin((life + i * 0.3) * _turn) * 7;
    canvas.drawPath(
      Path()
        ..moveTo(x, 598 - life * 60)
        ..quadraticBezierTo(x + 9, 584 - life * 60, x, 570 - life * 60)
        ..quadraticBezierTo(x - 9, 556 - life * 60, x, 542 - life * 60),
      line(0, 3)
        ..color = const Color(0xFFE6ECFF).withValues(
          alpha: 0.3 * sin(life * pi),
        ),
    );
  }
  final lights = swell(t, 0.36, 0.62);
  if (lights <= 0) return;
  for (var i = 0; i < 7; i++) {
    final at = Offset(1324.0 + i * 26, 532);
    final isLost = i == 4;
    shine(
      canvas,
      at,
      isLost ? 60 : 20,
      isLost ? 0xFFB48CFF : 0xFFFFC870,
      lights * (isLost ? 0.9 : 0.6),
    );
  }
}

final List<Path> _words = List.generate(12, (i) => glyphPath(i * 31 + 5));

/// Words leave the Keeper's book for the gap on the shelf.
void seventhFloorMystery(Canvas canvas, double t) {
  if (t == 0) return;
  for (var i = 0; i < 26; i++) {
    final life = (t * 5 + i / 26) % 1;
    final sway = sin((life * 2 + i * 0.31) * _turn) * 26 * (1 - life);
    final x = 556 + (1000 - 556) * life * life + sway;
    final y = 556 - 246 * sin(life * pi / 2);
    final strength = sin(life * pi);
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(sin(life * _turn + i) * 0.7);
    canvas.scale(1.2 + life * 0.8);
    final tint = Color.lerp(
      const Color(0xFFFFF0CC),
      const Color(0xFFB48CFF),
      life,
    )!;
    canvas.drawPath(
      _words[i % 12],
      line(0, 4)..color = tint.withValues(alpha: strength * 0.25),
    );
    canvas.drawPath(
      _words[i % 12],
      line(0, 1.2)..color = tint.withValues(alpha: strength * 0.9),
    );
    canvas.restore();
  }
  // The gap breathes in.
  final breath = 0.5 + 0.5 * sin(t * _turn * 7);
  canvas.save();
  canvas.translate(1000, 300);
  canvas.scale(0.34, 1);
  shine(canvas, Offset.zero, 190, 0xFFC9A8FF, 0.24 + breath * 0.3);
  canvas.restore();
}

/// Low mist over the floor of any room.
void paintMist(Canvas canvas, double t, int colour) {
  for (var i = 0; i < 6; i++) {
    final sway = sin((t * (1 + i % 2) + i * 0.17) * _turn) * 110;
    canvas.save();
    canvas.translate(120.0 + i * 352 + sway, 884);
    canvas.scale(1, 0.19);
    canvas.drawCircle(
      Offset.zero,
      360,
      glow(Offset.zero, 360, colour, 0.2),
    );
    canvas.restore();
  }
}

/// Dark drapery and drifting lights between the player and the room.
void paintForeground(Canvas canvas, double t) {
  for (var i = 0; i < 2; i++) {
    canvas.save();
    if (i == 1) {
      canvas.translate(2000, 0);
      canvas.scale(-1, 1);
    }
    final reach = 52 + sin(t * _turn * 2 + i) * 5;
    const cloth = Rect.fromLTRB(-60, 0, 230, 900);
    canvas.drawPath(
      Path()
        ..moveTo(-80, -10)
        ..lineTo(reach + 96, -10)
        ..quadraticBezierTo(reach + 40, 250, reach - 40, 420)
        ..quadraticBezierTo(reach - 70, 640, reach - 30, 910)
        ..lineTo(-80, 910)
        ..close(),
      across(cloth, [0xF004050B, 0xC80B0817, 0x70140E26]),
    );
    canvas.restore();
  }
  for (var i = 0; i < 7; i++) {
    final x = (i * 331 % 2000) + sin((t * 2 + i * 0.21) * _turn) * 60;
    final y = 140 + (i * 197 % 640) + cos((t * 3 + i * 0.37) * _turn) * 40;
    final at = Offset(x, y);
    final light = 0.05 + 0.05 * sin((t * 5 + i * 0.13) * _turn);
    canvas.drawCircle(
      at,
      36.0 + i % 3 * 16,
      glow(at, 36.0 + i % 3 * 16, 0xFFFFE2A3, light),
    );
  }
}

/// A burst of light where the player touched. [progress] runs from 0 to 1.
void paintTouch(Canvas canvas, Offset at, double progress) {
  final fade = 1 - progress;
  canvas.drawCircle(
    at,
    10 + progress * 34,
    line(0, 1.6)
      ..color = const Color(0xFFF2D9A0).withValues(alpha: fade * 0.8),
  );
  canvas.drawCircle(at, 30, glow(at, 30, 0xFFFFE2A3, fade * 0.6));
  for (var i = 0; i < 8; i++) {
    final angle = i * pi / 4 + 0.3;
    final reach = 8 + 40 * sin(progress * pi / 2);
    canvas.drawPath(
      starPath(
        at.translate(cos(angle) * reach, sin(angle) * reach),
        (i.isEven ? 5.0 : 3.4) * fade,
      ),
      Paint()..color = const Color(0xFFFFF3D0).withValues(alpha: fade),
    );
  }
}
