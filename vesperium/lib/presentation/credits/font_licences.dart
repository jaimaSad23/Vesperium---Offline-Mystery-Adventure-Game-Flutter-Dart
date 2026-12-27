import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const Map<String, String> _fonts = {
  'Cormorant Garamond': 'assets/fonts/OFL-CormorantGaramond.txt',
  'Literata': 'assets/fonts/OFL-Literata.txt',
};

/// Adds the bundled fonts to the app's list of open-source licences.
void registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: path) in _fonts.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(path));
    }
  });
}
