import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/art/ornament_art.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Paints with a function that depends only on the size.
class ArtPainter extends CustomPainter {
  const ArtPainter(this.draw);

  final void Function(Canvas canvas, Size size) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(ArtPainter oldDelegate) => oldDelegate.draw != draw;
}

/// A gilded panel, or a sheet of old [paper].
class OrnateFrame extends StatelessWidget {
  const OrnateFrame({
    required this.child,
    this.paper = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
    super.key,
  });

  final Widget child;
  final bool paper;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: ArtPainter(paper ? paintPaper : paintPanel),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// The broken wax seal on the invitation.
class WaxSeal extends StatelessWidget {
  const WaxSeal({this.size = 76, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: const ArtPainter(paintSeal),
    );
  }
}

/// A fading gold line with a star at its centre.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({this.width = 240, super.key});

  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, 16),
      painter: const ArtPainter(_paintDivider),
    );
  }
}

void _paintDivider(Canvas canvas, Size size) {
  const gold = VesperiumColors.antiqueGold;
  final clear = gold.withValues(alpha: 0);
  final middle = size.center(Offset.zero);
  final rule = Rect.fromLTWH(0, middle.dy - 0.6, size.width, 1.2);
  canvas
    ..drawRect(
      rule,
      Paint()
        ..shader = LinearGradient(
          colors: [clear, gold, clear, clear, gold, clear],
          stops: const [0, 0.41, 0.45, 0.55, 0.59, 1],
        ).createShader(rule),
    )
    ..drawPath(starPath(middle, 8), Paint()..color = gold)
    ..drawPath(starPath(middle.translate(-18, 0), 3), Paint()..color = gold)
    ..drawPath(starPath(middle.translate(18, 0), 3), Paint()..color = gold);
}

/// A star that appears beside a menu line when it is chosen.
class MenuStar extends StatelessWidget {
  const MenuStar({required this.lit, super.key});

  final bool lit;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: VesperiumMotion.press,
      opacity: lit ? 1 : 0,
      child: const CustomPaint(
        size: Size.square(16),
        painter: ArtPainter(_paintMenuStar),
      ),
    );
  }
}

void _paintMenuStar(Canvas canvas, Size size) => canvas.drawPath(
  starPath(size.center(Offset.zero), 7),
  Paint()..color = VesperiumColors.candlelight,
);
