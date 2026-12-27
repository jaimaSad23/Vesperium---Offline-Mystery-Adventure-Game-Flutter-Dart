import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/art/ornament_art.dart';
import 'package:vesperium/presentation/common/gilded_title.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/navigation/app_routes.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The title card shown while [load] runs. Opens the main menu when ready.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({required this.load, super.key});

  /// Must handle its own errors: the game always continues to the menu.
  final Future<void> Function() load;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: VesperiumMotion.titleCard,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    await Future.wait([
      widget.load(),
      Future<void>.delayed(VesperiumMotion.titleCard),
    ]);
    if (!mounted) return;
    SoundScope.of(context).surround(Ambience.title);
    replaceWithScreen(context, AppScreen.menu);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _reveal.value = 1;
    } else if (_reveal.value == 0) {
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Semantics(
            label: 'Vesperium is loading',
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: const Size.square(190),
                    painter: _EmblemPainter(_reveal),
                  ),
                  const SizedBox(height: VesperiumSpace.s),
                  FadeTransition(
                    opacity: _reveal.drive(
                      CurveTween(curve: const Interval(0.25, 0.75)),
                    ),
                    child: const GildedTitle(),
                  ),
                  const SizedBox(height: VesperiumSpace.s),
                  Text('Lighting the lamps', style: context.tokens.note),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  _EmblemPainter(this.reveal) : super(repaint: reveal);

  final Animation<double> reveal;

  @override
  void paint(Canvas canvas, Size size) => paintEmblem(
    canvas,
    size,
    Curves.easeInOutCubic.transform(reveal.value),
    reveal.value * 0.12,
  );

  @override
  bool shouldRepaint(_EmblemPainter oldDelegate) =>
      oldDelegate.reveal != reveal;
}
