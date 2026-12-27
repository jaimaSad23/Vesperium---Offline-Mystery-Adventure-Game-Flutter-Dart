import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/application/game_controller.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/gilded_title.dart';
import 'package:vesperium/presentation/common/library_backdrop.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/reveal.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The title and menu on the right, with the lit library on the left.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          LibraryBackdrop(),
          SafeArea(
            child: Row(
              children: [
                Spacer(flex: 11),
                Expanded(flex: 10, child: Center(child: _TitleAndMenu())),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleAndMenu extends StatelessWidget {
  const _TitleAndMenu();

  static String _about(SaveNotice notice) => switch (notice) {
    SaveNotice.recovered =>
      'Your last save was damaged. The library has gone back to the moment '
          'just before it.',
    SaveNotice.lost =>
      'Your saved visit was damaged and could not be opened. It has been put '
          'aside. We are sorry.',
    SaveNotice.newer =>
      'Your visit was saved by a newer version of this game. Update the game '
          'to go on with it.',
    SaveNotice.unreachable =>
      "This phone's storage could not be read. You can play, but nothing will "
          'be saved. Closing the game and opening it again may help.',
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final game = GameScope.of(context);
    final notice = game.notice;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: VesperiumSpace.m,
        vertical: VesperiumSpace.s,
      ),
      child: Reveal(
        children: [
          Semantics(
            header: true,
            label: 'Vesperium. The Library That Remembers You',
            excludeSemantics: true,
            child: Column(
              children: [
                const FittedBox(fit: BoxFit.scaleDown, child: GildedTitle()),
                Text(
                  'The Library That Remembers You',
                  textAlign: TextAlign.center,
                  style: tokens.heading,
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: VesperiumSpace.xs),
            child: OrnamentDivider(),
          ),
          if (notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: VesperiumSpace.s),
              child: Text(
                _about(notice),
                textAlign: TextAlign.center,
                style: tokens.note.copyWith(
                  color: VesperiumColors.candlelight,
                ),
              ),
            ),
          if (game.isLocked)
            MenuButton(
              label: 'Begin again',
              onPressed: () => openScreen(context, AppScreen.beginAgain),
            )
          else if (game.hasEntered) ...[
            MenuButton(
              label: 'Continue',
              onPressed: () => openScreen(context, AppScreen.room),
            ),
            MenuButton(
              label: 'Begin again',
              onPressed: () => openScreen(context, AppScreen.beginAgain),
            ),
          ] else
            MenuButton(
              label: 'The Invitation',
              onPressed: () => openScreen(context, AppScreen.invitation),
            ),
          MenuButton(
            label: 'Settings',
            onPressed: () => openScreen(context, AppScreen.settings),
          ),
          MenuButton(
            label: 'Credits',
            onPressed: () => openScreen(context, AppScreen.credits),
          ),
          const MenuButton(label: 'Leave', onPressed: SystemNavigator.pop),
        ],
      ),
    );
  }
}
