import 'package:flutter/widgets.dart';
import 'package:vesperium/application/settings_controller.dart';

/// Gives every screen the settings, and rebuilds it when they change.
class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({
    required SettingsController settings,
    required super.child,
    super.key,
  }) : super(notifier: settings);

  static SettingsController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'No SettingsScope above this widget.');
    return scope!.notifier!;
  }
}

/// True when the player, or the phone, asks for stronger contrast.
bool highContrastOf(BuildContext context) =>
    SettingsScope.of(context).value.highContrast ||
    MediaQuery.highContrastOf(context);

/// True when the player, or the phone, asks for less movement.
bool reduceMotionOf(BuildContext context) =>
    SettingsScope.of(context).value.reduceMotion ||
    MediaQuery.disableAnimationsOf(context);
