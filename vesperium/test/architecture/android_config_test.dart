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

  test('has a real application ID', () {
    final id = RegExp('applicationId = "([^"]+)"').firstMatch(gradle)?.group(1);
    expect(id, isNotNull);
    expect(id, isNot(contains('example')));
    expect(id, isNot(contains('yourname')));
  });
}
