import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Asks before the current game is replaced by a new one.
class BeginAgainScreen extends StatelessWidget {
  const BeginAgainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    return LibraryPage(
      title: 'Begin again?',
      maxWidth: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            game.isLocked
                ? 'The visit saved by the newer version will be put aside, and '
                      'you will start from the letter. This game cannot bring '
                      'it back.'
                : 'The library will forget this visit: your place, your '
                      'satchel and everything you have learned. This cannot be '
                      'undone.',
            style: context.tokens.body,
          ),
          const SizedBox(height: VesperiumSpace.l),
          Wrap(
            spacing: VesperiumSpace.m,
            runSpacing: VesperiumSpace.s,
            children: [
              GiltButton(
                label: 'Keep my place',
                onPressed: () => Navigator.of(context).pop(),
              ),
              GiltButton(
                label: 'Forget and begin again',
                onPressed: () {
                  game.beginAgain();
                  replaceWithScreen(context, AppScreen.invitation);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
