import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/puzzles/clock_rules.dart';
import 'package:vesperium/domain/puzzles/linked_lamps_rules.dart';
import 'package:vesperium/domain/puzzles/page_diff_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/art/ornament_art.dart';
import 'package:vesperium/presentation/art/puzzle_art.dart';
import 'package:vesperium/presentation/common/medallion_button.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/room_cover.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/puzzles/clock_board.dart';
import 'package:vesperium/presentation/puzzles/lamps_board.dart';
import 'package:vesperium/presentation/puzzles/page_board.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The frame around every puzzle: its title, the journal, hints, starting
/// over and closing. The board inside depends on the kind of rules.
class PuzzlePanel extends StatefulWidget {
  const PuzzlePanel({
    required this.game,
    required this.puzzle,
    required this.onSolved,
    required this.onJournal,
    required this.onHints,
    required this.onClose,
    super.key,
  });

  final GameController game;
  final Puzzle puzzle;
  final ValueChanged<Transition> onSolved;
  final VoidCallback onJournal;
  final VoidCallback onHints;
  final VoidCallback onClose;

  @override
  State<PuzzlePanel> createState() => _PuzzlePanelState();
}

class _PuzzlePanelState extends State<PuzzlePanel> {
  /// What the puzzle answered to the last move, if anything.
  String? _reply;

  void _play(PuzzleMove move) {
    final result = widget.game.perform(PlayMove(widget.puzzle.id, move));
    if (!result.isAllowed) return;
    final isSolved = result.solved != null;
    unawaited(
      isSolved
          ? HapticFeedback.mediumImpact()
          : HapticFeedback.selectionClick(),
    );
    setState(() => _reply = isSolved ? null : result.text);
    if (isSolved) widget.onSolved(result);
  }

  void _startOver() {
    widget.game.perform(ResetPuzzle(widget.puzzle.id));
    setState(() => _reply = null);
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = widget.puzzle;
    final progress = widget.game.state.puzzles[puzzle.id]!;
    final board = progress.board;
    final isPaper = puzzle.rules is PageDiffRules;
    return RoomCover(
      onTouched: widget.onClose,
      shade: 0.8,
      maxWidth: 940,
      child: GestureDetector(
        onTap: () {},
        excludeFromSemantics: true,
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: ArtPainter(isPaper ? paintJournal : paintPanel),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(44, 18, 44, 26),
                child: Column(
                  children: [
                    _header(context, isPaper),
                    const SizedBox(height: VesperiumSpace.xs),
                    Expanded(
                      child: switch (puzzle.rules) {
                        final ClockRules _ => ClockBoard(
                          board: board,
                          objective: puzzle.objective,
                          reply: _reply,
                          onMove: _play,
                        ),
                        final LinkedLampsRules _ => LampsBoard(
                          board: board,
                          objective: puzzle.objective,
                          painting: widget.game.clue('C09'),
                          onMove: _play,
                        ),
                        final PageDiffRules rules => PageBoard(
                          rules: rules,
                          board: board,
                          objective: puzzle.objective,
                          reply: _reply,
                          onMove: _play,
                        ),
                        _ => const SizedBox.shrink(),
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (progress.isSolved && !reduceMotionOf(context))
              const Positioned.fill(child: IgnorePointer(child: _SolvedLight())),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool isPaper) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                widget.puzzle.title,
                style: context.tokens.title.copyWith(
                  color: isPaper ? VesperiumColors.darkWood : null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: VesperiumSpace.m),
        MedallionButton(
          icon: Icons.menu_book,
          tooltip: 'Look in the journal',
          onPressed: widget.onJournal,
        ),
        MedallionButton(
          icon: Icons.lightbulb_outline,
          tooltip: 'Hints for this puzzle',
          onPressed: widget.onHints,
        ),
        MedallionButton(
          icon: Icons.restart_alt,
          tooltip: 'Start over',
          onPressed: _startOver,
        ),
        MedallionButton(
          icon: Icons.close,
          tooltip: 'Close puzzle',
          onPressed: widget.onClose,
        ),
      ],
    );
  }
}

class _SolvedLight extends StatelessWidget {
  const _SolvedLight();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: VesperiumMotion.solved,
      builder: (context, progress, child) =>
          CustomPaint(painter: _SolvedPainter(progress)),
    );
  }
}

class _SolvedPainter extends CustomPainter {
  const _SolvedPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) => paintSolved(canvas, size, progress);

  @override
  bool shouldRepaint(_SolvedPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
