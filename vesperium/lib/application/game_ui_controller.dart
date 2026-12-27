import 'package:flutter/foundation.dart';
import 'package:vesperium/domain/content/room.dart';

/// Something to tell the player, in a panel over the room.
final class Message {
  const Message({
    required this.title,
    required this.text,
    this.found = const [],
    this.noted = const [],
    this.about,
  });

  final String title;
  final String text;

  /// Items gained at the same moment.
  final List<String> found;

  /// Clues gained at the same moment.
  final List<String> noted;

  /// The object the view leans toward.
  final RoomObject? about;
}

/// Which panels are open over the room, and what Back does about them.
class GameUiController extends ChangeNotifier {
  Message? _message;
  bool _isPaused = false;
  bool _isSatchelOpen = false;
  bool _isJournalOpen = false;
  bool _isCombining = false;
  String? _puzzle;
  bool _isPuzzleDone = false;
  String? _hintsFor;
  String? _chosen;
  String? _held;

  Message? get message => _message;
  bool get isPaused => _isPaused;
  bool get isSatchelOpen => _isSatchelOpen;
  bool get isJournalOpen => _isJournalOpen;

  /// The puzzle in front of the player.
  String? get puzzle => _puzzle;

  /// The puzzle whose hints the journal was opened for.
  String? get hintsFor => _hintsFor;

  /// The item being looked at in the satchel.
  String? get chosenItem => _chosen;

  /// Whether the next item touched is combined with [chosenItem].
  bool get isCombining => _isCombining;

  /// The item in the player's hand, used on the next object touched.
  String? get heldItem => _held;

  /// Whether the room itself can be touched.
  bool get isExploring =>
      _message == null &&
      !_isPaused &&
      !_isSatchelOpen &&
      !_isJournalOpen &&
      _puzzle == null;

  void tell(Message message) {
    _message = message;
    _held = null;
    _isCombining = false;
    notifyListeners();
  }

  /// Opens the satchel at [item], or at nothing when it is empty.
  void openSatchel(String? item) {
    if (!isExploring) return;
    _isSatchelOpen = true;
    _chosen = item;
    _held = null;
    notifyListeners();
  }

  void openPuzzle(String puzzleId) {
    if (!isExploring) return;
    _puzzle = puzzleId;
    _held = null;
    notifyListeners();
  }

  /// Says how a solved puzzle ends. Closing [message] closes the puzzle too.
  void finishPuzzle(Message message) {
    _isPuzzleDone = true;
    tell(message);
  }

  /// Opens the journal over the room or a puzzle, at the hints for
  /// [hintsFor] if given.
  void openJournal({String? hintsFor}) {
    final isPlaying = _puzzle != null && _message == null && !_isJournalOpen;
    if (!isExploring && !isPlaying) return;
    _isJournalOpen = true;
    _hintsFor = hintsFor;
    _held = null;
    notifyListeners();
  }

  void choose(String item) {
    _chosen = item;
    _isCombining = false;
    notifyListeners();
  }

  void startCombining() {
    if (_chosen == null) return;
    _isCombining = true;
    notifyListeners();
  }

  /// Closes the satchel with the chosen item in hand.
  void holdChosen() {
    if (_chosen == null) return;
    _held = _chosen;
    _isSatchelOpen = false;
    _isCombining = false;
    notifyListeners();
  }

  void pause() {
    if (_isPaused) return;
    _isPaused = true;
    notifyListeners();
  }

  /// Undoes the latest step: closes the top panel, puts the held item away,
  /// or pauses when there is nothing to undo.
  void back() {
    if (_isPaused) {
      _isPaused = false;
    } else if (_message != null) {
      _message = null;
      if (_isPuzzleDone) {
        _puzzle = null;
        _isPuzzleDone = false;
      }
    } else if (_isJournalOpen) {
      _isJournalOpen = false;
    } else if (_puzzle != null) {
      _puzzle = null;
    } else if (_isCombining) {
      _isCombining = false;
    } else if (_isSatchelOpen) {
      _isSatchelOpen = false;
    } else if (_held != null) {
      _held = null;
    } else {
      _isPaused = true;
    }
    notifyListeners();
  }
}
