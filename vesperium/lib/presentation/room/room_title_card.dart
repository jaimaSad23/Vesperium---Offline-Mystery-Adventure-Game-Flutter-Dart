import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The name of the room in gold, for a few seconds after arriving.
///
/// Skipped with reduced motion: the name is always in the top bar as well.
class RoomTitleCard extends StatefulWidget {
  const RoomTitleCard({required this.title, super.key});

  final String title;

  @override
  State<RoomTitleCard> createState() => _RoomTitleCardState();
}

class _RoomTitleCardState extends State<RoomTitleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: VesperiumMotion.roomTitle,
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _time.value = 1;
    } else if (!_hasStarted) {
      _time.forward();
    }
    _hasStarted = true;
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  /// Fades in over the first quarter and out over the last third.
  static double _light(double t) {
    if (t < 0.25) return Curves.easeOut.transform(t / 0.25);
    if (t > 0.66) return 1 - Curves.easeIn.transform((t - 0.66) / 0.34);
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _time,
          builder: (context, child) {
            final t = _time.value;
            if (t >= 1) return const SizedBox.shrink();
            return Opacity(
              opacity: _light(t).clamp(0, 1).toDouble(),
              child: Transform.scale(scale: 0.97 + t * 0.06, child: child),
            );
          },
          // Over the floor, where it covers nothing that can be touched.
          child: Align(
            alignment: const Alignment(0, 0.78),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: context.tokens.title.copyWith(
                    fontSize: 40,
                    letterSpacing: 3,
                    shadows: const [
                      Shadow(color: VesperiumColors.midnight, blurRadius: 18),
                      Shadow(color: VesperiumColors.midnight, blurRadius: 6),
                      Shadow(color: VesperiumColors.violetLight, blurRadius: 34),
                    ],
                  ),
                ),
                const SizedBox(height: VesperiumSpace.s),
                const OrnamentDivider(width: 300),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
