import 'package:flutter/widgets.dart';
import 'package:vesperium/app.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/data/settings/preferences_settings_repository.dart';
import 'package:vesperium/presentation/common/display_mode.dart';
import 'package:vesperium/presentation/common/library_scene.dart';
import 'package:vesperium/presentation/credits/font_licences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  await applyGameDisplayMode();
  runApp(
    VesperiumApp(
      settings: SettingsController(PreferencesSettingsRepository()),
      prepareArt: LibraryScene.prepare,
    ),
  );
}
