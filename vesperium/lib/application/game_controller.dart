import 'package:flutter/foundation.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/data/save/save_codec.dart';
import 'package:vesperium/data/save/save_repository.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/journal/journal.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';

/// Runs the engine for the interface, and saves after every change.
class GameController extends ChangeNotifier {
  GameController(this._loader, this._saves);

  final ContentLoader _loader;
  final SaveRepository _saves;
  Future<void> _writes = Future<void>.value();
  GameEngine? _engine;
  GameState? _state;

  /// False until [load] succeeds. Nothing else may be used before that.
  bool get isReady => _state != null;

  GameState get state => _state!;

  Room get room => _engine!.content.rooms[state.room];

  /// Whether there is a game to continue.
  bool get hasEntered => _state?.hasEntered ?? false;

  /// What the player carries, in the order it was found.
  List<Item> get items => [for (final id in state.items) item(id)];

  Item item(String id) => _engine!.content.items[id]!;

  /// The journal as it stands now.
  Journal get journal => Journal(_engine!.content.journal, state);

  Clue clue(String id) => _engine!.content.journal.clues[id]!;

  String roomTitle(RoomId id) => _engine!.content.rooms[id].title;

  Puzzle puzzle(String id) => _engine!.content.puzzles[id]!;

  /// The puzzles the player has met, in the order of the chapter.
  List<Puzzle> get puzzles => [
    for (final puzzle in _engine!.content.puzzles.values)
      if (state.puzzles.containsKey(puzzle.id)) puzzle,
  ];

  /// The object that illustrates [clue], if it is one in a room.
  RoomObject? pictureOf(Clue clue) {
    for (final object in _engine!.content.rooms[clue.room].objects) {
      if (object.id == clue.pictureObject) return object;
    }
    return null;
  }

  /// What the player sees on looking closely at an item. Changes nothing.
  String describe(String itemId) =>
      _engine!.apply(state, InspectItem(itemId)).text ?? '';

  Future<void> load() async {
    try {
      final engine = GameEngine(await _loader.load());
      _engine = engine;
      _state = await _savedGame(engine) ?? engine.newGame;
      notifyListeners();
    } on Object catch (error) {
      debugPrint('The game could not be loaded. $error');
    }
  }

  Future<GameState?> _savedGame(GameEngine engine) async {
    try {
      final save = await _saves.read();
      return save == null ? null : SaveCodec.decode(save, engine.content);
    } on Object catch (error) {
      debugPrint('The saved game could not be read. $error');
      return null;
    }
  }

  /// Does [action], tells listeners and saves if anything changed.
  Transition perform(GameAction action) {
    final transition = _engine!.apply(state, action);
    if (transition.state != state) _change(transition.state);
    return transition;
  }

  /// Forgets everything and starts again.
  void beginAgain() => _change(_engine!.newGame);

  void _change(GameState next) {
    _state = next;
    notifyListeners();
    _writes = _writes.then((_) => _save(next));
  }

  Future<void> _save(GameState state) async {
    try {
      await _saves.write(SaveCodec.encode(state));
    } on Object catch (error) {
      debugPrint('The game could not be saved. $error');
    }
  }

  /// Completes when every change so far has been saved.
  Future<void> get saved => _writes;
}
