import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// What every board is given: the puzzle, how it stands, and the way to make
/// a move.
final class BoardView {
  const BoardView({
    required this.puzzle,
    required this.board,
    required this.reply,
    required this.onMove,
  });

  final Puzzle puzzle;
  final List<int> board;

  /// What the puzzle answered to the last move, if anything.
  final String? reply;
  final ValueChanged<PuzzleMove> onMove;

  void move(int target, [int value = 0]) => onMove(PuzzleMove(target, value));
}

/// A scrolling column: the objective, the reply, then [children].
class BoardText extends StatelessWidget {
  const BoardText({
    required this.view,
    this.notes = const [],
    this.children = const [],
    super.key,
  });

  final BoardView view;

  /// Evidence worth having in sight.
  final List<String> notes;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(view.puzzle.objective, style: tokens.body),
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(top: VesperiumSpace.xs),
              child: Text(note, style: tokens.note),
            ),
          BoardReply(view.reply),
          const SizedBox(height: VesperiumSpace.s),
          ...children,
        ],
      ),
    );
  }
}

/// The puzzle's answer to a move, read aloud when it changes.
class BoardReply extends StatelessWidget {
  const BoardReply(this.reply, {super.key});

  final String? reply;

  @override
  Widget build(BuildContext context) {
    final reply = this.reply;
    if (reply == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: VesperiumSpace.s),
      child: Semantics(
        liveRegion: true,
        child: Text(
          reply,
          style: context.tokens.body.copyWith(
            color: VesperiumColors.candlelight,
          ),
        ),
      ),
    );
  }
}

/// Something on a board that can be touched, and perhaps held.
class BoardTile extends StatelessWidget {
  const BoardTile({
    required this.label,
    required this.onPressed,
    required this.child,
    this.isHeld = false,
    this.isDone = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    super.key,
  });

  /// What a screen reader says.
  final String label;
  final VoidCallback? onPressed;
  final Widget child;

  /// Whether it has been picked up and waits for a second touch.
  final bool isHeld;

  /// Whether it is settled.
  final bool isDone;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onPressed != null,
      selected: isHeld,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: VesperiumMotion.press,
          constraints: const BoxConstraints(
            minWidth: VesperiumSpace.touchTarget,
            minHeight: VesperiumSpace.touchTarget,
          ),
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: isHeld
                ? VesperiumColors.violetLight.withValues(alpha: 0.38)
                : isDone
                ? VesperiumColors.antiqueGold.withValues(alpha: 0.2)
                : VesperiumColors.midnight.withValues(alpha: 0.7),
            border: Border.all(
              width: isHeld ? 2.4 : 1,
              color: isHeld
                  ? VesperiumColors.candlelight
                  : VesperiumColors.antiqueGold.withValues(
                      alpha: isDone ? 1 : 0.55,
                    ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A place on a [BoardMap], as a part of its width and height.
typedef MapPlace = (double x, double y);

/// Widgets laid over a drawing, each centred on its place.
class BoardMap extends StatelessWidget {
  const BoardMap({
    required this.painter,
    required this.places,
    required this.children,
    super.key,
  });

  final CustomPainter painter;
  final List<MapPlace> places;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: painter,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (i, child) in children.indexed)
            Align(
              alignment: Alignment(places[i].$1 * 2 - 1, places[i].$2 * 2 - 1),
              child: child,
            ),
        ],
      ),
    );
  }

  /// The centre of [place] on a drawing of [size], for a child of [child].
  static Offset at(MapPlace place, Size size, Size child) => Offset(
    child.width / 2 + place.$1 * (size.width - child.width),
    child.height / 2 + place.$2 * (size.height - child.height),
  );
}

/// The size of a round button on a [BoardMap].
const Size knobSize = Size.square(VesperiumSpace.touchTarget);

/// A round brass button with a letter or figure on it.
class BoardKnob extends StatelessWidget {
  const BoardKnob({
    required this.label,
    required this.text,
    required this.onPressed,
    this.isLit = false,
    super.key,
  });

  final String label;
  final String text;
  final VoidCallback? onPressed;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onPressed != null,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox.fromSize(
          size: knobSize,
          child: CustomPaint(
            painter: _KnobPainter(isLit: isLit),
            child: Center(
              child: Text(
                text,
                textScaler: TextScaler.noScaling,
                style: context.tokens.heading.copyWith(
                  fontSize: 19,
                  height: 1.1,
                  color: isLit
                      ? VesperiumColors.midnight
                      : VesperiumColors.candlelight,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KnobPainter extends CustomPainter {
  const _KnobPainter({required this.isLit});

  final bool isLit;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.width / 2 - 5;
    if (isLit) {
      canvas.drawCircle(
        centre,
        radius * 1.7,
        glow(centre, radius * 1.7, 0xFFFFD890, 0.6),
      );
    }
    final face = Rect.fromCircle(center: centre, radius: radius);
    canvas
      ..drawCircle(centre, radius, down(face, [0xFFF2D08A, 0xFF7A5528]))
      ..drawCircle(
        centre,
        radius - 2.6,
        solid(isLit ? 0xFFFFE2A3 : 0xFF17132A),
      );
  }

  @override
  bool shouldRepaint(_KnobPainter oldDelegate) => oldDelegate.isLit != isLit;
}

/// Paints with [draw] whenever [board] has changed.
class BoardPainter extends CustomPainter {
  BoardPainter(this.board, this.draw);

  final List<int> board;
  final void Function(Canvas canvas, Size size) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(BoardPainter oldDelegate) => oldDelegate.board != board;
}

/// The board on the left and its text on the right.
class BoardSides extends StatelessWidget {
  const BoardSides({
    required this.left,
    required this.right,
    this.leftShare = 6,
    this.rightShare = 5,
    super.key,
  });

  final Widget left;
  final Widget right;
  final int leftShare;
  final int rightShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: leftShare, child: left),
        const SizedBox(width: VesperiumSpace.m),
        Expanded(flex: rightShare, child: right),
      ],
    );
  }
}
