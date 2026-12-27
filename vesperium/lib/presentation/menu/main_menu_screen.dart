import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/gilded_title.dart';
import 'package:vesperium/presentation/common/library_backdrop.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/reveal.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final hasGame = GameScope.of(context).hasEntered;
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
          if (hasGame) ...[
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
