import 'dart:convert';

import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';

/// Turns a game into text and back.
///
/// Phase 8 adds the checksum, backup and version steps from ARCHITECTURE.md.
abstract final class SaveCodec {
  static const int version = 3;

  static String encode(GameState state) => jsonEncode({
    'schemaVersion': version,
    'state': {
      'room': state.room.key,
      'items': state.items,
      'clues': state.clues.toList()..sort(),
      'flags': state.flags.toList()..sort(),
      'links': state.links.toList()..sort(),
      'readClues': state.readClues.toList()..sort(),
      'puzzles': {
        for (final MapEntry(:key, :value) in state.puzzles.entries)
          key: {'board': value.board, 'hintsRead': value.hintsRead},
      },
      'hasEntered': state.hasEntered,
    },
  });

  /// Throws a [FormatException] if [text] is not a save this game can use.
  static GameState decode(String text, GameContent content) {
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Not a save');
    }
    final state = switch (json['schemaVersion']) {
      version => json['state'],
      2 => _fromVersion2(json['state']),
      1 => _fromVersion2(_fromVersion1(json['state'])),
      _ => throw const FormatException('Not a save of a known version'),
    };
    if (state
        case {
          'room': final String roomKey,
          'items': final List<Object?> items,
          'clues': final List<Object?> clues,
          'flags': final List<Object?> flags,
          'links': final List<Object?> links,
          'readClues': final List<Object?> readClues,
          'puzzles': final Map<String, Object?> puzzles,
          'hasEntered': final bool hasEntered,
        }) {
      final room = RoomId.tryParse(roomKey);
      final itemIds = _strings(items);
      if (room == null) throw FormatException('Unknown room', roomKey);
      for (final id in itemIds) {
        if (!content.items.containsKey(id)) {
          throw FormatException('Unknown item', id);
        }
      }
      return GameState(
        room: room,
        items: itemIds,
        clues: _strings(clues),
        flags: _strings(flags),
        links: _strings(links),
        readClues: _strings(readClues),
        puzzles: {
          for (final MapEntry(:key, :value) in puzzles.entries)
            key: _progress(content.puzzles[key], value),
        },
        hasEntered: hasEntered,
      );
    }
    throw const FormatException('The save is incomplete');
  }

  /// Version 1 was written before there was a journal.
  static Object? _fromVersion1(Object? state) => state is Map<String, Object?>
      ? {...state, 'links': <String>[], 'readClues': <String>[]}
      : null;

  /// Version 2 was written before there were puzzles with a board. The first
  /// one, played with items, may already have been solved.
  static Object? _fromVersion2(Object? state) {
    if (state is! Map<String, Object?>) return null;
    final clues = state['clues'];
    final isWarm = clues is List<Object?> && clues.contains('C07');
    return {
      ...state,
      'puzzles': {
        'P01': {
          'board': [if (isWarm) 1 else 0],
          'hintsRead': 0,
        },
      },
    };
  }

  /// Whether a puzzle is solved is worked out from its board, never trusted.
  static PuzzleProgress _progress(Puzzle? puzzle, Object? value) {
    if (puzzle != null) {
      if (value case {
        'board': final List<Object?> numbers,
        'hintsRead': final int hintsRead,
      }) {
        final board = numbers.whereType<int>().toList();
        if (board.length == numbers.length &&
            puzzle.rules.isBoard(board) &&
            hintsRead >= 0 &&
            hintsRead <= puzzle.hints.length) {
          return PuzzleProgress(
            board: board,
            hintsRead: hintsRead,
            isSolved: puzzle.rules.isSolved(board),
          );
        }
      }
    }
    throw const FormatException('Not a puzzle this game knows');
  }

  static List<String> _strings(List<Object?> values) => [
    for (final value in values)
      value is String ? value : throw const FormatException('Not a name'),
  ];
}
