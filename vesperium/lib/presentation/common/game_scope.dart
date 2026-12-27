import 'package:flutter/widgets.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/presentation/common/art_cache.dart';

/// Gives every screen the game, and rebuilds it when the game changes.
class GameScope extends InheritedNotifier<GameController> {
  const GameScope({
    required GameController game,
    required this.art,
    required super.child,
    super.key,
  }) : super(notifier: game);

  final ArtCache art;

  static GameController of(BuildContext context) => _find(context).notifier!;

  static ArtCache artOf(BuildContext context) => _find(context).art;

  static GameScope _find(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'No GameScope above this widget.');
    return scope!;
  }
}
