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
import 'package:vesperium/domain/story/scene.dart';

/// Something the player should know about their saved game.
enum SaveNotice {
  /// The latest save was damaged, and the one before it was used.
  recovered,

  /// No save could be used. They were put aside, and a new game begins.
  lost,

  /// The save was made by a later version of the game, and is left alone.
  newer,

  /// The saves could not be reached. Nothing is written, so that nothing is
  /// overwritten.
  unreachable,
}

/// Runs the engine for the interface, and saves after every change.
class GameController extends ChangeNotifier {
  GameController(this._loader, this._saves);

  final ContentLoader _loader;
  final SaveRepository _saves;
  Future<void> _writes = Future<void>.value();
  bool _isWriting = false;
  bool _hasChanged = false;
  bool _isClosed = false;
  SaveNotice? _notice;
  bool _isFailing = false;

  /// Whether a save from a later version must be put aside before writing.
  bool _isInTheWay = false;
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

  /// What is being said now, while a scene is being played.
  SceneMoment? get moment => _engine!.momentIn(state);

  /// The ending the player has reached, once its last word is spoken.
  Ending? get ending =>
      state.scene == null ? _engine!.content.endings[state.ending] : null;

  /// The endings seen so far, in the order of the story.
  List<Ending> get seenEndings => [
    for (final ending in _engine!.content.endings.values)
      if (state.seenEndings.contains(ending.id)) ending,
  ];

  /// Whether the story held an ending that was not offered.
  bool get missedAnEnding =>
      _engine!.content.endings.values.any((it) => !it.opens.isMet(state));

  /// [text] with the player's name written in.
  String addressed(String text) => text.replaceAll('{player}', state.player);

  int get clueCount => _engine!.content.journal.clues.length;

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

  /// What became of the saved game, until the player goes on playing.
  SaveNotice? get notice => _notice;

  /// Whether the game may be played. A save from a later version must first
  /// be given up on purpose.
  bool get isLocked => _notice == SaveNotice.newer;

  /// Whether the player's progress is not being kept.
  bool get isUnsaved => _isFailing || _notice == SaveNotice.unreachable;

  /// Tries the latest save, then the one before it. Saves that cannot be used
  /// are put aside and never deleted.
  Future<GameState?> _savedGame(GameEngine engine) async {
    try {
      final latest = await _saves.read();
      if (latest != null) {
        final game = _decoded(latest, engine);
        if (game != null) return game;
      }
      final backup = await _saves.readBackup();
      final earlier = backup == null ? null : _decoded(backup, engine);
      if (latest == null && backup == null) return null;
      if (earlier != null) {
        // Without a latest save, the app was only stopped while writing.
        if (latest == null) return earlier;
        await _saves.setAside('damaged', backupToo: false);
        _notice = SaveNotice.recovered;
        return earlier;
      }
      await _saves.setAside('damaged', backupToo: true);
      _notice = SaveNotice.lost;
    } on NewerSaveException catch (error) {
      debugPrint('The saved game is from a later version. $error');
      _notice = SaveNotice.newer;
    } on Object catch (error) {
      debugPrint('The saved game could not be reached. $error');
      _notice = SaveNotice.unreachable;
    }
    return null;
  }

  /// The game in [save], or null if it is damaged.
  static GameState? _decoded(String save, GameEngine engine) {
    try {
      return SaveCodec.decode(save, engine.content);
    } on NewerSaveException {
      rethrow;
    } on Object catch (error) {
      debugPrint('A saved game could not be read. $error');
      return null;
    }
  }

  /// Does [action], tells listeners and saves if anything changed.
  Transition perform(GameAction action) {
    final transition = _engine!.apply(state, action);
    if (transition.state != state) _change(transition.state);
    return transition;
  }

  /// Forgets everything and starts again. A save from a later version is
  /// put aside first.
  void beginAgain() {
    if (_notice == SaveNotice.newer) {
      _isInTheWay = true;
      _notice = null;
    }
    _change(_engine!.newGame);
  }

  void _change(GameState next) {
    _state = next;
    if (_notice == SaveNotice.recovered || _notice == SaveNotice.lost) {
      _notice = null;
    }
    notifyListeners();
    save();
  }

  /// Saves the game as it stands. Called after every change, and again when
  /// the app is put away, in case the last time failed.
  ///
  /// One save is written at a time. Changes made meanwhile are saved together
  /// when it is done, so that many quick moves do not pile up.
  void save() {
    if (!isReady || isLocked || _notice == SaveNotice.unreachable) return;
    _hasChanged = true;
    if (_isWriting) return;
    _isWriting = true;
    _writes = _writes.then((_) => _writeAll());
  }

  Future<void> _writeAll() async {
    final wasFailing = _isFailing;
    while (_hasChanged) {
      _hasChanged = false;
      try {
        if (_isInTheWay) {
          await _saves.setAside('newer', backupToo: true);
          _isInTheWay = false;
        }
        await _saves.write(SaveCodec.encode(state));
        _isFailing = false;
      } on Object catch (error) {
        debugPrint('The game could not be saved. $error');
        _isFailing = true;
      }
    }
    _isWriting = false;
    if (_isFailing != wasFailing && !_isClosed) notifyListeners();
  }

  @override
  void dispose() {
    _isClosed = true;
    super.dispose();
  }

  /// Completes when every change so far has been saved.
  Future<void> get saved => _writes;
}
