import 'dart:convert';

import 'package:vesperium/domain/content/game_content.dart';
import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/puzzles/clock_rules.dart';
import 'package:vesperium/domain/puzzles/dial_code_rules.dart';
import 'package:vesperium/domain/puzzles/ink_test_rules.dart';
import 'package:vesperium/domain/puzzles/item_rules.dart';
import 'package:vesperium/domain/puzzles/linked_lamps_rules.dart';
import 'package:vesperium/domain/puzzles/name_fragment_rules.dart';
import 'package:vesperium/domain/puzzles/page_diff_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';
import 'package:vesperium/domain/puzzles/puzzle_rules.dart';
import 'package:vesperium/domain/puzzles/seating_rules.dart';
import 'package:vesperium/domain/puzzles/shelf_balance_rules.dart';
import 'package:vesperium/domain/puzzles/stair_route_rules.dart';
import 'package:vesperium/domain/puzzles/stitch_path_rules.dart';
import 'package:vesperium/domain/puzzles/strip_order_rules.dart';
import 'package:vesperium/domain/puzzles/testimony_rules.dart';
import 'package:vesperium/domain/puzzles/tube_routing_rules.dart';
import 'package:vesperium/domain/story/scene.dart';

/// Content that does not match its expected shape. Names the file and key.
final class ContentException implements Exception {
  const ContentException(this.file, this.problem);

  final String file;
  final String problem;

  @override
  String toString() => 'ContentException in $file: $problem';
}

/// Reads the chapter's JSON files into typed objects.
final class ContentLoader {
  const ContentLoader(this._read);

  static const String _folder = 'assets/content/chapter_01';
  static const String _stringsFile = '$_folder/strings_en.json';
  static const String _itemsFile = '$_folder/items.json';
  static const String _journalFile = '$_folder/journal.json';
  static const String _puzzlesFile = '$_folder/puzzles.json';
  static const String _storyFile = '$_folder/story.json';

  /// Reads one file as text: from the app's assets, or from disk in tests.
  final Future<String> Function(String path) _read;

  Future<GameContent> load() async {
    final strings = await _readObject(_stringsFile);
    String text(String key) => _value<String>(strings, key, _stringsFile);

    final rooms = <Room>[];
    for (final id in RoomId.values) {
      final file = '$_folder/rooms/${id.key}.json';
      rooms.add(_room(id, file, await _readObject(file), text));
    }

    final puzzles = _value<List<Object?>>(
      await _readObject(_puzzlesFile),
      'puzzles',
      _puzzlesFile,
    );
    final story = await _readObject(_storyFile);
    List<Object?> told(String key) =>
        _value<List<Object?>>(story, key, _storyFile);
    final cast = {
      for (final id in told('characters').cast<String>())
        id: Character(id: id, name: text('character.$id')),
    };
    final endings = [
      for (final entry in told('endings'))
        _ending(_object(entry, _storyFile), text),
    ];
    final json = await _readObject(_itemsFile);
    List<Object?> list(String key) =>
        _value<List<Object?>>(json, key, _itemsFile);
    return GameContent(
      rooms: RoomMap(rooms),
      journal: _journal(await _readObject(_journalFile), text),
      puzzles: puzzles.map((entry) => _puzzle(entry, text)).toList(),
      scenes: [
        for (final entry in told('scenes'))
          _scene(_object(entry, _storyFile), cast, endings, text),
      ],
      endings: endings,
      items: list('items').map((entry) => _item(entry, text)).toList(),
      uses: list('uses').map((entry) => _use(entry, text)).toList(),
      startItems: list('startItems').cast<String>().toList(),
      startClues: list('startClues').cast<String>().toList(),
    );
  }

  Room _room(
    RoomId id,
    String file,
    Map<String, Object?> json,
    String Function(String key) text,
  ) {
    if (json['id'] != id.key) {
      throw ContentException(file, '"id" must be "${id.key}"');
    }

    RoomObject object(Object? value) {
      final entry = _object(value, file);
      final name = _value<String>(entry, 'id', file);
      final key = '${id.key}.$name';
      final label = text('$key.label');
      final area = _area(entry, '$file ($name)');
      if (!entry.containsKey('exit')) {
        return ExaminableObject(
          id: name,
          label: label,
          area: area,
          interactions: _interactions(entry, 'interactions', key, file, text),
        );
      }
      final to = RoomId.tryParse(_value<String>(entry, 'exit', file));
      if (to == null) {
        throw ContentException(file, '"$name" leads to an unknown room');
      }
      if (!entry.containsKey('opens')) {
        return RoomExit(id: name, label: label, area: area, to: to);
      }
      return RoomExit(
        id: name,
        label: label,
        area: area,
        to: to,
        opens: _condition(entry['opens'], file),
        closed: entry.containsKey('closed')
            ? _interactions(entry, 'closed', key, file, text)
            : [Interaction(text: text('$key.closed'))],
      );
    }

    return Room(
      id: id,
      title: text('${id.key}.title'),
      objects: _value<List<Object?>>(json, 'objects', file).map(object),
      arrivals: json.containsKey('arrivals')
          ? _interactions(json, 'arrivals', '${id.key}.arrival', file, text)
          : const [],
    );
  }

