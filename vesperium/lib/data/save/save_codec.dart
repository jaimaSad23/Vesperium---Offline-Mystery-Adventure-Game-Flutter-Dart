import 'dart:convert';

import 'package:vesperium/data/save/crc32.dart';
import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/story/scene.dart';

/// A save made by a later version of the game. It is whole, but only that
/// version can read it.
final class NewerSaveException implements Exception {
  const NewerSaveException(this.version);

  final int version;

  @override
  String toString() => 'NewerSaveException: version $version';
}

/// Turns a game into text and back.
abstract final class SaveCodec {
  static const int version = 6;

  static String encode(GameState state) {
    final json = _stateOf(state);
    return jsonEncode({
      'schemaVersion': version,
      'checksum': _checksum(json),
      'state': json,
    });
  }

  static String _checksum(Object? state) =>
      crc32(utf8.encode(jsonEncode(state))).toRadixString(16).padLeft(8, '0');

  static Map<String, Object?> _stateOf(GameState state) => {
    'player': state.player,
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
    'seenScenes': state.seenScenes.toList()..sort(),
    'decisions': state.decisions,
    'seenEndings': state.seenEndings.toList()..sort(),
    if (state.scene case final place?)
      'scene': {
        'id': place.scene,
        'part': place.part,
        'line': place.line,
      },
    'hasEntered': state.hasEntered,
  };

  /// Throws a [FormatException] if [text] is damaged or not a save, and a
  /// [NewerSaveException] if it comes from a later version.
  static GameState decode(String text, GameContent content) {
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Not a save');
    }
    final saved = switch (json['schemaVersion']) {
      version when json['checksum'] == _checksum(json['state']) =>
        json['state'],
      version => throw const FormatException('The save is damaged'),
      final int later when later > version => throw NewerSaveException(later),
      // Version 5 was the same, without a checksum.
      5 => json['state'],
      4 => _fromVersion4(json['state']),
      3 => _fromVersion4(_fromVersion3(json['state'])),
      2 => _fromVersion4(_fromVersion3(_fromVersion2(json['state']))),
      1 => _fromVersion4(
        _fromVersion3(_fromVersion2(_fromVersion1(json['state']))),
      ),
      _ => throw const FormatException('Not a save of a known version'),
    };
    if (saved is! Map<String, Object?>) {
      throw const FormatException('The save is incomplete');
    }
    if (saved
        case {
          'player': final String player,
          'room': final String roomKey,
          'items': final List<Object?> items,
          'clues': final List<Object?> clues,
          'flags': final List<Object?> flags,
          'links': final List<Object?> links,
          'readClues': final List<Object?> readClues,
          'puzzles': final Map<String, Object?> puzzles,
          'seenScenes': final List<Object?> seenScenes,
          'decisions': final Map<String, Object?> decisions,
          'seenEndings': final List<Object?> seenEndings,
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
      final state = GameState(
        player: GameState.signed(player),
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
        seenScenes: _strings(seenScenes),
        decisions: {
          for (final MapEntry(:key, :value) in decisions.entries)
            key: _strings([value]).single,
        },
        seenEndings: _strings(seenEndings),
        hasEntered: hasEntered,
      );
      final ending = state.ending;
      if (ending != null && !content.endings.containsKey(ending)) {
        throw FormatException('Unknown ending', ending);
      }
      return state.inScene(_place(saved['scene'], state, content));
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

  /// Version 3 was written before there was a story.
  static Object? _fromVersion3(Object? state) => state is Map<String, Object?>
      ? {
          ...state,
          'seenScenes': <String>[],
          'decisions': <String, String>{},
          'seenEndings': <String>[],
        }
      : null;

  /// Version 4 was written before the letter was addressed to anyone.
  static Object? _fromVersion4(Object? state) => state is Map<String, Object?>
      ? {...state, 'player': GameState.defaultPlayer}
      : null;

  /// A place that no longer exists is forgotten: the scene can be begun
  /// again, which is better than losing the whole game.
  static ScenePlace? _place(
    Object? value,
    GameState state,
    GameContent content,
  ) {
    if (value case {
      'id': final String scene,
      'part': final String part,
      'line': final int line,
    }) {
      final lines = content.scenes[scene]?.parts[part]?.lines ?? const [];
      if (line >= 0 && line < lines.length && lines[line].when.isMet(state)) {
        return (scene: scene, part: part, line: line);
      }
    }
    return null;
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
