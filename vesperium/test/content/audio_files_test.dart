import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/domain/sound/sounds.dart';

void main() {
  final wanted = {
    for (final ambience in Ambience.values) ambience.asset,
    for (final effect in SoundEffect.values) effect.asset,
  };

  test('every sound has its file, and no file is left over', () {
    final there = Directory('assets/audio')
        .listSync(recursive: true)
        .whereType<File>()
        .map((file) => file.path.replaceAll(r'\', '/'))
        .toSet();
    expect(there, wanted);
  });

  test('every file is an Ogg file, and together they are small', () {
    var size = 0;
    for (final path in wanted) {
      final bytes = File(path).readAsBytesSync();
      expect(String.fromCharCodes(bytes.take(4)), 'OggS', reason: path);
      size += bytes.length;
    }
    expect(size, lessThan(4 * 1024 * 1024));
  });

  test('both folders are packed into the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/audio/ambience/'));
    expect(pubspec, contains('- assets/audio/effects/'));
  });
}
