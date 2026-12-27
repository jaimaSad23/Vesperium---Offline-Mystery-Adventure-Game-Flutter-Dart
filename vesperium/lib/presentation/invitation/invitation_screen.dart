import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/engine/game_engine.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/library_page.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/reveal.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The unsigned letter that opens the story, appearing line by line.
/// Accepting it leads into the library.
class InvitationScreen extends StatefulWidget {
  const InvitationScreen({super.key});

  @override
  State<InvitationScreen> createState() => _InvitationScreenState();
}

class _InvitationScreenState extends State<InvitationScreen> {
  final TextEditingController _name = TextEditingController();

  static const List<String> _letter = [
    'You have been appointed.',
    'Please come before the lamps go out. Bring nothing you would mind '
        'forgetting.',
    'I regret that I am unable to sign this.',
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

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
          if (game.isReady)
            Padding(
              padding: const EdgeInsets.only(bottom: VesperiumSpace.m),
              child: _NameField(controller: _name),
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
                            playSound(context, SoundEffect.pen);
                            game.perform(EnterLibrary(_name.text));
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

/// Where the player writes their name. It never leaves the device.
class _NameField extends StatelessWidget {
  const _NameField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    const ink = VesperiumColors.darkWood;
    const rule = UnderlineInputBorder(borderSide: BorderSide(color: ink));
    return TextField(
      controller: controller,
      maxLength: GameState.longestName,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      cursorColor: ink,
      style: tokens.letter,
      decoration: InputDecoration(
        labelText: 'To whom is this letter addressed?',
        labelStyle: tokens.note.copyWith(color: ink, fontSize: 15),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        hintText: GameState.defaultPlayer,
        hintStyle: tokens.letter.copyWith(color: ink.withValues(alpha: 0.55)),
        counterText: '',
        constraints: const BoxConstraints(
          minHeight: VesperiumSpace.touchTarget,
        ),
        enabledBorder: rule,
        focusedBorder: rule.copyWith(
          borderSide: const BorderSide(
            color: VesperiumColors.violetInk,
            width: 2,
          ),
        ),
      ),
    );
  }
}
