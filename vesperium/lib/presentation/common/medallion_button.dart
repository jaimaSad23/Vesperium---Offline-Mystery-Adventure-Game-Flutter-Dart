import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/art/journal_art.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/pressable.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// A round gilded button, with an optional count of new things.
class MedallionButton extends StatelessWidget {
  const MedallionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.count = 0,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: count == 0 ? tooltip : '$tooltip, $count new',
      excludeSemantics: true,
      onTap: onPressed,
      child: Tooltip(
        message: tooltip,
        child: Pressable(
          onPressed: onPressed,
          child: SizedBox.square(
            dimension: VesperiumSpace.touchTarget + 4,
            child: CustomPaint(
              painter: const ArtPainter(paintMedallion),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: VesperiumColors.candlelight, size: 24),
                  if (count > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      // Swells once whenever something is added.
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(count),
                        tween: Tween(
                          begin: reduceMotionOf(context) ? 1 : 1.7,
                          end: 1,
                        ),
                        duration: VesperiumMotion.notice,
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: _Count(count),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: VesperiumColors.antiqueGold,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: VesperiumColors.midnight, width: 1.4),
      ),
      child: Text(
        '$count',
        textScaler: TextScaler.noScaling,
        style: context.tokens.note.copyWith(
          color: VesperiumColors.midnight,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          height: 1.1,
        ),
      ),
    );
  }
}
