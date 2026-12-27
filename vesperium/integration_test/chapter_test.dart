import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vesperium/app.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/application/settings_controller.dart';
import 'package:vesperium/application/sound_controller.dart';
import 'package:vesperium/data/audio/device_audio_service.dart';
import 'package:vesperium/data/content/content_loader.dart';
import 'package:vesperium/data/save/file_save_repository.dart';
import 'package:vesperium/data/save/private_folder.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/common/display_mode.dart';

import '../test/helpers/app_harness.dart';
import '../test/helpers/chapter_walk.dart';

/// Plays the chapter on a real phone, with the real pictures and sound.
///
/// The game is kept in memory, so a save on the phone is not written over.
/// `flutter test` removes the app from the phone when it is done, though, and
/// the save with it.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the phone answers where files can be kept', (tester) async {
    final folder = await privateFolder();
    expect(folder.existsSync(), isTrue);
    final trial = await folder.createTemp('trial');
    final saves = FileSaveRepository(() async => trial);
    await saves.write('one');
    await saves.write('two');
    expect(await saves.read(), 'two');
    expect(await saves.readBackup(), 'one');
    await trial.delete(recursive: true);
  });

  testWidgets('the chapter can be played to its end', (tester) async {
    await applyGameDisplayMode();
    final settings = SettingsController(FakeSettingsRepository(stillSettings));
    final game = GameController(
      ContentLoader(rootBundle.loadString),
      FakeSaveRepository(),
    );
    final sound = SoundController(const DeviceAudioService(), settings);
    addTearDown(settings.dispose);
    addTearDown(game.dispose);
    addTearDown(sound.dispose);
    await tester.pumpWidget(
      VesperiumApp(settings: settings, game: game, art: ArtCache(), sound: sound),
    );
    for (var i = 0; i < 300; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('The Invitation').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle();
    await tapText(tester, 'The Invitation');
    await tapText(tester, 'Enter the library');
    await ChapterWalk(tester, const ['keep', 'write_his']).play();
    expect(find.text('The Returned'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 15)));
}
