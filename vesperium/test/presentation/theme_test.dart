import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_theme.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (max(first, second) + 0.05) / (min(first, second) + 0.05);
}

void main() {
  test('every text pairing has a contrast of at least 4.5 to 1', () {
    for (final (text, background) in VesperiumColors.textPairings) {
      expect(
        _contrast(text, background),
        greaterThanOrEqualTo(4.5),
        reason: '$text on $background',
      );
    }
  });

  test('the theme carries the text styles', () {
    final tokens = buildVesperiumTheme().extension<VesperiumTokens>();
    expect(tokens, isNotNull);
    expect(tokens!.title.fontFamily, 'CormorantGaramond');
    expect(tokens.body.fontFamily, 'Literata');
  });
}
