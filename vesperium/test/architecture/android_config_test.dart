import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();

  test('is declared as a landscape game', () {
    expect(manifest, contains('android:appCategory="game"'));
    expect(manifest, contains('android:screenOrientation="sensorLandscape"'));
  });

  test('requests no permissions and stays out of cloud backup', () {
    expect(manifest, isNot(contains('<uses-permission')));
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('answers the question that save files depend on', () {
    final activity = File(
      'android/app/src/main/kotlin/com/vesperiumgame/vesperium/'
      'MainActivity.kt',
    ).readAsStringSync();
    final folder = File('lib/data/save/private_folder.dart').readAsStringSync();
    for (final name in const ['vesperium/files', 'privateFolder']) {
      expect(activity, contains('"$name"'));
      expect(folder, contains("'$name'"));
    }
  });

  test('sound speaks the same language on both sides', () {
    const folder = 'android/app/src/main/kotlin/com/vesperiumgame/vesperium';
    final activity = File('$folder/MainActivity.kt').readAsStringSync();
    final player = File('$folder/GameAudio.kt').readAsStringSync();
    expect(activity, contains('"vesperium/audio"'));
    for (final method in const [
      'load',
      'ambience',
      'ambienceVolume',
      'effect',
      'sleep',
      'wake',
    ]) {
      expect(player, contains('"$method" ->'));
    }
  });

  test('has a real application ID', () {
    final id = RegExp('applicationId = "([^"]+)"').firstMatch(gradle)?.group(1);
    expect(id, isNotNull);
    expect(id, isNot(contains('example')));
    expect(id, isNot(contains('yourname')));
  });
}
