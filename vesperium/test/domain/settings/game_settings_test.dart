import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/settings/game_settings.dart';

void main() {
  test('volumes always stay between 0 and 1', () {
    final settings = GameSettings(ambienceVolume: -3, effectsVolume: 9);
    expect(settings.ambienceVolume, 0);
    expect(settings.effectsVolume, 1);
    expect(GameSettings(ambienceVolume: double.nan).ambienceVolume, 0);
  });

  test('copyWith changes only what it is given', () {
    final before = GameSettings(muted: true, ambienceVolume: 0.3);
    final after = before.copyWith(textSize: TextSize.large);
    expect(after.textSize, TextSize.large);
    expect(after.muted, isTrue);
    expect(after.ambienceVolume, 0.3);
    expect(after, isNot(before));
    expect(after.copyWith(textSize: TextSize.standard), before);
  });

  test('text size keys are stable, and unknown keys fall back', () {
    expect(TextSize.values.map((size) => size.key), [
      'standard',
      'large',
      'extra_large',
    ]);
    expect(TextSize.fromKey('extra_large'), TextSize.extraLarge);
    expect(TextSize.fromKey('gigantic'), TextSize.standard);
    expect(TextSize.fromKey(null), TextSize.standard);
  });
}
