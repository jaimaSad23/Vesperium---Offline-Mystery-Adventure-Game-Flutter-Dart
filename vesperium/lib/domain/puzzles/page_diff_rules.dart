import 'package:vesperium/domain/puzzles/puzzle_rules.dart';

/// Find every word of a page that differs from a copy made earlier.
///
/// A move touches one word of the page, counted from its beginning. The board
/// holds 1 for each changed word already found.
final class PageDiffRules extends PuzzleRules {
  /// Each sentence of [copy] must have as many words as that of [page].
  PageDiffRules({required Iterable<String> copy, required Iterable<String> page})
    : copy = List.unmodifiable(copy),
      page = List.unmodifiable(page.map((it) => it.split(' '))) {
    final before = [for (final it in this.copy) it.split(' ')];
    var matches = before.length == this.page.length;
    for (var i = 0; matches && i < before.length; i++) {
      matches = before[i].length == this.page[i].length;
    }
    if (!matches) {
      throw ArgumentError('The copy and the page do not match word for word.');
    }
    final now = words;
    changed = List.unmodifiable([
      for (final (i, word) in before.expand((it) => it).indexed)
        if (word != now[i]) i,
    ]);
  }

  static const String unchanged = 'same';

  final List<String> copy;

  /// The words of each sentence.
  final List<List<String>> page;

  /// Where the changed words stand, counted from the beginning of the page.
  late final List<int> changed;

  List<String> get words => [for (final sentence in page) ...sentence];

  @override
  List<int> get start => List.filled(changed.length, 0);

  @override
  Iterable<PuzzleMove> get moves =>
      Iterable.generate(words.length, PuzzleMove.new);

  @override
  Set<String> get replies => const {unchanged};

  @override
  MoveResult play(List<int> board, PuzzleMove move) {
    if (move.target < 0 || move.target >= words.length) {
      return MoveResult(board);
    }
    final found = changed.indexOf(move.target);
    if (found < 0) return MoveResult(board, reply: unchanged);
    return MoveResult([
      for (final (i, it) in board.indexed) i == found ? 1 : it,
    ]);
  }

  /// The changed words found so far, in the order of the page.
  List<String> foundOn(List<int> board) {
    final all = words;
    return [
      for (final (i, position) in changed.indexed)
        if (board[i] == 1) all[position].replaceAll(RegExp('[.,]'), ''),
    ];
  }

  bool isFound(List<int> board, int position) {
    final index = changed.indexOf(position);
    return index >= 0 && board[index] == 1;
  }

  @override
  bool isSolved(List<int> board) => board.every((it) => it == 1);

  @override
  bool isBoard(List<int> board) => isRowOfSwitches(board, changed.length);
}
