import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/library_scene.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/loading/loading_screen.dart';
import 'package:vesperium/presentation/theme/vesperium_theme.dart';

/// The root widget: theme, settings, the game and the first screen.
class VesperiumApp extends StatelessWidget {
  const VesperiumApp({
    required this.settings,
    required this.game,
    required this.art,
    required this.sound,
    super.key,
  });

  final SettingsController settings;

  final GameController game;
  final ArtCache art;
  final SoundController sound;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      settings: settings,
      child: GameScope(
        game: game,
        art: art,
        child: SoundScope(
          sound: sound,
          child: MaterialApp(
            title: 'Vesperium',
            debugShowCheckedModeBanner: false,
            theme: buildVesperiumTheme(),
            builder: (context, child) => _ReadingComfort(child: child!),
            home: LoadingScreen(
              load: () => Future.wait([
                settings.load(),
                game.load(),
                LibraryScene.prepare(art),
                sound.load(),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Applies the player's reading settings to every screen: contrast, and the
/// phone's text size combined with the one chosen in the game.
class _ReadingComfort extends StatelessWidget {
  const _ReadingComfort({required this.child});

  static const double _largest = 2;
  static const double _sample = 16;
  static final ThemeData _normal = buildVesperiumTheme();
  static final ThemeData _bright = buildVesperiumTheme(highContrast: true);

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
      child: Theme(
        data: highContrastOf(context) ? _bright : _normal,
        child: child,
      ),
    );
  }
}