  JournalContent _journal(
    Map<String, Object?> json,
    String Function(String key) text,
  ) {
    const file = _journalFile;
    Iterable<Map<String, Object?>> entries(
      Map<String, Object?> from,
      String key,
    ) => _value<List<Object?>>(from, key, file).map((it) => _object(it, file));

    Clue clue(Map<String, Object?> entry) {
      final id = _value<String>(entry, 'id', file);
      final room = RoomId.tryParse(_value<String>(entry, 'room', file));
      if (room == null) throw ContentException(file, '$id is in no known room');
      return Clue(
        id: id,
        title: text('clue.$id.title'),
        text: text('clue.$id.text'),
        room: room,
        pictureObject: _value<String?>(entry, 'object', file),
        pictureItem: _value<String?>(entry, 'item', file),
      );
    }

    Connection connection(Map<String, Object?> entry) {
      final id = _value<String>(entry, 'id', file);
      return Connection(
        id: id,
        first: _value<String>(entry, 'first', file),
        second: _value<String>(entry, 'second', file),
        title: text('link.$id.title'),
        insight: text('link.$id.insight'),
      );
    }

    Theory theory(Map<String, Object?> entry) {
      final id = _value<String>(entry, 'id', file);
      return Theory(
        id: id,
        question: text('theory.$id.question'),
        stages: [
          for (final stage in entries(entry, 'stages'))
            TheoryStage(
              when: _condition(stage['when'], file),
              certainty:
                  Certainty.tryParse(
                    _value<String>(stage, 'certainty', file),
                  ) ??
                  (throw ContentException(file, '$id has an unknown certainty')),
              text: text('theory.$id.${_value<String>(stage, 'text', file)}'),
            ),
        ],
      );
    }

    Person person(Map<String, Object?> entry) {
      final id = _value<String>(entry, 'id', file);
      return Person(
        id: id,
        name: text('person.$id.name'),
        notes: _interactions(entry, 'notes', 'person.$id', file, text),
      );
    }

    return JournalContent(
      clues: entries(json, 'clues').map(clue).toList(),
      connections: entries(json, 'connections').map(connection).toList(),
      theories: entries(json, 'theories').map(theory).toList(),
      people: entries(json, 'people').map(person).toList(),
    );
  }

  Ending _ending(Map<String, Object?> json, String Function(String) text) {
    final id = _value<String>(json, 'id', _storyFile);
    return Ending(
      id: id,
      title: text('ending.$id.title'),
      closing: text('ending.$id.closing'),
      opens: json.containsKey('opens')
          ? _condition(json['opens'], _storyFile)
          : const Always(),
    );
  }

  Scene _scene(
    Map<String, Object?> json,
    Map<String, Character> cast,
    List<Ending> endings,
    String Function(String key) text,
  ) {
    const file = _storyFile;
    final id = _value<String>(json, 'id', file);
    Condition when(Map<String, Object?> from) =>
        from.containsKey('when') ? _condition(from['when'], file) : const Always();
    Iterable<Map<String, Object?>> entries(
      Map<String, Object?> from,
      String key,
    ) => (_value<List<Object?>?>(from, key, file) ?? const []).map(
      (it) => _object(it, file),
    );

    SceneChoice choice(Map<String, Object?> entry) {
      final name = _value<String>(entry, 'id', file);
      // An answer that brings an ending is offered when the ending is.
      final ending = _value<String?>(entry, 'ending', file);
      final opens = endings.where((it) => it.id == ending).firstOrNull?.opens;
      return SceneChoice(
        id: name,
        text: text('scene.$id.answer.$name'),
        next: _value<String?>(entry, 'next', file),
        when: opens ?? when(entry),
        isOnce: _value<bool?>(entry, 'once', file) ?? false,
        effects: [
          ..._effects(entry, file),
          if (ending != null) Decide(Ending.decision, ending),
        ],
      );
    }

    ScenePart part(Map<String, Object?> entry) {
      final name = _value<String>(entry, 'id', file);
      final lines = <SceneLine>[];
      for (final line in entries(entry, 'lines')) {
        final speaker = _value<String?>(line, 'speaker', file);
        if (speaker != null && !cast.containsKey(speaker)) {
          throw ContentException(file, '"$speaker" is not a character');
        }
        lines.add(
          SceneLine(
            speaker: cast[speaker],
            text: text('scene.$id.$name.${lines.length + 1}'),
            when: when(line),
          ),
        );
      }
      return ScenePart(
        id: name,
        lines: lines,
        choices: entries(entry, 'choices').map(choice).toList(),
        effects: _effects(entry, file),
        next: _value<String?>(entry, 'next', file),
      );
    }

    return Scene(id: id, parts: entries(json, 'parts').map(part).toList());
  }

