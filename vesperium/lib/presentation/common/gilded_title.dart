import 'package:material_ui/material_ui.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// The name of the game in gold leaf. Light passes over it now and then.
class GildedTitle extends StatefulWidget {
  const GildedTitle({super.key});

  static const String text = 'VESPERIUM';

  @override
  State<GildedTitle> createState() => _GildedTitleState();
}

class _GildedTitleState extends State<GildedTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _light = AnimationController(
    vsync: this,
    duration: VesperiumMotion.titleGleam,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _light.value = 0.5;
    } else if (!_light.isAnimating) {
      _light.repeat();
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = context.tokens.display;
    return Stack(
      children: [
        // The glow behind the letters.
        ExcludeSemantics(
          child: Text(
            GildedTitle.text,
            style: style.copyWith(
              color: VesperiumColors.midnight,
              shadows: const [
                Shadow(color: VesperiumColors.violetLight, blurRadius: 26),
                Shadow(color: VesperiumColors.midnight, blurRadius: 6),
              ],
            ),
          ),
        ),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _light,
            builder: (context, child) => ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: const Alignment(-1, -0.4),
                end: const Alignment(1, 0.4),
                colors: const [
                  VesperiumColors.antiqueGold,
                  VesperiumColors.antiqueGold,
                  VesperiumColors.gleam,
                  VesperiumColors.antiqueGold,
                  VesperiumColors.antiqueGold,
                ],
                stops: const [0, 0.38, 0.5, 0.62, 1],
                transform: _Slide(_light.value),
              ).createShader(bounds),
              child: child,
            ),
            child: Text(GildedTitle.text, style: style),
          ),
        ),
      ],
    );
  }
}

/// Moves the bright band from beyond the left edge to beyond the right.
class _Slide extends GradientTransform {
  const _Slide(this.moment);

  final double moment;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (moment * 3 - 1.5), 0, 0);
}
