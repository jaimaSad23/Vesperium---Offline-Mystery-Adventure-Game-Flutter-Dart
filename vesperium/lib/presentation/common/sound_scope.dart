import 'package:flutter/widgets.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/domain/sound/sounds.dart';

/// Gives every screen the sound, and silences it while the app is away.
class SoundScope extends StatefulWidget {
  const SoundScope({required this.sound, required this.child, super.key});

  final SoundController sound;
  final Widget child;

  static SoundController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_SoundMarker>();
    assert(scope != null, 'No SoundScope above this widget.');
    return scope!.sound;
  }

  @override
  State<SoundScope> createState() => _SoundScopeState();
}

class _SoundScopeState extends State<SoundScope> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => widget.sound.sleep(),
      onShow: () => widget.sound.wake(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _SoundMarker(sound: widget.sound, child: widget.child);
}

class _SoundMarker extends InheritedWidget {
  const _SoundMarker({required this.sound, required super.child});

  final SoundController sound;

  @override
  bool updateShouldNotify(_SoundMarker oldWidget) => oldWidget.sound != sound;
}

/// Plays [effect]. Short enough to use inside any callback.
void playSound(BuildContext context, SoundEffect effect) =>
    SoundScope.of(context).play(effect);
