import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Covers the room so that it cannot be touched, with a panel on top.
/// Touching beside the panel calls [onTouched].
class RoomCover extends StatelessWidget {
  const RoomCover({
    required this.onTouched,
    required this.child,
    this.shade = 0,
    this.alignment = Alignment.center,
    this.maxWidth = 680,
    super.key,
  });

  final VoidCallback onTouched;
  final Widget child;
  final double shade;
  final Alignment alignment;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onTouched,
      child: ColoredBox(
        color: VesperiumColors.midnight.withValues(
          alpha: highContrastOf(context) ? 0.5 + shade / 2 : shade,
        ),
        child: SafeArea(
          minimum: const EdgeInsets.all(VesperiumSpace.s),
          child: Align(
            alignment: alignment,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
