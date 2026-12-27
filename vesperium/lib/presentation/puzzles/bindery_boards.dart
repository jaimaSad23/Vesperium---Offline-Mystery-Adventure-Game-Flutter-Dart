import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/puzzles/ink_test_rules.dart';
import 'package:vesperium/domain/puzzles/stitch_path_rules.dart';
import 'package:vesperium/domain/puzzles/strip_order_rules.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/puzzles/board_parts.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Four Inks: a tray of samples against three tests, and a name for each.
class InksBoard extends StatelessWidget {
  const InksBoard({
    required this.view,
    required this.rules,
    required this.chart,
    super.key,
  });

  final BoardView view;
  final InkTestRules rules;

  /// The clue that shows what each ink does.
  final String chart;

  @override
  Widget build(BuildContext context) {
    final details = view.puzzle.details;
    final samples = rules.samples;
    final inks = details.sublist(samples, samples + InkTestRules.chart.length);
    final tests = details.sublist(
      samples + inks.length,
      samples + inks.length + InkTestRules.tests,
    );
    final reactions = details.sublist(samples + inks.length + tests.length);
    return BoardSides(
      leftShare: 3,
      rightShare: 2,
      left: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var sample = 0; sample < samples; sample++) ...[
              Text(
                details[sample],
                style: context.tokens.heading.copyWith(fontSize: 18),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var test = 0; test < tests.length; test++)
                    Expanded(
                      flex: 2,
                      child: _Test(
                        view: view,
                        at: sample * tests.length + test,
                        sample: details[sample],
                        test: tests[test],
                        result: reactions[rules.reaction(sample, test)],
                      ),
                    ),
                  Expanded(
                    flex: 3,
                    child: _InkName(
                      view: view,
                      at: rules.names + sample,
                      sample: details[sample],
                      inks: inks,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: VesperiumSpace.xs),
            ],
          ],
        ),
      ),
      right: BoardText(
        view: view,
        notes: [chart],
        children: [
          GiltButton(
            label: 'Compare with the chart',
            onPressed: () => view.move(rules.answer),
          ),
        ],
      ),
    );
  }
}

class _Test extends StatelessWidget {
  const _Test({
    required this.view,
    required this.at,
    required this.sample,
    required this.test,
    required this.result,
  });

  final BoardView view;
  final int at;
  final String sample;
  final String test;
  final String result;

