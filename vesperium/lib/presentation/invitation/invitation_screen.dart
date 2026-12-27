import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/reveal.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The unsigned letter that opens the story, appearing line by line.
/// Accepting it leads into the library.
class InvitationScreen extends StatelessWidget {
  const InvitationScreen({super.key});

  static const List<String> _letter = [
    'You have been appointed.',
    'Please come before the lamps go out. Bring nothing you would mind '
        'forgetting.',
    'I regret that I am unable to sign this.',
  ];

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final letter = context.tokens.letter;
    return LibraryPage(
      title: 'The Invitation',
      paper: true,
      maxWidth: 560,
      child: Reveal(
        duration: VesperiumMotion.letterReveal,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in _letter)
            Padding(
              padding: const EdgeInsets.only(bottom: VesperiumSpace.m),
              child: Text(line, style: letter),
            ),
          Row(
            children: [
              Expanded(
                child: game.isReady
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: PaperButton(
                          label: 'Enter the library',
                          onPressed: () {
                            game.perform(const EnterLibrary());
                            replaceWithScreen(context, AppScreen.room);
                          },
                        ),
                      )
                    : Text(
                        'The library could not be opened. Please reinstall '
                        'the game.',
                        style: letter,
                      ),
              ),
              const SizedBox(width: VesperiumSpace.m),
              const WaxSeal(),
            ],
          ),
        ],
      ),
    );
  }
}
