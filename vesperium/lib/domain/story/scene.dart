import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/effect.dart';
import 'package:vesperium/domain/engine/game_state.dart';

/// Someone who speaks.
final class Character {
  const Character({required this.id, required this.name});

  final String id;
  final String name;
}

/// One thing said, or told when there is no [speaker].
final class SceneLine {
  const SceneLine({
    required this.text,
    this.speaker,
    this.when = const Always(),
  });

  final Character? speaker;
  final String text;

  /// Left out unless this is true.
  final Condition when;
}

/// Something the player can answer.
final class SceneChoice {
  const SceneChoice({
    required this.id,
    required this.text,
    this.next,
    this.when = const Always(),
    this.isOnce = false,
    this.effects = const [],
  });

  /// Unique within its scene.
  final String id;
  final String text;

  /// The part of the scene that follows. Without one, the scene ends.
  final String? next;

  /// Not offered unless this is true.
  final Condition when;

  /// Whether it is no longer offered once it has been chosen.
  final bool isOnce;
  final List<Effect> effects;
}

/// A part of a scene: some lines, then choices, another part, or the end.
final class ScenePart {
  ScenePart({
    required this.id,
    required Iterable<SceneLine> lines,
    Iterable<SceneChoice> choices = const [],
    Iterable<Effect> effects = const [],
    this.next,
  }) : lines = List.unmodifiable(lines),
       choices = List.unmodifiable(choices),
       effects = List.unmodifiable(effects);

  final String id;
  final List<SceneLine> lines;
  final List<SceneChoice> choices;

  /// What happens when this part begins.
  final List<Effect> effects;

  /// The part that follows when there are no choices.
  final String? next;

  /// The first line from [from] on that is said in [state], or null.
  int? lineFrom(int from, GameState state) {
    for (var i = from; i < lines.length; i++) {
      if (lines[i].when.isMet(state)) return i;
    }
    return null;
  }

  Iterable<String> get _following => {
    for (final choice in choices) ?choice.next,
    if (choices.isEmpty) ?next,
  };

  bool get _canEnd => choices.isEmpty
      ? next == null
      : choices.any((it) => it.next == null);
}

/// A conversation or told event. Checked when created.
final class Scene {
  Scene({required this.id, required Iterable<ScenePart> parts})
    : parts = {for (final part in parts) part.id: part} {
    if (this.parts.length != parts.length) _fail('a part appears twice');
    _check();
  }

  static const String start = 'start';

  final String id;
  final Map<String, ScenePart> parts;

  /// The flag that remembers that a choice has been made.
  String flagFor(SceneChoice choice) => 'said.$id.${choice.id}';

  void _check() {
    if (!parts.containsKey(start)) _fail('there is no "$start"');
    final choices = <String>{};
    for (final part in parts.values) {
      if (!part.lines.any((it) => it.when is Always)) {
        _fail('"${part.id}" may have nothing to say');
      }
      for (final choice in part.choices) {
        if (!choices.add(choice.id)) _fail('choice "${choice.id}" repeats');
      }
      if (part.choices.isNotEmpty &&
          !part.choices.any((it) => it.when is Always && !it.isOnce)) {
        _fail('"${part.id}" may leave the player without an answer');
      }
      for (final next in part._following) {
        if (!parts.containsKey(next)) _fail('there is no part "$next"');
      }
    }
    final reached = <String>{start};
    final waiting = [start];
    while (waiting.isNotEmpty) {
      for (final next in parts[waiting.removeLast()]!._following) {
        if (reached.add(next)) waiting.add(next);
      }
    }
    // Every part must lead, sooner or later, to an end.
    final ending = {
      for (final part in parts.values)
        if (part._canEnd) part.id,
    };
    var before = -1;
    while (ending.length != before) {
      before = ending.length;
      for (final part in parts.values) {
        if (part._following.any(ending.contains)) ending.add(part.id);
      }
    }
    for (final id in parts.keys) {
      if (!reached.contains(id)) _fail('"$id" can never be reached');
      if (!ending.contains(id)) _fail('"$id" never ends');
    }
  }

  Never _fail(String fault) => throw ArgumentError('Scene "$id": $fault.');
}

/// Where the player is in a scene. Saved with the game.
typedef ScenePlace = ({String scene, String part, int line});

/// What is said now, and what can be answered.
final class SceneMoment {
  SceneMoment(Scene scene, ScenePart part, int index, GameState state)
    : line = part.lines[index],
      isLastLine = part.lineFrom(index + 1, state) == null,
      choices = part.lineFrom(index + 1, state) != null
          ? const []
          : [
              for (final choice in part.choices)
                if (choice.when.isMet(state) &&
                    !(choice.isOnce &&
                        state.flags.contains(scene.flagFor(choice))))
                  choice,
            ];

  final SceneLine line;

  /// Whether this part has nothing more to say.
  final bool isLastLine;

  /// Empty until the last line of a part that has choices.
  final List<SceneChoice> choices;
}

/// One way the chapter can end.
final class Ending {
  const Ending({
    required this.id,
    required this.title,
    required this.closing,
    this.opens = const Always(),
  });

  /// The decision whose options are the endings.
  static const String decision = 'name';

  /// Where that decision is made.
  static const String scene = 'finale';
  static const String part = 'choice';

  final String id;
  final String title;

  /// The last words of the chapter summary.
  final String closing;

  /// What the player must have understood for it to be offered.
  final Condition opens;
}