  Puzzle _puzzle(Object? value, String Function(String key) text) {
    const file = _puzzlesFile;
    final entry = _object(value, file);
    final id = _value<String>(entry, 'id', file);
    final key = 'puzzle.$id';
    final PuzzleRules rules;
    try {
      rules = _rules(entry, key, text);
    } on ArgumentError catch (error) {
      throw ContentException(file, '$id: ${error.message}');
    }
    return Puzzle(
      id: id,
      title: text('$key.title'),
      objective: text('$key.objective'),
      rules: rules,
      // What solves these is an item, and its use has its own text.
      success: rules is ItemRules ? '' : text('$key.success'),
      hints: [
        for (var i = 1; i <= Puzzle.hintCount; i++) text('$key.hint$i'),
      ],
      replies: {for (final it in rules.replies) it: text('$key.$it')},
      details: [
        for (var i = 1; i <= (_value<int?>(entry, 'details', file) ?? 0); i++)
          text('$key.detail$i'),
      ],
      effects: _effects(entry, file),
      isOpenAtStart: _value<bool?>(entry, 'isOpenAtStart', file) ?? false,
    );
  }

  PuzzleRules _rules(
    Map<String, Object?> entry,
    String key,
    String Function(String key) text,
  ) {
    const file = _puzzlesFile;
    List<int> numbers(String field) =>
        _value<List<Object?>>(entry, field, file).cast<int>().toList();
    final kind = _value<String>(entry, 'kind', file);
    switch (kind) {
      case 'item':
        return const ItemRules();
      case 'clock':
        final [startHour, startMinute] = numbers('start');
        final [hour, minute] = numbers('answer');
        return ClockRules(
          startHour: startHour % ClockRules.positions,
          startStep: startMinute ~/ ClockRules.minutesInStep,
          hour: hour % ClockRules.positions,
          step: minute ~/ ClockRules.minutesInStep,
        );
      case 'linked_lamps':
        final lit = numbers('lit').toSet();
        final count = _value<int>(entry, 'lamps', file);
        return LinkedLampsRules([
          for (var i = 1; i <= count; i++) lit.contains(i) ? 1 : 0,
        ]);
      case 'page_diff':
        final count = _value<int>(entry, 'sentences', file);
        return PageDiffRules(
          copy: [for (var i = 1; i <= count; i++) text('$key.copy$i')],
          page: [for (var i = 1; i <= count; i++) text('$key.page$i')],
        );
      case 'dial_code':
        return DialCodeRules(_value<String>(entry, 'word', file));
      case 'tube_routing':
        return const TubeRoutingRules();
      case 'ink_test':
        return InkTestRules(numbers('inks'));
      case 'strip_order':
        return StripOrderRules(
          start: numbers('start'),
          answer: numbers('answer'),
          nicks: numbers('nicks'),
        );
      case 'stitch_path':
        return StitchPathRules(
          holes: _value<int>(entry, 'holes', file),
          stitches: numbers('stitches'),
          knots: numbers('knots'),
        );
      case 'seating':
        return SeatingRules(numbers('answer'));
      case 'testimony':
        return TestimonyRules(
          evidence: _value<List<Object?>>(entry, 'evidence', file).cast(),
          disproof: [
            for (final it in _value<List<Object?>>(entry, 'disproof', file))
              (it! as List<Object?>).cast<String>(),
          ],
        );
      case 'stair_route':
        return const StairRouteRules();
      case 'shelf_balance':
        return ShelfBalanceRules(numbers('weights'));
      case 'name_fragments':
        return NameFragmentRules(
          first: _value<String>(entry, 'first', file),
          last: _value<String>(entry, 'last', file),
          fragments: _value<List<Object?>>(entry, 'fragments', file).cast(),
        );
      default:
        throw ContentException(file, 'unknown kind of puzzle "$kind"');
    }
  }

