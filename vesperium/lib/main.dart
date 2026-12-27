import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:vesperium/app.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/data/audio/device_audio_service.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/data/save/early_save.dart';
import 'package:vesperium/data/save/file_save_repository.dart';
import 'package:vesperium/data/save/private_folder.dart';
import 'package:vesperium/data/settings/preferences_settings_repository.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/common/display_mode.dart';
import 'package:vesperium/presentation/common/frame_watch.dart';
import 'package:vesperium/presentation/credits/font_licences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  await applyGameDisplayMode();
  if (kProfileMode) FrameWatch.start();
  final settings = SettingsController(PreferencesSettingsRepository());
  runApp(
    VesperiumApp(
      settings: settings,
      game: GameController(
        ContentLoader(rootBundle.loadString),
        FileSaveRepository(privateFolder, early: EarlySave()),
      ),
      art: ArtCache(),
      sound: SoundController(const DeviceAudioService(), settings),
    ),
  );
}
