import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

/// The width, height and colour type of a PNG file. Type 2 has no
/// transparency, and type 6 has.
(int, int, int) _png(String path) {
  final bytes = File(path).readAsBytesSync();
  expect(bytes.sublist(1, 4), 'PNG'.codeUnits, reason: path);
  final header = ByteData.sublistView(bytes, 16, 26);
  return (header.getUint32(0), header.getUint32(4), header.getUint8(9));
}

void main() {
  test('the store texts are within the limits of Google Play', () {
    const limits = {
      'title.txt': 30,
      'short_description.txt': 80,
      'full_description.txt': 4000,
    };
    for (final MapEntry(key: name, value: limit) in limits.entries) {
      final text = _read('store/listing/en-US/$name').trim();
      expect(text, isNotEmpty);
      expect(text.length, lessThanOrEqualTo(limit), reason: name);
    }
  });

  test('the store graphics have the required shape', () {
    expect(_png('store/graphics/icon_512.png'), (512, 512, 6));
    expect(
      _png('store/graphics/feature_graphic_1024x500.png'),
      (1024, 500, 2),
    );
    expect(
      File('store/graphics/icon_512.png').lengthSync(),
      lessThan(1024 * 1024),
    );
  });

  test('the upload key stays out of the repository', () {
    final ignored = _read('android/.gitignore').split('\n').map((it) => it.trim());
    expect(ignored, containsAll(['key.properties', '**/*.jks']));
    final example = _read('android/key.properties.example');
    expect(example, contains(RegExp(r'^storePassword=\s*$', multiLine: true)));
    expect(example, contains(RegExp(r'^keyPassword=\s*$', multiLine: true)));

    final gradle = _read('android/app/build.gradle.kts');
    expect(gradle, contains('rootProject.file("key.properties")'));
    expect(gradle, isNot(contains(RegExp('[pP]assword = "'))));
  });

  test('both copies of the privacy policy say the same', () {
    String words(String text) => text
        .replaceAll(RegExp('<style>.*?</style>', dotAll: true), '')
        .replaceAll(RegExp('<title>.*?</title>', dotAll: true), '')
        .replaceAll(RegExp('<[^>]*>'), ' ')
        .replaceAll(RegExp('[*#]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    expect(
      words(_read('site/privacy.html')),
      words(_read('docs/PRIVACY_POLICY.md')),
    );
  });

  test('the version is in the changelog', () {
    final version = RegExp(
      r'^version: (\d+\.\d+\.\d+)\+(\d+)',
      multiLine: true,
    ).firstMatch(_read('pubspec.yaml'))!;
    expect(
      _read('CHANGELOG.md'),
      contains('## ${version[1]} (${version[2]})'),
    );
  });
}
