import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/puzzles/page_diff_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

const Color _ink = VesperiumColors.darkWood;
const Color _changedInk = VesperiumColors.violetInk;

/// The Page That Changed: the handwritten copy on the left, and on the right
/// the book, whose words can be touched.
class PageBoard extends StatelessWidget {
  const PageBoard({
    required this.rules,
    required this.board,
    required this.objective,
    required this.reply,
    required this.onMove,
    super.key,
  });

  final PageDiffRules rules;
  final List<int> board;
  final String objective;
  final String? reply;
  final ValueChanged<PuzzleMove> onMove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final found = rules.foundOn(board);
    final note = tokens.note.copyWith(color: _ink);
    final rows = <Widget>[];
    var position = 0;
    for (final (i, sentence) in rules.page.indexed) {
      rows.add(
        _Spread(
          left: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(rules.copy[i], style: tokens.letter),
          ),
          right: Wrap(
            children: [
              for (final (j, word) in sentence.indexed)
                _Word(
                  key: ValueKey('word ${position + j}'),
                  word: word,
                  isFound: rules.isFound(board, position + j),
                  onPressed: _touch(position + j),
                ),
            ],
          ),
        ),
      );
      position += sentence.length;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Spread(
                  left: Text("Yesterday's copy", style: _heading(tokens)),
                  right: Text('The page now', style: _heading(tokens)),
                ),
                ...rows,
              ],
            ),
          ),
        ),
        const SizedBox(height: VesperiumSpace.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 64),
          child: SingleChildScrollView(
            child: _Spread(
              left: Semantics(
                liveRegion: true,
                child: Text(reply ?? objective, style: note),
              ),
              right: Semantics(
                liveRegion: true,
                child: Text(
                  found.isEmpty ? '' : 'So far: ${found.join(', ')}',
                  style: note.copyWith(
                    color: _changedInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  VoidCallback _touch(int position) =>
      () => onMove(PuzzleMove(position));

  static TextStyle _heading(VesperiumTokens tokens) =>
      tokens.heading.copyWith(color: _ink);
}

/// Something on the left page, and something beside it on the right.
class _Spread extends StatelessWidget {
  const _Spread({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: journalGutter * 3),
        Expanded(child: right),
      ],
    );
  }
}

class _Word extends StatelessWidget {
  const _Word({
    required this.word,
    required this.isFound,
    required this.onPressed,
    super.key,
  });

  final String word;
  final bool isFound;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isFound,
      label: isFound ? '$word, changed' : word,
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: VesperiumSpace.touchTarget,
            minHeight: VesperiumSpace.touchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: isFound
              ? BoxDecoration(
                  gradient: RadialGradient(
                    radius: 1.1,
                    colors: [
                      VesperiumColors.violetLight.withValues(alpha: 0.42),
                      VesperiumColors.violetLight.withValues(alpha: 0),
                    ],
                  ),
                )
              : null,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              word,
              style: context.tokens.menu.copyWith(
                color: isFound ? _changedInk : _ink,
                decoration: isFound ? TextDecoration.underline : null,
                decorationColor: _changedInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
