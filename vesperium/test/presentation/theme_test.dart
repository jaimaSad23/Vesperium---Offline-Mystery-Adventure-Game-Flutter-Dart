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

  test('high contrast text is always easier to read', () {
    const usual = VesperiumTokens.standard;
    final strong = usual.highContrast;
    for (final (before, after) in [
      (usual.display, strong.display),
      (usual.title, strong.title),
      (usual.menu, strong.menu),
      (usual.heading, strong.heading),
      (usual.body, strong.body),
      (usual.note, strong.note),
    ]) {
      final contrast = _contrast(after.color!, VesperiumColors.midnight);
      expect(contrast, greaterThanOrEqualTo(7));
      expect(
        contrast,
        greaterThan(_contrast(before.color!, VesperiumColors.midnight)),
      );
      expect(after.fontSize, before.fontSize);
    }
    // A letter lies on paper, where dark ink already reads best.
    expect(strong.letter, usual.letter);
    expect(
      buildVesperiumTheme(highContrast: true).extension<VesperiumTokens>()!.note,
      strong.note,
    );
  });

  test('the theme carries the text styles', () {
    final tokens = buildVesperiumTheme().extension<VesperiumTokens>();
    expect(tokens, isNotNull);
    expect(tokens!.title.fontFamily, 'CormorantGaramond');
    expect(tokens.body.fontFamily, 'Literata');
  });
}
