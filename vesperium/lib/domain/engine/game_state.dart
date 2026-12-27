import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';

/// Everything that is true of one playthrough. Immutable.
///
/// Progress only ever adds: nothing here is taken away except by starting
/// again, which is what makes dead ends impossible.
final class GameState {
  GameState({
    required this.room,
    Iterable<String> items = const [],
    Iterable<String> clues = const [],
    Iterable<String> flags = const [],
    Iterable<String> links = const [],
    Iterable<String> readClues = const [],
    Map<String, PuzzleProgress> puzzles = const {},
    this.hasEntered = false,
  }) : items = List.unmodifiable(items),
       clues = Set.unmodifiable(clues),
       flags = Set.unmodifiable(flags),
       links = Set.unmodifiable(links),
       readClues = Set.unmodifiable(readClues),
       puzzles = Map.unmodifiable(puzzles);

  final RoomId room;

  /// Item IDs, in the order they were found.
  final List<String> items;

  /// Clue IDs from GAME_DESIGN.md, such as `C07`.
  final Set<String> clues;

  /// Lasting changes to the world, such as a lit lamp.
  final Set<String> flags;

  /// IDs of the connections the player has made between clues.
  final Set<String> links;

  /// Clues the player has opened in the journal.
  final Set<String> readClues;

  /// Every puzzle the player has met, by ID.
  final Map<String, PuzzleProgress> puzzles;

  bool isSolved(String puzzleId) => puzzles[puzzleId]?.isSolved ?? false;

  /// Whether the player has accepted the invitation.
  final bool hasEntered;

  GameState copyWith({
    RoomId? room,
    Iterable<String>? items,
    Iterable<String>? clues,
    Iterable<String>? flags,
    Iterable<String>? links,
    Iterable<String>? readClues,
    Map<String, PuzzleProgress>? puzzles,
    bool? hasEntered,
  }) {
    return GameState(
      room: room ?? this.room,
      items: items ?? this.items,
      clues: clues ?? this.clues,
      flags: flags ?? this.flags,
      links: links ?? this.links,
      readClues: readClues ?? this.readClues,
      puzzles: puzzles ?? this.puzzles,
      hasEntered: hasEntered ?? this.hasEntered,
    );
  }

  /// This state with [progress] for one puzzle.
  GameState withPuzzle(String puzzleId, PuzzleProgress progress) =>
      copyWith(puzzles: {...puzzles, puzzleId: progress});

  @override
  bool operator ==(Object other) =>
      other is GameState &&
      other.room == room &&
      other.hasEntered == hasEntered &&
      _sameList(other.items, items) &&
      _sameSet(other.clues, clues) &&
      _sameSet(other.flags, flags) &&
      _sameSet(other.links, links) &&
      _sameSet(other.readClues, readClues) &&
      _samePuzzles(other.puzzles, puzzles);

  @override
  int get hashCode => Object.hash(
    room,
    hasEntered,
    Object.hashAll(items),
    Object.hashAllUnordered(clues),
    Object.hashAllUnordered(flags),
    Object.hashAllUnordered(links),
    Object.hashAllUnordered(readClues),
    Object.hashAllUnordered(puzzles.values),
  );

  static bool _samePuzzles(
    Map<String, PuzzleProgress> a,
    Map<String, PuzzleProgress> b,
  ) =>
      a.length == b.length &&
      a.entries.every((entry) => b[entry.key] == entry.value);

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
