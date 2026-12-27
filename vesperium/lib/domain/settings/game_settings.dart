/// How large text is drawn, on top of the phone's own text size.
enum TextSize {
  standard('standard', 1),
  large('large', 1.2),
  extraLarge('extra_large', 1.4);

  const TextSize(this.key, this.scale);

  /// The value written to storage. Must not change after release.
  final String key;
  final double scale;

  static TextSize fromKey(String? key) => values.firstWhere(
    (size) => size.key == key,
    orElse: () => TextSize.standard,
  );
}

/// The player's preferences. Immutable; use [copyWith] to change one.
final class GameSettings {
  GameSettings({
    double ambienceVolume = 0.6,
    double effectsVolume = 0.8,
    this.muted = false,
    this.textSize = TextSize.standard,
    this.reduceMotion = false,
    this.showObjects = false,
    this.instantText = false,
    this.highContrast = false,
    this.vibration = true,
  }) : ambienceVolume = _volume(ambienceVolume),
       effectsVolume = _volume(effectsVolume);

  final double ambienceVolume;
  final double effectsVolume;
  final bool muted;
  final TextSize textSize;
  final bool reduceMotion;

  /// Whether rooms mark the objects that can be touched.
  final bool showObjects;

  /// Whether speech appears all at once instead of letter by letter.
  final bool instantText;

  /// Whether text is brighter and the scene behind it darker.
  final bool highContrast;

  /// Whether puzzles answer with a touch of vibration.
  final bool vibration;

  GameSettings copyWith({
    double? ambienceVolume,
    double? effectsVolume,
    bool? muted,
    TextSize? textSize,
    bool? reduceMotion,
    bool? showObjects,
    bool? instantText,
    bool? highContrast,
    bool? vibration,
  }) {
    return GameSettings(
      ambienceVolume: ambienceVolume ?? this.ambienceVolume,
      effectsVolume: effectsVolume ?? this.effectsVolume,
      muted: muted ?? this.muted,
      textSize: textSize ?? this.textSize,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      showObjects: showObjects ?? this.showObjects,
      instantText: instantText ?? this.instantText,
      highContrast: highContrast ?? this.highContrast,
      vibration: vibration ?? this.vibration,
    );
  }

  static double _volume(double value) =>
      value.isNaN ? 0 : value.clamp(0, 1).toDouble();

  @override
  bool operator ==(Object other) =>
      other is GameSettings &&
      other.ambienceVolume == ambienceVolume &&
      other.effectsVolume == effectsVolume &&
      other.muted == muted &&
      other.textSize == textSize &&
      other.reduceMotion == reduceMotion &&
      other.showObjects == showObjects &&
      other.instantText == instantText &&
      other.highContrast == highContrast &&
      other.vibration == vibration;

  @override
  int get hashCode => Object.hash(
    ambienceVolume,
    effectsVolume,
    muted,
    textSize,
    reduceMotion,
    showObjects,
    instantText,
    highContrast,
    vibration,
  );
}
