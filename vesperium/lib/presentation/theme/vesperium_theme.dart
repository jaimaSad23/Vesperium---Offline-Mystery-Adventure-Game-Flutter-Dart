import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Dresses the few Material widgets the game uses in the Vesperium style.
ThemeData buildVesperiumTheme({bool highContrast = false}) {
  const scheme = ColorScheme.dark(
    primary: VesperiumColors.antiqueGold,
    onPrimary: VesperiumColors.midnight,
    secondary: VesperiumColors.candlelight,
    onSecondary: VesperiumColors.midnight,
    surface: VesperiumColors.midnight,
    onSurface: VesperiumColors.parchment,
    onSurfaceVariant: VesperiumColors.fadedParchment,
    outline: VesperiumColors.antiqueGold,
  );
  const gold = VesperiumColors.antiqueGold;
  final glow = VesperiumColors.candlelight.withValues(alpha: 0.12);

  Color whenOn(Set<WidgetState> states, Color on, Color off) =>
      states.contains(WidgetState.selected) ? on : off;

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: VesperiumColors.midnight,
    fontFamily: VesperiumTokens.standard.body.fontFamily,
    splashFactory: NoSplash.splashFactory,
    focusColor: glow,
    hoverColor: glow,
    highlightColor: glow,
    extensions: [
      highContrast
          ? VesperiumTokens.standard.highContrast
          : VesperiumTokens.standard,
    ],
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      activeTrackColor: gold,
      inactiveTrackColor: VesperiumColors.mutedViolet,
      thumbColor: VesperiumColors.candlelight,
      overlayColor: glow,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => whenOn(
          states,
          VesperiumColors.midnight,
          VesperiumColors.fadedParchment,
        ),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => whenOn(states, gold, VesperiumColors.midnight),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => whenOn(states, gold, VesperiumColors.fadedParchment),
      ),
    ),
  );
}
