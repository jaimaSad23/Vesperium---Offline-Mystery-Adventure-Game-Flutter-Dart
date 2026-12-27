import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/item.dart';
import 'package:vesperium/domain/content/journal_content.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/content/room_map.dart';
import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/puzzles/item_rules.dart';
import 'package:vesperium/domain/puzzles/puzzle.dart';

/// Everything the chapter contains, checked when created.
///
/// Throws an [ArgumentError] naming the fault if anything refers to something
/// that does not exist, can never be found, or has no answer.
final class GameContent {
  GameContent({
    required this.rooms,
    required this.journal,
    required Iterable<Puzzle> puzzles,
    required Iterable<Item> items,
    required Iterable<ItemUse> uses,
    required Iterable<String> startItems,
    required Iterable<String> startClues,
  }) : items = {for (final item in items) item.id: item},
       puzzles = {for (final puzzle in puzzles) puzzle.id: puzzle},
       uses = List.unmodifiable(uses),
       startItems = List.unmodifiable(startItems),
       startClues = List.unmodifiable(startClues) {
    if (this.items.length != items.length) _fail('an item appears twice');
    if (this.puzzles.length != puzzles.length) _fail('a puzzle appears twice');
    _check();
  }

  final RoomMap rooms;
  final JournalContent journal;
  final Map<String, Item> items;
  final Map<String, Puzzle> puzzles;
  final List<ItemUse> uses;
  final List<String> startItems;
  final List<String> startClues;

  void _check() {
    final lists = <String, List<Interaction>>{
      for (final room in rooms.rooms)
        for (final object in room.objects.whereType<ExaminableObject>())
          '${room.id.key}.${object.id}': object.interactions,
      for (final item in items.values) 'item ${item.id}': item.looks,
    };
    final objects = {
      for (final room in rooms.rooms)
        for (final object in room.objects) '${room.id.key}.${object.id}',
    };
    final all = [
      ...lists.values.expand((list) => list),
      ...uses.expand((use) => use.interactions),
    ];

    // Only what some effect gives, or the player starts with, can be had.
    final given = [
      ...all.expand((it) => it.effects),
      ...puzzles.values.expand((it) => it.effects),
    ];
    _checkPuzzles(given);
    final foundItems = {
      ...startItems,
      ...given.whereType<AddItem>().map((effect) => effect.id),
    };
    final foundClues = {
      ...startClues,
      ...given.whereType<AddClue>().map((effect) => effect.id),
    };
    final setFlags = given.whereType<SetFlag>().map((it) => it.id).toSet();

    for (final MapEntry(key: name, value: list) in lists.entries) {
      if (list.isEmpty || list.last.when is! Always) {
        _fail('$name has no answer that always applies');
      }
    }
    for (final item in items.values) {
      if (item.looks.any((look) => look.effects.isNotEmpty)) {
        _fail('looking at item "${item.id}" must not change anything');
      }
    }
    for (final id in foundItems) {
      if (!items.containsKey(id)) _fail('there is no item "$id"');
    }
    for (final id in items.keys) {
      if (!foundItems.contains(id)) _fail('item "$id" can never be found');
    }
    for (final id in foundClues) {
      if (!journal.clues.containsKey(id)) _fail('there is no clue "$id"');
    }
    for (final use in uses) {
      if (!items.containsKey(use.item)) _fail('there is no item "${use.item}"');
      if (!items.containsKey(use.on) && !objects.contains(use.on)) {
        _fail('"${use.item}" is used on "${use.on}", which does not exist');
      }
    }
    final links = journal.connections.map((it) => it.id).toSet();
    _checkJournal(objects, foundClues, links);
    final conditions = [
      ...all.map((it) => it.when),
      for (final room in rooms.rooms) ...room.exits.map((it) => it.opens),
      ...journal.people.expand((it) => it.notes).map((note) => note.when),
      ...journal.theories.expand((it) => it.stages).map((it) => it.when),
    ];
    for (final part in conditions.expand((it) => it.parts)) {
      switch (part) {
        case HasItem(:final id) when !foundItems.contains(id):
          _fail('something waits for item "$id", which cannot be found');
        case HasClue(:final id) when !foundClues.contains(id):
          _fail('something waits for clue "$id", which cannot be found');
        case HasFlag(:final id) when !setFlags.contains(id):
          _fail('something waits for "$id", which never happens');
        case HasLink(:final id) when !links.contains(id):
          _fail('something waits for connection "$id", which does not exist');
        case HasSolved(:final id) when !puzzles.containsKey(id):
          _fail('something waits for puzzle "$id", which does not exist');
        default:
          break;
      }
    }
  }

  void _checkPuzzles(List<Effect> given) {
    final opened = given.whereType<OpenPuzzle>().map((it) => it.id).toSet();
    final solved = given.whereType<SolvePuzzle>().map((it) => it.id).toSet();
    for (final id in opened.union(solved)) {
      if (!puzzles.containsKey(id)) _fail('there is no puzzle "$id"');
    }
    for (final Puzzle(:id, :rules, :hints, :isOpenAtStart) in puzzles.values) {
      if (!isOpenAtStart && !opened.contains(id)) {
        _fail('puzzle "$id" can never be opened');
      }
      if (solved.contains(id) != rules is ItemRules) {
        _fail('puzzle "$id" is solved in the wrong way');
      }
      if (hints.length != Puzzle.hintCount) {
        _fail('puzzle "$id" does not have ${Puzzle.hintCount} hints');
      }
      if (!rules.isBoard(rules.start) || rules.isSolved(rules.start)) {
        _fail('puzzle "$id" does not start as a puzzle');
      }
    }
  }

  void _checkJournal(
    Set<String> objects,
    Set<String> foundClues,
    Set<String> links,
  ) {
    for (final clue in journal.clues.values) {
      final object = clue.pictureObject;
      if (object != null && !objects.contains('${clue.room.key}.$object')) {
        _fail('clue "${clue.id}" pictures "$object", which does not exist');
      }
      final item = clue.pictureItem;
      if (item != null && !items.containsKey(item)) {
        _fail('clue "${clue.id}" pictures "$item", which does not exist');
      }
    }
    if (links.length != journal.connections.length) {
      _fail('a connection appears twice');
    }
    final pairs = <String>{};
    for (final connection in journal.connections) {
      final pair = [connection.first, connection.second]..sort();
      if (pair.first == pair.last || !pairs.add('$pair')) {
        _fail('"${connection.id}" does not join a new pair of clues');
      }
      for (final id in pair) {
        if (!foundClues.contains(id)) {
          _fail('"${connection.id}" needs clue "$id", which cannot be found');
        }
      }
    }
  }

  static Never _fail(String fault) => throw ArgumentError('Content: $fault.');
}
