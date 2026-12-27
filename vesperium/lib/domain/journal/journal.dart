import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_state.dart';

typedef EvidenceGroup = ({RoomId room, List<Clue> clues});
typedef KnownPerson = ({Person person, List<String> notes});
typedef KnownTheory = ({Theory theory, TheoryStage stage});

/// What the journal shows at one moment. Worked out from the state, so it can
/// never disagree with it.
final class Journal {
  Journal(this._content, this._state);

  final JournalContent _content;
  final GameState _state;

  /// Clues found so far, by room, in the order of the chapter.
  late final List<EvidenceGroup> evidence = [
    for (final room in RoomId.values)
      if (_foundIn(room) case final clues when clues.isNotEmpty)
        (room: room, clues: clues),
  ];

  List<Clue> _foundIn(RoomId room) => [
    for (final clue in _content.clues.values)
      if (clue.room == room && _state.clues.contains(clue.id)) clue,
  ];

  late final List<Connection> connections = [
    for (final connection in _content.connections)
      if (_state.links.contains(connection.id)) connection,
  ];

  late final List<KnownPerson> people = [
    for (final person in _content.people)
      if ([
            for (final note in person.notes)
              if (note.when.isMet(_state)) note.text,
          ]
          case final notes when notes.isNotEmpty)
        (person: person, notes: notes),
  ];

  late final List<KnownTheory> theories = [
    for (final theory in _content.theories)
      if (theory.stages.where((stage) => stage.when.isMet(_state))
          case final stages when stages.isNotEmpty)
        (theory: theory, stage: stages.last),
  ];

  bool isUnread(String clueId) =>
      _state.clues.contains(clueId) && !_state.readClues.contains(clueId);

  int get unreadCount => _state.clues.where(isUnread).length;

  /// Whether two clues already found belong together and are not yet joined.
  ///
  /// Shown only as a general nudge, never as which two.
  bool get hasUnseenConnection => _content.connections.any(
    (connection) =>
        !_state.links.contains(connection.id) &&
        _state.clues.contains(connection.first) &&
        _state.clues.contains(connection.second),
  );
}
