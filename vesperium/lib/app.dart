import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/loading/loading_screen.dart';
import 'package:vesperium/presentation/theme/vesperium_theme.dart';

/// The root widget: theme, settings and the first screen.
class VesperiumApp extends StatelessWidget {
  const VesperiumApp({
    required this.settings,
    required this.prepareArt,
    super.key,
  });

  final SettingsController settings;

  /// Draws the title scene ahead of time, so the menu animates smoothly.
  final Future<void> Function() prepareArt;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      settings: settings,
      child: MaterialApp(
        title: 'Vesperium',
        debugShowCheckedModeBanner: false,
        theme: buildVesperiumTheme(),
        builder: (context, child) => _GameTextScale(child: child!),
        home: LoadingScreen(
          load: () => Future.wait([settings.load(), prepareArt()]),
        ),
      ),
    );
  }
}

/// Combines the phone's text size with the one chosen in the game.
class _GameTextScale extends StatelessWidget {
  const _GameTextScale({required this.child});

  static const double _largest = 2;
  static const double _sample = 16;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final chosen = SettingsScope.of(context).value.textSize.scale;
    final phone = MediaQuery.textScalerOf(context).scale(_sample) / _sample;
    final combined = (phone * chosen).clamp(0.8, _largest).toDouble();
    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(combined)),
      child: child,
    );
  }
}
