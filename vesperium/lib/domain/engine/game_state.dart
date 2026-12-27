import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/story/scene.dart';

/// Everything that is true of one playthrough. Immutable.
///
/// Progress only ever adds: nothing here is taken away except by starting
/// again, which is what makes dead ends impossible. The one exception is the
/// last decision, which can be made again to see another ending.
final class GameState {
  GameState({
    required this.room,
    Iterable<String> items = const [],
    Iterable<String> clues = const [],
    Iterable<String> flags = const [],
    Iterable<String> links = const [],
    Iterable<String> readClues = const [],
    Map<String, PuzzleProgress> puzzles = const {},
    Iterable<String> seenScenes = const [],
    Map<String, String> decisions = const {},
    Iterable<String> seenEndings = const [],
    this.scene,
    this.player = defaultPlayer,
    this.hasEntered = false,
  }) : items = List.unmodifiable(items),
       clues = Set.unmodifiable(clues),
       flags = Set.unmodifiable(flags),
       links = Set.unmodifiable(links),
       readClues = Set.unmodifiable(readClues),
       puzzles = Map.unmodifiable(puzzles),
       seenScenes = Set.unmodifiable(seenScenes),
       decisions = Map.unmodifiable(decisions),
       seenEndings = Set.unmodifiable(seenEndings);

  /// The name on the letter when none is given.
  static const String defaultPlayer = 'Rowan Vale';
  static const int longestName = 20;

  /// [typed] as it is written in the register.
  static String signed(String typed) {
    final name = typed.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) return defaultPlayer;
    return String.fromCharCodes(name.runes.take(longestName)).trim();
  }

  final RoomId room;

  /// The player's name.
  final String player;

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

  /// Scenes played to their end.
  final Set<String> seenScenes;

  /// The option chosen in each decision made so far.
  final Map<String, String> decisions;

  /// Every ending seen in this game, including those since taken back.
  final Set<String> seenEndings;

  /// The scene being played, if any.
  final ScenePlace? scene;

  /// The ending the player has chosen, if any.
  String? get ending => decisions[Ending.decision];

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
    Iterable<String>? seenScenes,
    Map<String, String>? decisions,
    Iterable<String>? seenEndings,
    String? player,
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
      seenScenes: seenScenes ?? this.seenScenes,
      decisions: decisions ?? this.decisions,
      seenEndings: seenEndings ?? this.seenEndings,
      scene: scene,
      player: player ?? this.player,
      hasEntered: hasEntered ?? this.hasEntered,
    );
  }

  /// This state at [place] in a scene, or in no scene.
  GameState inScene(ScenePlace? place) => GameState(
    room: room,
    items: items,
    clues: clues,
    flags: flags,
    links: links,
    readClues: readClues,
    puzzles: puzzles,
    seenScenes: seenScenes,
    decisions: decisions,
    seenEndings: seenEndings,
    scene: place,
    player: player,
    hasEntered: hasEntered,
  );

  /// This state with [progress] for one puzzle.
  GameState withPuzzle(String puzzleId, PuzzleProgress progress) =>
      copyWith(puzzles: {...puzzles, puzzleId: progress});

  @override
  bool operator ==(Object other) =>
      other is GameState &&
      other.room == room &&
      other.hasEntered == hasEntered &&
      other.scene == scene &&
      other.player == player &&
      _sameList(other.items, items) &&
      _sameSet(other.clues, clues) &&
      _sameSet(other.flags, flags) &&
      _sameSet(other.links, links) &&
      _sameSet(other.readClues, readClues) &&
      _sameMap(other.puzzles, puzzles) &&
      _sameSet(other.seenScenes, seenScenes) &&
      _sameMap(other.decisions, decisions) &&
      _sameSet(other.seenEndings, seenEndings);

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
    Object.hashAllUnordered(seenScenes),
    Object.hashAllUnordered(decisions.values),
    Object.hashAllUnordered(seenEndings),
    scene,
    player,
  );

  static bool _sameMap(Map<String, Object> a, Map<String, Object> b) =>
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
