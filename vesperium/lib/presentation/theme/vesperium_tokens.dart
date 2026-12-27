import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';

/// Spacing steps, in logical pixels.
abstract final class VesperiumSpace {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;

  /// The smallest height or width of anything that can be touched.
  static const double touchTarget = 48;
}

/// How long movement takes.
abstract final class VesperiumMotion {
  static const Duration press = Duration(milliseconds: 150);
  static const Duration page = Duration(milliseconds: 450);
  static const Duration enter = Duration(milliseconds: 1100);
  static const Duration pageReduced = Duration(milliseconds: 120);

  /// One full loop of drifting dust and lamplight.
  static const Duration atmosphere = Duration(seconds: 40);

  /// Walking up to a door, and again out of the dark on the other side.
  static const Duration walk = Duration(milliseconds: 650);
  static const Duration walkReduced = Duration(milliseconds: 120);

  /// A panel coming out of the dark, or going back into it.
  static const Duration panel = Duration(milliseconds: 260);

  /// Something new being noticed: an item found, a clue counted.
  static const Duration notice = Duration(milliseconds: 700);

  /// One breath of someone who is listening.
  static const Duration breath = Duration(milliseconds: 4600);

  /// Leaning closer to something.
  static const Duration lean = Duration(milliseconds: 420);

  /// Turning a page of the journal, and drawing a thread between clues.
  static const Duration turnPage = Duration(milliseconds: 520);
  static const Duration thread = Duration(milliseconds: 1400);

  /// The burst of light under a fingertip.
  static const Duration touch = Duration(milliseconds: 620);

  /// A lamp catching, and the light that passes over a solved puzzle.
  static const Duration lamp = Duration(milliseconds: 260);
  static const Duration solved = Duration(milliseconds: 1100);

  /// How long one letter of speech takes to appear.
  static const Duration letter = Duration(milliseconds: 20);

  /// The name of a room, shown on arrival.
  static const Duration roomTitle = Duration(milliseconds: 3200);

  /// How long objects glint when the player looks for them.
  static const Duration glint = Duration(milliseconds: 2200);

  /// How often light passes over the title.
  static const Duration titleGleam = Duration(seconds: 7);

  /// How long a list of things takes to appear, from first to last.
  static const Duration reveal = Duration(milliseconds: 1500);
  static const Duration letterReveal = Duration(milliseconds: 4200);

  /// Long enough for the emblem to be drawn and the title read.
  static const Duration titleCard = Duration(milliseconds: 2400);
}

/// The game's text styles, available from any widget as `context.tokens`.
@immutable
class VesperiumTokens extends ThemeExtension<VesperiumTokens> {
  const VesperiumTokens({
    required this.display,
    required this.title,
    required this.menu,
    required this.heading,
    required this.body,
    required this.note,
    required this.letter,
  });

  static const String _titles = 'CormorantGaramond';
  static const String _reading = 'Literata';

  static const VesperiumTokens standard = VesperiumTokens(
    display: TextStyle(
      fontFamily: _titles,
      fontWeight: FontWeight.w600,
      fontSize: 54,
      height: 1.1,
      letterSpacing: 7,
      color: VesperiumColors.antiqueGold,
    ),
    title: TextStyle(
      fontFamily: _titles,
      fontWeight: FontWeight.w600,
      fontSize: 30,
      height: 1.15,
      letterSpacing: 1,
      color: VesperiumColors.antiqueGold,
    ),
    menu: TextStyle(
      fontFamily: _titles,
      fontWeight: FontWeight.w600,
      fontSize: 23,
      height: 1.15,
      letterSpacing: 0.8,
      color: VesperiumColors.parchment,
    ),
    heading: TextStyle(
      fontFamily: _titles,
      fontWeight: FontWeight.w600,
      fontSize: 21,
      height: 1.2,
      letterSpacing: 0.6,
      color: VesperiumColors.candlelight,
    ),
    body: TextStyle(
      fontFamily: _reading,
      fontSize: 15,
      height: 1.5,
      color: VesperiumColors.parchment,
    ),
    note: TextStyle(
      fontFamily: _reading,
      fontSize: 13,
      height: 1.45,
      color: VesperiumColors.fadedParchment,
    ),
    letter: TextStyle(
      fontFamily: _reading,
      fontStyle: FontStyle.italic,
      fontSize: 17,
      height: 1.6,
      color: VesperiumColors.darkWood,
    ),
  );

  /// The same styles in the brightest colours of the palette.
  VesperiumTokens get highContrast => copyWith(
    display: display.copyWith(color: VesperiumColors.candlelight),
    title: title.copyWith(color: VesperiumColors.candlelight),
    menu: menu.copyWith(color: VesperiumColors.gleam),
    heading: heading.copyWith(color: VesperiumColors.gleam),
    body: body.copyWith(color: VesperiumColors.gleam),
    note: note.copyWith(color: VesperiumColors.parchment),
  );

  final TextStyle display;
  final TextStyle title;
  final TextStyle menu;
  final TextStyle heading;
  final TextStyle body;
  final TextStyle note;
  final TextStyle letter;

  @override
  VesperiumTokens copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? menu,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? note,
    TextStyle? letter,
  }) {
    return VesperiumTokens(
      display: display ?? this.display,
      title: title ?? this.title,
      menu: menu ?? this.menu,
      heading: heading ?? this.heading,
      body: body ?? this.body,
      note: note ?? this.note,
      letter: letter ?? this.letter,
    );
  }

  @override
  VesperiumTokens lerp(VesperiumTokens? other, double t) {
    if (other == null) return this;
    return VesperiumTokens(
      display: TextStyle.lerp(display, other.display, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      menu: TextStyle.lerp(menu, other.menu, t)!,
      heading: TextStyle.lerp(heading, other.heading, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      note: TextStyle.lerp(note, other.note, t)!,
      letter: TextStyle.lerp(letter, other.letter, t)!,
    );
  }
}

extension VesperiumTokensContext on BuildContext {
  VesperiumTokens get tokens => Theme.of(this).extension<VesperiumTokens>()!;
}
