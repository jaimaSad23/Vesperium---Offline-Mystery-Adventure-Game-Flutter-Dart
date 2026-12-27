import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/credits/credits_screen.dart';
import 'package:vesperium/presentation/gallery/design_gallery_screen.dart';
import 'package:vesperium/presentation/invitation/invitation_screen.dart';
import 'package:vesperium/presentation/menu/begin_again_screen.dart';
import 'package:vesperium/presentation/menu/main_menu_screen.dart';
import 'package:vesperium/presentation/navigation/doorway_transition.dart';
import 'package:vesperium/presentation/room/room_screen.dart';
import 'package:vesperium/presentation/settings/settings_screen.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Every screen that can be opened.
enum AppScreen {
  menu,
  invitation,
  beginAgain,
  room,
  settings,
  credits,
  gallery,
}

Widget _build(AppScreen screen) => switch (screen) {
  AppScreen.menu => const MainMenuScreen(),
  AppScreen.invitation => const InvitationScreen(),
  AppScreen.beginAgain => const BeginAgainScreen(),
  AppScreen.room => const RoomScreen(),
  AppScreen.settings => const SettingsScreen(),
  AppScreen.credits => const CreditsScreen(),
  AppScreen.gallery => const DesignGalleryScreen(),
};

/// A slow fade while stepping closer, or a door of light into the library.
/// With reduced motion, a very short fade.
Route<void> _route(BuildContext context, AppScreen screen) {
  final still = reduceMotionOf(context);
  final isDoorway = screen == AppScreen.room && !still;
  final duration = still
      ? VesperiumMotion.pageReduced
      : VesperiumMotion.page;
  return PageRouteBuilder<void>(
    settings: RouteSettings(name: screen.name),
    transitionDuration: isDoorway ? VesperiumMotion.enter : duration,
    reverseTransitionDuration: duration,
    pageBuilder: (context, animation, secondaryAnimation) => _build(screen),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        isDoorway
        ? DoorwayTransition(opening: animation, child: child)
        : FadeTransition(
          opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
          child: ScaleTransition(
            scale: animation.drive(
              Tween(
                begin: still ? 1.0 : 1.05,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: child,
          ),
        ),
  );
}

/// Opens [screen] on top of this one. Back returns here.
void openScreen(BuildContext context, AppScreen screen) {
  unawaited(Navigator.of(context).push(_route(context, screen)));
}

/// Replaces this screen with [screen]. Back does not return here.
void replaceWithScreen(BuildContext context, AppScreen screen) {
  unawaited(
    Navigator.of(
      context,
    ).pushReplacement<void, void>(_route(context, screen)),
  );
}
