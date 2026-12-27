import 'package:vesperium/domain/sound/sounds.dart';

/// Plays sound on the device. Volumes run from 0 to 1.
///
/// Any call may fail. Whoever uses this must go on without sound.
abstract interface class AudioService {
  /// Reads the short [effects], so that they can start at once.
  Future<void> load(List<SoundEffect> effects);

  /// Fades from the present ambience to [ambience], or to silence.
  Future<void> playAmbience(Ambience? ambience, {required double volume});

  Future<void> setAmbienceVolume(double volume);

  Future<void> playEffect(SoundEffect effect, {required double volume});

  /// Falls silent while the app cannot be seen.
  Future<void> sleep();

  Future<void> wake();
}
