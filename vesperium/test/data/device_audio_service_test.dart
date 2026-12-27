import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/data/audio/device_audio_service.dart';
import 'package:vesperium/domain/sound/sounds.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('vesperium/audio');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <(String, Object?)>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add((call.method, call.arguments));
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('asks Android in the words it knows', () async {
    const audio = DeviceAudioService();
    await audio.load(const [SoundEffect.page]);
    await audio.playAmbience(Ambience.study, volume: 0.5);
    await audio.setAmbienceVolume(0.25);
    await audio.playEffect(SoundEffect.page, volume: 1);
    await audio.playAmbience(null, volume: 0);
    await audio.sleep();
    await audio.wake();

    expect(calls.map((it) => it.$1), [
      'load',
      'ambience',
      'ambienceVolume',
      'effect',
      'ambience',
      'sleep',
      'wake',
    ]);
    expect(calls[0].$2, ['assets/audio/effects/page.ogg']);
    expect(calls[1].$2, {
      'asset': 'assets/audio/ambience/study.ogg',
      'volume': 0.5,
    });
    expect(calls[2].$2, 0.25);
    expect(calls[3].$2, {
      'asset': 'assets/audio/effects/page.ogg',
      'volume': 1.0,
    });
    expect(calls[4].$2, {'asset': null, 'volume': 0.0});
  });
}
