import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/puzzles/name_fragment_rules.dart';
import 'package:vesperium/domain/puzzles/shelf_balance_rules.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_props.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/puzzles/board_parts.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The Leaning Shelf: six books around a gap. A touch sends a book over to
/// the other side.
class ShelfBoard extends StatelessWidget {
  const ShelfBoard({required this.view, required this.rules, super.key});

  final BoardView view;
  final ShelfBalanceRules rules;

  static const List<int> _covers = [
    0xFF7A3B3C,
    0xFF36508E,
    0xFF6B5428,
    0xFF2F5C58,
    0xFF7E4A36,
    0xFF503E84,
  ];

  @override
  Widget build(BuildContext context) {
    final (left, right) = rules.pull(view.board);
    final sides = [rules.side(view.board, 0), rules.side(view.board, 1)];
    final isEven = sides.first.length == rules.aSide;
    final lean = ((right - left) / 400).clamp(-0.07, 0.07).toDouble();
    return Column(
      children: [
        Expanded(
          child: BoardText(
            view: view,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  isEven
                      ? 'Left pulls $left. Right pulls $right.'
                      : 'Three to a side.',
                  textAlign: TextAlign.center,
                  style: context.tokens.heading,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: AnimatedRotation(
            turns: lean / 6.2832,
            duration: reduceMotionOf(context)
                ? Duration.zero
                : VesperiumMotion.lean,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: CustomPaint(
                painter: BoardPainter(view.board, _paintBoard),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final book in sides.first) _book(book, 'left'),
                      const Expanded(child: SizedBox()),
                      for (final book in sides.last) _book(book, 'right'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _book(int book, String side) => Expanded(
    child: _Book(
      key: ValueKey('book ${book + 1}'),
      name: view.puzzle.details[book],
      weight: rules.weights[book],
      cover: _covers[book],
      side: side,
      onPressed: () => view.move(book),
    ),
  );

  static void _paintBoard(Canvas canvas, Size size) {
    final plank = Rect.fromLTRB(0, size.height - 14, size.width, size.height);
    canvas
      ..drawRect(plank, down(plank, [0xFFB98050, 0xFF3A251E]))
      ..drawLine(plank.topLeft, plank.topRight, line(0xFFFFE2A3, 1.6));
  }
}

class _Book extends StatelessWidget {
  const _Book({
    required this.name,
    required this.weight,
    required this.cover,
    required this.side,
    required this.onPressed,
    super.key,
  });

  final String name;
  final int weight;
  final int cover;
  final String side;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: '$name, $weight readers, on the $side',
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: CustomPaint(
          painter: _CoverPainter(cover),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    name,
                    style: tokens.heading.copyWith(
                      color: VesperiumColors.gleam,
                    ),
                  ),
                  Text(
                    '$weight',
                    style: tokens.title.copyWith(
                      color: VesperiumColors.gleam,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.cover);

  final int cover;

  @override
  void paint(Canvas canvas, Size size) => book(
    canvas,
    Rect.fromLTRB(3, 0, size.width - 3, size.height),
    cover,
  );

  @override
  bool shouldRepaint(_CoverPainter oldDelegate) => oldDelegate.cover != cover;
}

/// The Keeper's Name: two strips of empty letters, and four fragments to lay
/// over them.
class NameBoard extends StatefulWidget {
  const NameBoard({required this.view, required this.rules, super.key});

  final BoardView view;
  final NameFragmentRules rules;

  @override
  State<NameBoard> createState() => _NameBoardState();
}

class _NameBoardState extends State<NameBoard> {
  int? _held;

  void _touchCell(int cell) {
    final held = _held;
    if (held == null) return;
    widget.view.move(held, cell + 1);
    setState(() => _held = null);
  }

  void _touchFragment(int fragment) {
    if (widget.view.board[fragment] > 0) {
      // Lifts it off the strip again.
      widget.view.move(fragment);
      setState(() => _held = fragment);
    } else {
      setState(() => _held = _held == fragment ? null : fragment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final rules = widget.rules;
    final tokens = context.tokens;
    final letters = rules.letters(view.board);
    final split = rules.first.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (from, to) in [(0, split), (split, rules.cells)])
          Padding(
            padding: const EdgeInsets.only(bottom: VesperiumSpace.xs),
            child: Row(
              children: [
                for (var cell = from; cell < to; cell++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: BoardTile(
                        key: ValueKey('cell ${cell + 1}'),
                        label:
                            '${from == 0 ? 'First name' : 'Surname'}, '
                            'letter ${cell - from + 1}: '
                            '${letters[cell] ?? 'empty'}',
                        isDone: letters.containsKey(cell),
                        padding: EdgeInsets.zero,
                        onPressed: () => _touchCell(cell),
                        child: Center(
                          child: Text(
                            letters[cell] ?? '',
                            textScaler: TextScaler.noScaling,
                            style: tokens.title.copyWith(
                              fontSize: 27,
                              letterSpacing: 0,
                              color: VesperiumColors.candlelight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: BoardText(
            view: view,
            notes: [
              _held == null
                  ? 'Choose a fragment.'
                  : 'Touch the place where its first letter goes.',
            ],
            children: [
              Wrap(
                spacing: VesperiumSpace.s,
                runSpacing: VesperiumSpace.s,
                children: [
                  for (final (i, fragment) in rules.fragments.indexed)
                    BoardTile(
                      key: ValueKey('fragment ${i + 1}'),
                      label:
                          '${view.puzzle.details[i]}: '
                          '${_spelled(fragment)}'
                          '${view.board[i] > 0 ? ', laid down' : ''}',
                      isHeld: _held == i,
                      isDone: view.board[i] > 0,
                      onPressed: () => _touchFragment(i),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            fragment.replaceAll(NameFragmentRules.worn, '·'),
                            style: tokens.heading.copyWith(letterSpacing: 5),
                          ),
                          Text(view.puzzle.details[i], style: tokens.note),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _spelled(String fragment) => fragment
      .split('')
      .map((it) => it == NameFragmentRules.worn ? 'worn' : it)
      .join(' ');
}