  Item _item(Object? value, String Function(String key) text) {
    final entry = _object(value, _itemsFile);
    final id = _value<String>(entry, 'id', _itemsFile);
    final key = 'item.$id';
    return Item(
      id: id,
      name: text('$key.name'),
      looks: _interactions(entry, 'looks', key, _itemsFile, text),
      refusal: text('$key.refusal'),
    );
  }

  ItemUse _use(Object? value, String Function(String key) text) {
    final entry = _object(value, _itemsFile);
    return ItemUse(
      item: _value<String>(entry, 'item', _itemsFile),
      on: _value<String>(entry, 'on', _itemsFile),
      interactions: _interactions(
        entry,
        'interactions',
        'use',
        _itemsFile,
        text,
      ),
    );
  }

  /// Reads a list of interactions. Without one, the text is `[key].text`.
  List<Interaction> _interactions(
    Map<String, Object?> entry,
    String field,
    String key,
    String file,
    String Function(String key) text,
  ) {
    if (!entry.containsKey(field)) {
      return [Interaction(text: text('$key.text'))];
    }
    return [
      for (final value in _value<List<Object?>>(entry, field, file))
        _interaction(_object(value, file), key, file, text),
    ];
  }

  Interaction _interaction(
    Map<String, Object?> json,
    String key,
    String file,
    String Function(String key) text,
  ) {
    final puzzle = _value<String?>(json, 'openPuzzle', file);
    final scene = _value<String?>(json, 'playScene', file);
    return Interaction(
      text: puzzle != null
          ? text('puzzle.$puzzle.objective')
          : scene != null
          ? ''
          : text('$key.${_value<String>(json, 'text', file)}'),
      when: json.containsKey('when')
          ? _condition(json['when'], file)
          : const Always(),
      effects: [
        ..._effects(json, file),
        if (puzzle != null) OpenPuzzle(puzzle),
        if (scene != null) PlayScene(scene),
      ],
    );
  }

  List<Effect> _effects(Map<String, Object?> json, String file) => [
    if (json.containsKey('effects'))
      for (final value in _value<List<Object?>>(json, 'effects', file))
        _effect(value, file),
  ];

  Condition _condition(Object? json, String file) => switch (json) {
    {'item': final String id} => HasItem(id),
    {'clue': final String id} => HasClue(id),
    {'flag': final String id} => HasFlag(id),
    {'link': final String id} => HasLink(id),
    {'puzzle': final String id} => HasSolved(id),
    {'scene': final String id} => HasSeen(id),
    {'decided': final String id, 'as': final String option} => HasDecided(
      id,
      option,
    ),
    {'decided': final String id} => HasDecided(id),
    {'not': final Object inner} => Not(_condition(inner, file)),
    {'all': final List<Object?> inner} => AllOf([
      for (final value in inner) _condition(value, file),
    ]),
    {'any': final List<Object?> inner} => AnyOf([
      for (final value in inner) _condition(value, file),
    ]),
    _ => throw ContentException(file, 'unknown condition $json'),
  };

  Effect _effect(Object? json, String file) => switch (json) {
    {'addItem': final String id} => AddItem(id),
    {'addClue': final String id} => AddClue(id),
    {'setFlag': final String id} => SetFlag(id),
    {'solvePuzzle': final String id} => SolvePuzzle(id),
    {'playScene': final String id} => PlayScene(id),
    {'decide': final String id, 'as': final String option} => Decide(
      id,
      option,
    ),
    _ => throw ContentException(file, 'unknown effect $json'),
  };

  static Map<String, Object?> _object(Object? value, String file) {
    if (value is Map<String, Object?>) return value;
    throw ContentException(file, 'expected an object, but found $value');
  }

  HitArea _area(Map<String, Object?> entry, String where) {
    final json = _value<Map<String, Object?>>(entry, 'hitArea', where);
    double side(String key) => _value<num>(json, key, where).toDouble();
    return HitArea(side('x'), side('y'), side('w'), side('h'));
  }

  Future<Map<String, Object?>> _readObject(String file) async {
    final Object? json;
    try {
      json = jsonDecode(await _read(file));
    } on FormatException catch (error) {
      throw ContentException(file, 'is not valid JSON: ${error.message}');
    }
    if (json is Map<String, Object?>) return json;
    throw ContentException(file, 'must hold one JSON object');
  }

  static T _value<T>(Map<String, Object?> json, String key, String where) {
    final value = json[key];
    if (value is T) return value;
    throw ContentException(where, '"$key" is missing or has the wrong type');
  }
}
