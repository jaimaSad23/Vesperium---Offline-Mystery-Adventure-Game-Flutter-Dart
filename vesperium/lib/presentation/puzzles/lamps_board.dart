import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/presentation/art/puzzle_art.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/journal/clue_picture.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The Shared Lamps: a row of lamps on one gas pipe, below the painting that
/// shows how they should burn.
class LampsBoard extends StatelessWidget {
  const LampsBoard({
    required this.board,
    required this.objective,
    required this.painting,
    required this.onMove,
    super.key,
  });

  final List<int> board;
  final String objective;
  final Clue painting;
  final ValueChanged<PuzzleMove> onMove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(objective, style: tokens.body),
                        const SizedBox(height: VesperiumSpace.s),
                        Text(painting.text, style: tokens.note),
                      ],
                    ),
                  ),
                  const SizedBox(width: VesperiumSpace.m),
                  CluePicture(clue: painting, width: 176),
                ],
              ),
            ),
          ),
          SizedBox(
            height: min(190, constraints.maxHeight * 0.55),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, lamp) in board.indexed)
                  Expanded(
                    child: _Lamp(
                      number: i + 1,
                      isLit: lamp == 1,
                      onPressed: () => onMove(PuzzleMove(i)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Lamp extends StatelessWidget {
  const _Lamp({
    required this.number,
    required this.isLit,
    required this.onPressed,
  });

  final int number;
  final bool isLit;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Lamp $number, ${isLit ? 'lit' : 'dark'}',
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        key: ValueKey('lamp $number'),
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: isLit ? 1 : 0),
          duration: reduceMotionOf(context)
              ? Duration.zero
              : VesperiumMotion.lamp,
          builder: (context, light, child) =>
              CustomPaint(painter: _LampPainter(light), child: child),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: context.tokens.note.copyWith(
                color: isLit
                    ? VesperiumColors.candlelight
                    : VesperiumColors.fadedParchment,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LampPainter extends CustomPainter {
  const _LampPainter(this.light);

  final double light;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPuzzleLamp(canvas, Size(size.width, size.height - 12), light);

  @override
  bool shouldRepaint(_LampPainter oldDelegate) => oldDelegate.light != light;
}
