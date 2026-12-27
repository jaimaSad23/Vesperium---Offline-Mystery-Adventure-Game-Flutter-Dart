import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/puzzles/clock_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/presentation/art/puzzle_art.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The Stopped Clock. The hands can be dragged, or moved with buttons.
class ClockBoard extends StatefulWidget {
  const ClockBoard({
    required this.board,
    required this.objective,
    required this.reply,
    required this.onMove,
    super.key,
  });

  final List<int> board;
  final String objective;
  final String? reply;
  final ValueChanged<PuzzleMove> onMove;

  @override
  State<ClockBoard> createState() => _ClockBoardState();
}

class _ClockBoardState extends State<ClockBoard> {
  int _dragged = ClockRules.minuteHand;

  double get _hour => widget.board[0] + widget.board[1] / ClockRules.positions;

  /// How far round the face [point] lies, in twelfths from the top.
  static double _twelfths(Offset point, double side) {
    final from = point - Offset(side / 2, side / 2);
    final turn = atan2(from.dx, -from.dy) / (2 * pi);
    return (turn % 1) * ClockRules.positions;
  }

  static double _apart(double a, double b) {
    final gap = (a - b).abs() % ClockRules.positions;
    return min(gap, ClockRules.positions - gap);
  }

  /// Takes hold of whichever hand is nearer.
  void _grasp(Offset point, double side) {
    final at = _twelfths(point, side);
    final minute = widget.board[1].toDouble();
    _dragged = _apart(at, _hour) < _apart(at, minute)
        ? ClockRules.hourHand
        : ClockRules.minuteHand;
  }

  void _drag(Offset point, double side) {
    final at = _twelfths(point, side);
    final part = widget.board[1] / ClockRules.positions;
    final wanted = _dragged == ClockRules.hourHand ? at - part : at;
    _set(_dragged, wanted.round());
  }

  void _set(int hand, int value) {
    final position = value % ClockRules.positions;
    if (position != widget.board[hand]) {
      widget.onMove(PuzzleMove(hand, position));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final time = ClockRules.timeOn(widget.board);
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = constraints.maxWidth;
                  return GestureDetector(
                    key: const ValueKey('clock face'),
                    excludeFromSemantics: true,
                    onPanDown: (it) => _grasp(it.localPosition, side),
                    onPanUpdate: (it) => _drag(it.localPosition, side),
                    child: CustomPaint(
                      painter: _ClockPainter(_hour, widget.board[1] * 5),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: VesperiumSpace.l),
        Expanded(
          flex: 6,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.objective, style: tokens.body),
                const SizedBox(height: VesperiumSpace.s),
                Semantics(
                  liveRegion: true,
                  label: 'The clock shows $time',
                  excludeSemantics: true,
                  child: Text(
                    time,
                    style: tokens.title.copyWith(
                      color: VesperiumColors.candlelight,
                    ),
                  ),
                ),
                _HandButtons(
                  name: 'Hour',
                  onStep: (step) =>
                      _set(ClockRules.hourHand, widget.board[0] + step),
                ),
                _HandButtons(
                  name: 'Minute',
                  onStep: (step) =>
                      _set(ClockRules.minuteHand, widget.board[1] + step),
                ),
                const SizedBox(height: VesperiumSpace.s),
                GiltButton(
                  label: 'Release the pendulum',
                  onPressed: () =>
                      widget.onMove(const PuzzleMove(ClockRules.pendulum)),
                ),
                if (widget.reply case final reply?)
                  Padding(
                    padding: const EdgeInsets.only(top: VesperiumSpace.s),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        reply,
                        style: tokens.body.copyWith(
                          color: VesperiumColors.candlelight,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HandButtons extends StatelessWidget {
  const _HandButtons({required this.name, required this.onStep});

  final String name;
  final ValueChanged<int> onStep;

  Widget _button(String tooltip, IconData icon, int step) => IconButton(
    tooltip: tooltip,
    color: VesperiumColors.antiqueGold,
    constraints: const BoxConstraints(
      minWidth: VesperiumSpace.touchTarget,
      minHeight: VesperiumSpace.touchTarget,
    ),
    onPressed: () => onStep(step),
    icon: Icon(icon),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _button('$name hand back', Icons.remove, -1),
        SizedBox(
          width: 92,
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(name, style: context.tokens.heading),
            ),
          ),
        ),
        _button('$name hand forward', Icons.add, 1),
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter(this.hour, this.minute);

  final double hour;
  final int minute;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPuzzleClock(canvas, size, hour, minute.toDouble());

  @override
  bool shouldRepaint(_ClockPainter oldDelegate) =>
      oldDelegate.hour != hour || oldDelegate.minute != minute;
}
