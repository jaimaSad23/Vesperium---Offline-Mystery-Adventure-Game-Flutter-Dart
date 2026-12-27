import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// A place for one panel over the room. The panel comes out of the dark when
/// [child] is given, and goes back into it when [child] becomes null.
///
/// A panel on its way out can no longer be touched or read aloud.
class PanelSlot extends StatelessWidget {
  const PanelSlot({required this.child, super.key});

  static const double _from = 0.96;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: reduceMotionOf(context) ? Duration.zero : VesperiumMotion.panel,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: animation.drive(Tween(begin: _from, end: 1)),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          for (final panel in [...previous, ?current])
            // The same widgets for both, so that no panel starts afresh.
            IgnorePointer(
              key: panel.key,
              ignoring: !identical(panel, current),
              child: ExcludeSemantics(
                excluding: !identical(panel, current),
                child: panel,
              ),
            ),
        ],
      ),
      child: child,
    );
  }
}
