import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/puzzles/seating_rules.dart';
import 'package:vesperium/domain/puzzles/stair_route_rules.dart';
import 'package:vesperium/domain/puzzles/testimony_rules.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/puzzles/board_parts.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The Seating of the Evenmere: seven seats above, six statements below.
class SeatsBoard extends StatefulWidget {
  const SeatsBoard({required this.view, required this.rules, super.key});

  final BoardView view;
  final SeatingRules rules;

  @override
  State<SeatsBoard> createState() => _SeatsBoardState();
}

class _SeatsBoardState extends State<SeatsBoard> {
  /// The passenger waiting for a seat, from 1, or 0.
  int _held = 0;

  void _touchSeat(int seat) {
    final view = widget.view;
    if (_held != 0) {
      view.move(seat, _held);
      setState(() => _held = 0);
    } else if (view.board[seat] != 0) {
      setState(() => _held = view.board[seat]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final tokens = context.tokens;
    final count = widget.rules.passengers;
    final names = view.puzzle.details.sublist(0, count);
    final statements = view.puzzle.details.sublist(count);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (seat, who) in view.board.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: BoardTile(
                    key: ValueKey('seat ${seat + 1}'),
                    label:
                        'Seat ${seat + 1}: '
                        '${who == 0 ? 'empty' : names[who - 1]}',
                    isHeld: who != 0 && who == _held,
                    isDone: who != 0,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    onPressed: () => _touchSeat(seat),
                    child: Column(
                      children: [
                        Text(
                          '${seat + 1}',
                          textScaler: TextScaler.noScaling,
                          style: tokens.note,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            who == 0 ? '·' : names[who - 1],
                            style: tokens.heading.copyWith(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Bow', style: tokens.note),
            Text('Stern', style: tokens.note),
          ],
        ),
        Expanded(
          child: BoardText(
            view: view,
            children: [
              for (final (i, statement) in statements.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: BoardTile(
                    key: ValueKey('passenger ${i + 1}'),
                    label: statement,
                    isHeld: _held == i + 1,
                    isDone: view.board.contains(i + 1),
                    onPressed: () =>
                        setState(() => _held = _held == i + 1 ? 0 : i + 1),
                    child: Text(statement, style: tokens.body),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Three Untruths: statements on the left, evidence on the right.
class TestimonyBoard extends StatefulWidget {
  const TestimonyBoard({
    required this.view,
    required this.rules,
    required this.found,
    super.key,
  });

  final BoardView view;
  final TestimonyRules rules;

  /// The player's clues, by ID. Only these can be pinned up.
  final Map<String, Clue> found;

  @override
  State<TestimonyBoard> createState() => _TestimonyBoardState();
}

class _TestimonyBoardState extends State<TestimonyBoard> {
  int? _statement;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final tokens = context.tokens;
    final chosen = _statement;
    return BoardSides(
      left: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, text) in view.puzzle.details.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: BoardTile(
                  key: ValueKey('statement ${i + 1}'),
                  label: view.board[i] == 1 ? '$text Not true.' : text,
                  isHeld: chosen == i,
                  isDone: view.board[i] == 1,
                  onPressed: view.board[i] == 1
                      ? null
                      : () => setState(() => _statement = i),
                  child: Text(
                    text,
                    style: tokens.body.copyWith(
                      decoration: view.board[i] == 1
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: VesperiumColors.antiqueGold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      right: BoardText(
        view: view,
        children: [
          Text(
            chosen == null ? 'Choose a statement first.' : 'Pin to it:',
            style: tokens.note,
          ),
          for (final (i, id) in widget.rules.evidence.indexed)
            if (widget.found[id] case final clue?)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: BoardTile(
                  key: ValueKey('evidence $id'),
                  label: 'Evidence: ${clue.title}',
                  onPressed: chosen == null
                      ? null
                      : () {
                          view.move(chosen, i);
                          setState(() => _statement = null);
                        },
                  child: Text(clue.title, style: tokens.body),
                ),
              ),
        ],
      ),
    );
  }
}

/// The Wandering Stair: a sketch that fills in as the player climbs.
class StairBoard extends StatelessWidget {
  const StairBoard({required this.view, super.key});

  final BoardView view;

  /// Landings 1 to 6, from the bottom to the top.
  static const List<MapPlace> _places = [
    (0.1, 1),
    (0.86, 0.84),
    (0.1, 0.62),
    (0.86, 0.42),
    (0.1, 0.22),
    (0.86, 0),
  ];

  @override
  Widget build(BuildContext context) {
    final lit = StairRouteRules.lit(view.board);
    final known = [
      for (var landing = 1; landing <= StairRouteRules.landings; landing++)
        for (final (way, name) in const [
          (StairRouteRules.up, 'up'),
          (StairRouteRules.down, 'down'),
        ])
          if (StairRouteRules.isKnown(view.board, landing, way))
            '$landing $name to ${StairRouteRules.leadsTo(landing, way)}',
    ];
    return BoardSides(
      left: BoardMap(
        painter: BoardPainter(view.board, _paintStair),
        places: _places,
        children: [
          for (var landing = 1; landing <= StairRouteRules.landings; landing++)
            BoardKnob(
              label: [
                'Landing $landing',
                if (lit.contains(landing)) 'lit',
                if (lit.last == landing) 'you are here',
              ].join(', '),
              text: '$landing',
              isLit: lit.contains(landing),
              onPressed: null,
            ),
        ],
      ),
      right: BoardText(
        view: view,
        notes: [
          if (lit.last <= StairRouteRules.landings)
            'You are on landing ${lit.last}. Lamps lit: ${lit.length} of '
                '${StairRouteRules.landings}.',
          if (known.isNotEmpty) 'The sketch: ${known.join('; ')}.',
        ],
        children: [
          Wrap(
            spacing: VesperiumSpace.s,
            runSpacing: VesperiumSpace.s,
            children: [
              GiltButton(
                label: 'Up',
                onPressed: () => view.move(StairRouteRules.up),
              ),
              GiltButton(
                label: 'Down',
                onPressed: () => view.move(StairRouteRules.down),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _paintStair(Canvas canvas, Size size) {
    final page = Offset.zero & size;
    canvas.drawRect(page, down(page, [0xFFE4D6B4, 0xFFBFA878]));
    Offset at(int landing) =>
        BoardMap.at(_places[landing - 1], size, knobSize);
    final lit = StairRouteRules.lit(view.board);
    for (var landing = 1; landing <= StairRouteRules.landings; landing++) {
      for (final way in const [StairRouteRules.up, StairRouteRules.down]) {
        final to = StairRouteRules.leadsTo(landing, way);
        if (!StairRouteRules.isKnown(view.board, landing, way) ||
            to > StairRouteRules.landings) {
          continue;
        }
        _arrow(canvas, at(landing), at(to), isUp: way == StairRouteRules.up);
      }
    }
    final here = lit.last;
    if (here > StairRouteRules.landings) return;
    canvas.drawCircle(at(here), 30, line(0xFF6B4CB4, 4));
  }

  /// Up is drawn as a dark line, down as a violet one made of dots.
  static void _arrow(
    Canvas canvas,
    Offset from,
    Offset to, {
    required bool isUp,
  }) {
    final along = (to - from) / (to - from).distance;
    final aside = Offset(-along.dy, along.dx) * 7;
    final a = from + along * 24 + aside;
    final b = to - along * 28 + aside;
    final colour = isUp ? 0xFF3A261C : 0xFF553A80;
    if (isUp) {
      canvas.drawLine(a, b, line(colour, 3));
    } else {
      final steps = (b - a).distance ~/ 9;
      for (var i = 0; i <= steps; i++) {
        canvas.drawCircle(Offset.lerp(a, b, i / steps)!, 2.4, solid(colour));
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(b.dx + along.dx * 12, b.dy + along.dy * 12)
        ..lineTo(b.dx + aside.dx, b.dy + aside.dy)
        ..lineTo(b.dx - aside.dx, b.dy - aside.dy)
        ..close(),
      solid(colour),
    );
  }
}
