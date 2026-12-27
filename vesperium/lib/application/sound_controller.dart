import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/data/audio/audio_service.dart';
import 'package:vesperium/domain/sound/sounds.dart';

/// Decides what is heard, and how loudly, from where the player is and what
/// the settings say.
///
/// A failure is logged and never stops the game. If sound cannot start at
/// all, the game stays silent.
class SoundController {
  SoundController(this._audio, this._settings) {
    _settings.addListener(_apply);
  }

  final AudioService _audio;
  final SettingsController _settings;

  bool _isReady = false;
  Ambience? _around;
  Ambience? _playing;
  double _volume = 0;

  /// Twice as far along a slider should sound about twice as loud, and ears
  /// do not work in straight lines.
  static double _loudness(double slider) => slider * slider;

  double _level(double slider) =>
      _settings.value.muted ? 0 : _loudness(slider);

  /// Gets the sounds ready. Until then nothing is heard.
  Future<void> load() async {
    try {
      await _audio.load(SoundEffect.values);
      _isReady = true;
      _apply();
    } on Object catch (error) {
      debugPrint('There will be no sound. $error');
    }
  }

  /// Changes what is heard underneath, slowly.
  void surround(Ambience ambience) {
    _around = ambience;
    _apply();
  }

  void _apply() {
    if (!_isReady) return;
    final volume = _level(_settings.value.ambienceVolume);
    final wanted = volume == 0 ? null : _around;
    if (wanted != _playing) {
      _playing = wanted;
      _try(() => _audio.playAmbience(wanted, volume: volume));
    } else if (wanted != null && volume != _volume) {
      _try(() => _audio.setAmbienceVolume(volume));
    }
    _volume = volume;
  }

  void play(SoundEffect effect) {
    final volume = _level(_settings.value.effectsVolume);
    if (!_isReady || volume == 0) return;
    _try(() => _audio.playEffect(effect, volume: volume));
  }

  void sleep() {
    if (_isReady) _try(_audio.sleep);
  }

  void wake() {
    if (_isReady) _try(_audio.wake);
  }

  void _try(Future<void> Function() call) => unawaited(_guard(call));

  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on Object catch (error) {
      debugPrint('A sound could not be played. $error');
    }
  }

  void dispose() => _settings.removeListener(_apply);
}
