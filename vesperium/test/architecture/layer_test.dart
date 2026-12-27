import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the layer rules in ARCHITECTURE.md, section 2.
const _self = 'package:vesperium';

const _pureDart = [
  'dart:async',
  'dart:collection',
  'dart:convert',
  'dart:math',
];

bool _startsWithAny(String uri, List<String> prefixes) =>
    prefixes.any(uri.startsWith);

final Map<String, bool Function(String uri)> _isAllowed = {
  'domain': (uri) => _startsWithAny(uri, [..._pureDart, '$_self/domain/']),
  'application': (uri) => _startsWithAny(uri, [
    ..._pureDart,
    'package:flutter/foundation.dart',
    '$_self/application/',
    '$_self/data/',
    '$_self/domain/',
  ]),
  'data': (uri) =>
      !_startsWithAny(uri, ['$_self/application/', '$_self/presentation/']),
  'presentation': (uri) => !uri.startsWith('$_self/data/'),
};

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

List<File> _dartFilesIn(String layer) => Directory('lib/$layer')
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'))
    .toList();

void main() {
  for (final MapEntry(key: layer, value: isAllowed) in _isAllowed.entries) {
    test('$layer imports only what its layer allows', () {
      final violations = <String>[
        for (final file in _dartFilesIn(layer))
          for (final match in _directive.allMatches(file.readAsStringSync()))
            if (!isAllowed(match.group(1)!)) '${file.path}: ${match.group(1)}',
      ];
      expect(violations, isEmpty);
    });
  }

  test('the domain check is looking at real files', () {
    expect(_dartFilesIn('domain'), isNotEmpty);
  });
}