  @override
  Widget build(BuildContext context) {
    final isMade = view.board[at] == 1;
    final note = context.tokens.note;
    return Padding(
      padding: const EdgeInsets.only(right: VesperiumSpace.xs),
      child: BoardTile(
        key: ValueKey('test $at'),
        label: isMade
            ? '$sample, ${test.toLowerCase()}: $result'
            : 'Test $sample with ${test.toLowerCase()}',
        isDone: isMade,
        padding: const EdgeInsets.all(5),
        onPressed: () => view.move(at),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              test,
              textAlign: TextAlign.center,
              style: note.copyWith(fontSize: 12, height: 1.2),
            ),
            Text(
              isMade ? result : '?',
              textAlign: TextAlign.center,
              style: note.copyWith(
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: VesperiumColors.candlelight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Goes through the names of the inks, one with each touch.
class _InkName extends StatelessWidget {
  const _InkName({
    required this.view,
    required this.at,
    required this.sample,
    required this.inks,
  });

  final BoardView view;
  final int at;
  final String sample;
  final List<String> inks;

  @override
  Widget build(BuildContext context) {
    final name = view.board[at];
    final text = name == 0 ? 'Which ink?' : inks[name - 1];
    return BoardTile(
      key: ValueKey('name $at'),
      label: '$sample is: $text',
      isHeld: name != 0,
      onPressed: () => view.move(at, name % inks.length + 1),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: context.tokens.body,
        ),
      ),
    );
  }
}

/// The Cut Leaf: strips of paper that change places in pairs.
class StripsBoard extends StatefulWidget {
  const StripsBoard({required this.view, required this.rules, super.key});

  final BoardView view;
  final StripOrderRules rules;

  @override
  State<StripsBoard> createState() => _StripsBoardState();
}

class _StripsBoardState extends State<StripsBoard> {
  int? _held;

  void _touch(int place) {
    final held = _held;
    setState(() => _held = held == null ? place : null);
    if (held != null && held != place) widget.view.move(held, place);
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final details = view.puzzle.details;
    return BoardSides(
      leftShare: 9,
      left: SingleChildScrollView(
        child: Column(
          children: [
            for (final (place, strip) in view.board.indexed)
              _Strip(
                key: ValueKey('strip $strip'),
                place: place + 1,
                text: strip == 0 ? details.last : details[strip - 1],
                above: strip == 0 ? 0 : widget.rules.above(strip),
                below: strip == 0 ? 0 : widget.rules.below(strip),
                isGap: strip == 0,
                isHeld: _held == place,
                onPressed: () => _touch(place),
              ),
          ],
        ),
      ),
      right: BoardText(view: view),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({
    required this.place,
    required this.text,
    required this.above,
    required this.below,
    required this.isGap,
    required this.isHeld,
    required this.onPressed,
    super.key,
  });

  final int place;
  final String text;
  final int above;
  final int below;
  final bool isGap;
  final bool isHeld;
  final VoidCallback onPressed;

  static String _nicks(int count) => count == 1 ? '1 nick' : '$count nicks';

  @override
  Widget build(BuildContext context) {
    final marks = [
      if (above > 0) '${_nicks(above)} above',
      if (below > 0) '${_nicks(below)} below',
    ].join(', ');
    final ink = isGap
        ? VesperiumColors.fadedParchment
        : VesperiumColors.darkWood;
    return Semantics(
      button: true,
      selected: isHeld,
      label: 'Place $place: $text $marks',
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: CustomPaint(
          painter: _StripPainter(
            above: above,
            below: below,
            isGap: isGap,
            isHeld: isHeld,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: VesperiumSpace.touchTarget,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Text(
                text,
                style: context.tokens.letter.copyWith(
                  fontSize: 15,
                  height: 1.4,
                  color: ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  const _StripPainter({
    required this.above,
    required this.below,
    required this.isGap,
    required this.isHeld,
  });

  final int above;
  final int below;
  final bool isGap;
  final bool isHeld;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(2, 2, size.width - 2, size.height - 2);
    if (isGap) {
      canvas.drawRect(area, solid(0x33000000));
      canvas.drawRect(area, line(isHeld ? 0xFFF2D9A0 : 0x88C9A45C, 1.4));
      return;
    }
    canvas
      ..drawRect(area.shift(const Offset(1, 3)), solid(0x66000000))
      ..drawRect(area, down(area, [0xFFF5ECD6, 0xFFDCC9A2]));
    // Nicks cut into the edges, near the right.
    for (final (count, y, way) in [
      (above, area.top, 1.0),
      (below, area.bottom, -1.0),
    ]) {
      for (var i = 0; i < count; i++) {
        final x = area.right - 18 - i * 13;
        canvas.drawPath(
          Path()
            ..moveTo(x - 5, y)
            ..lineTo(x, y + way * 9)
            ..lineTo(x + 5, y)
            ..close(),
          solid(0xFF17132A),
        );
      }
    }
    canvas.drawRect(
      area,
      line(isHeld ? 0xFF8E63E8 : 0x665A3F1E, isHeld ? 4 : 1),
    );
  }

  @override
  bool shouldRepaint(_StripPainter oldDelegate) =>
      oldDelegate.above != above ||
      oldDelegate.below != below ||
      oldDelegate.isGap != isGap ||
      oldDelegate.isHeld != isHeld;
}

/// The Sewn Key: one thread through six holes.
class StitchesBoard extends StatelessWidget {
  const StitchesBoard({required this.view, required this.rules, super.key});

  final BoardView view;
  final StitchPathRules rules;

  static const List<MapPlace> _places = [
    (0.24, 0.04),
    (0.76, 0.04),
    (1, 0.5),
    (0.76, 0.96),
    (0.24, 0.96),
    (0, 0.5),
  ];

  static String _letter(int hole) => String.fromCharCode(65 + hole);

  @override
  Widget build(BuildContext context) {
    final board = view.board;
    final thread = board.map(_letter).join(' ');
    return BoardSides(
      left: BoardMap(
        painter: BoardPainter(board, _paintStitches),
        places: _places,
        children: [
          for (var hole = 0; hole < rules.holes; hole++)
            BoardKnob(
              key: ValueKey('hole ${_letter(hole)}'),
              label: [
                'Hole ${_letter(hole)}',
                if (rules.knots.contains(hole)) 'a knot',
                if (board.isNotEmpty && board.last == hole) 'the thread is here',
              ].join(', '),
              text: _letter(hole),
              isLit: board.isEmpty
                  ? rules.knots.contains(hole)
                  : board.last == hole,
              onPressed: () => view.move(hole),
            ),
        ],
      ),
      right: BoardText(
        view: view,
        notes: [
          if (thread.isNotEmpty) 'The thread so far: $thread',
          'Stitches left: '
              '${rules.stitches.length - rules.loosened(board).length}',
        ],
        children: [
          GiltButton(
            label: 'Take back a stitch',
            onPressed: () => view.move(rules.undo),
          ),
        ],
      ),
    );
  }

  void _paintStitches(Canvas canvas, Size size) {
    final leather = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(leather, const Radius.circular(12)),
      down(leather, [0xFF6A3530, 0xFF351A1E]),
    );
    final gone = rules.loosened(view.board);
    Offset at(int hole) => BoardMap.at(_places[hole], size, knobSize);
    for (final (a, b) in rules.stitches) {
      final isGone = gone.contains(a < b ? (a, b) : (b, a));
      final from = at(a);
      final to = at(b);
      if (isGone) {
        // Only the holes of the needle are left.
        for (var i = 1; i < 12; i++) {
          canvas.drawCircle(
            Offset.lerp(from, to, i / 12)!,
            1.8,
            solid(0xFF17090C),
          );
        }
      } else {
        canvas.drawLine(from, to, line(0xFF1D0E10, 9));
        canvas.drawLine(from, to, line(0xFFE6D3A8, 5));
        canvas.drawLine(from, to, line(0x66FFFFFF, 1.4));
      }
    }
  }
}
