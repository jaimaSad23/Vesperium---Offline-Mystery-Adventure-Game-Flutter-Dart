import 'package:vesperium/domain/content/interaction.dart';
import 'package:vesperium/domain/content/room_id.dart';
import 'package:vesperium/domain/engine/condition.dart';

/// A piece of evidence, as it is written in the journal.
final class Clue {
  const Clue({
    required this.id,
    required this.title,
    required this.text,
    required this.room,
    this.pictureObject,
    this.pictureItem,
  });

  final String id;
  final String title;
  final String text;

  /// Where it was found.
  final RoomId room;

  /// The object in [room] that illustrates it, if any.
  final String? pictureObject;

  /// The item that illustrates it, if any.
  final String? pictureItem;
}

/// Two clues that mean more together than apart.
final class Connection {
  const Connection({
    required this.id,
    required this.first,
    required this.second,
    required this.title,
    required this.insight,
  });

  final String id;
  final String first;
  final String second;
  final String title;
  final String insight;

  bool joins(String a, String b) =>
      (a == first && b == second) || (a == second && b == first);
}

enum Certainty {
  open('Open'),
  doubtful('Doubtful'),
  answered('Answered');

  const Certainty(this.label);

  final String label;

  static Certainty? tryParse(String name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// How far a question has come.
final class TheoryStage {
  const TheoryStage({
    required this.when,
    required this.certainty,
    required this.text,
  });

  final Condition when;
  final Certainty certainty;
  final String text;
}

/// A question the player is working on. The last stage that applies counts.
final class Theory {
  const Theory({
    required this.id,
    required this.question,
    required this.stages,
  });

  final String id;
  final String question;
  final List<TheoryStage> stages;
}

/// Someone the player has heard of. Notes appear as they are learned.
final class Person {
  const Person({required this.id, required this.name, required this.notes});

  final String id;
  final String name;
  final List<Interaction> notes;
}

final class JournalContent {
  JournalContent({
    required Iterable<Clue> clues,
    required Iterable<Connection> connections,
    required Iterable<Theory> theories,
    required Iterable<Person> people,
  }) : clues = Map.unmodifiable({for (final clue in clues) clue.id: clue}),
       connections = List.unmodifiable(connections),
       theories = List.unmodifiable(theories),
       people = List.unmodifiable(people);

  final Map<String, Clue> clues;
  final List<Connection> connections;
  final List<Theory> theories;
  final List<Person> people;
}
