import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/domain/settings/game_settings.dart';
import 'package:vesperium/domain/sound/sounds.dart';

import '../helpers/app_harness.dart';

void main() {
  late FakeAudioService audio;
  late SettingsController settings;
  late SoundController sound;

  setUp(() {
    audio = FakeAudioService();
    settings = SettingsController(FakeSettingsRepository());
    sound = SoundController(audio, settings);
  });

  tearDown(() {
    sound.dispose();
    settings.dispose();
  });

  test('nothing is heard before the sounds are ready', () async {
    sound
      ..surround(Ambience.title)
      ..play(SoundEffect.press);
    expect(audio.ambiences, isEmpty);
    expect(audio.effects, isEmpty);

    // What was asked for meanwhile begins as soon as it can.
    await sound.load();
    expect(audio.ambience, Ambience.title);
  });

  test('the same place does not begin again', () async {
    await sound.load();
    sound
      ..surround(Ambience.study)
      ..surround(Ambience.study)
      ..surround(Ambience.bindery);
    expect(audio.ambiences, [Ambience.study, Ambience.bindery]);
  });

  test('volumes follow the sliders, and mute silences both', () async {
    await sound.load();
    sound.surround(Ambience.study);
    settings.preview(GameSettings(ambienceVolume: 0.5, effectsVolume: 1));
    expect(audio.ambienceVolume, closeTo(0.25, 0.001));
    sound.play(SoundEffect.page);
    expect(audio.volumes, [1]);

    settings.preview(settings.value.copyWith(muted: true));
    expect(audio.ambience, isNull);
    sound.play(SoundEffect.page);
    expect(audio.effects, hasLength(1));

    settings.preview(settings.value.copyWith(muted: false));
    expect(audio.ambience, Ambience.study);
  });

  test('ambience at zero stops, and effects go on', () async {
    await sound.load();
    sound.surround(Ambience.study);
    settings.preview(GameSettings(ambienceVolume: 0));
    expect(audio.ambience, isNull);
    sound.play(SoundEffect.page);
    expect(audio.effects, [SoundEffect.page]);
  });

  test('sound that cannot start leaves the game silent', () async {
    audio.broken = true;
    await sound.load();
    audio.broken = false;
    sound
      ..surround(Ambience.study)
      ..play(SoundEffect.page)
      ..sleep()
      ..wake();
    expect(audio.ambiences, isEmpty);
    expect(audio.effects, isEmpty);
  });

  test('one sound that fails does not stop the next', () async {
    await sound.load();
    audio.broken = true;
    sound.play(SoundEffect.page);
    await pumpEventQueue();
    audio.broken = false;
    sound.play(SoundEffect.door);
    expect(audio.effects, [SoundEffect.door]);
  });
}
