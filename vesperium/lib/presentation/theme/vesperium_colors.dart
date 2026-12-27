import 'package:flutter/widgets.dart';

/// The palette from GAME_DESIGN.md, section 9. No other UI file defines
/// colours; painted scenes keep their own shades beside the painting code.
abstract final class VesperiumColors {
  static const Color midnight = Color(0xFF0E1424);
  static const Color inkBlue = Color(0xFF1B2540);
  static const Color mutedViolet = Color(0xFF6E5A8A);
  static const Color antiqueGold = Color(0xFFC9A45C);
  static const Color candlelight = Color(0xFFF2D9A0);
  static const Color darkWood = Color(0xFF3A261C);
  static const Color parchment = Color(0xFFEADFC8);

  /// The light behind the forbidden door. Decoration only, never text.
  static const Color violetLight = Color(0xFF8E63E8);

  /// Words on paper that the house has written.
  static const Color violetInk = Color(0xFF4A2F78);

  /// The brightest point of polished gold.
  static const Color gleam = Color(0xFFFFF3D0);

  /// Secondary text on dark panels.
  static const Color fadedParchment = Color(0xFFB9AF9C);

  /// The text pairings the interface uses, checked for contrast by a test.
  static const List<(Color text, Color background)> textPairings = [
    (parchment, midnight),
    (parchment, inkBlue),
    (fadedParchment, midnight),
    (fadedParchment, inkBlue),
    (antiqueGold, midnight),
    (antiqueGold, inkBlue),
    (candlelight, midnight),
    (candlelight, inkBlue),
    (gleam, midnight),
    (gleam, inkBlue),
    (darkWood, parchment),
    (violetInk, parchment),
    (candlelight, darkWood),
    (midnight, antiqueGold),
  ];
}
