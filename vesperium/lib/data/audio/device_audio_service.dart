import 'package:flutter/services.dart';
import 'package:vesperium/data/audio/audio_service.dart';
import 'package:vesperium/domain/sound/sounds.dart';

/// Plays sound with Android's own players: see GameAudio.kt.
final class DeviceAudioService implements AudioService {
  const DeviceAudioService();

  static const MethodChannel _channel = MethodChannel('vesperium/audio');

  @override
  Future<void> load(List<SoundEffect> effects) => _channel.invokeMethod<void>(
    'load',
    [for (final effect in effects) effect.asset],
  );

  @override
  Future<void> playAmbience(Ambience? ambience, {required double volume}) =>
      _channel.invokeMethod<void>('ambience', {
        'asset': ambience?.asset,
        'volume': volume,
      });

  @override
  Future<void> setAmbienceVolume(double volume) =>
      _channel.invokeMethod<void>('ambienceVolume', volume);

  @override
  Future<void> playEffect(SoundEffect effect, {required double volume}) =>
      _channel.invokeMethod<void>('effect', {
        'asset': effect.asset,
        'volume': volume,
      });

  @override
  Future<void> sleep() => _channel.invokeMethod<void>('sleep');

  @override
  Future<void> wake() => _channel.invokeMethod<void>('wake');
}
