import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/sound/sounds.dart';
import 'package:vesperium/presentation/common/ornaments.dart';
import 'package:vesperium/presentation/common/sound_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

const double _highlight = 0.12;

bool _isLit(Set<WidgetState> states) =>
    states.contains(WidgetState.pressed) ||
    states.contains(WidgetState.focused) ||
    states.contains(WidgetState.hovered);

/// A line of the main menu. Pressed, focused or hovered, it warms and two
/// stars appear beside it.
class MenuButton extends StatelessWidget {
  const MenuButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        playSound(context, SoundEffect.press);
        onPressed();
      },
      style: ButtonStyle(
        animationDuration: VesperiumMotion.press,
        minimumSize: const WidgetStatePropertyAll(
          Size(220, VesperiumSpace.touchTarget),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: VesperiumSpace.m,
            vertical: VesperiumSpace.xs,
          ),
        ),
        textStyle: WidgetStatePropertyAll(context.tokens.menu),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => _isLit(states)
              ? VesperiumColors.candlelight
              : VesperiumColors.parchment,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => VesperiumColors.antiqueGold.withValues(
            alpha: _isLit(states) ? _highlight : 0,
          ),
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        foregroundBuilder: (context, states, child) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MenuStar(lit: _isLit(states)),
            const SizedBox(width: VesperiumSpace.s),
            Flexible(child: child!),
            const SizedBox(width: VesperiumSpace.s),
            MenuStar(lit: _isLit(states)),
          ],
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

/// A framed button. Give [selected] to use it as one choice of several.
class GiltButton extends StatelessWidget {
  const GiltButton({
    required this.label,
    required this.onPressed,
    this.selected,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final isOn = selected ?? false;
    final button = OutlinedButton(
      onPressed: () {
        playSound(context, SoundEffect.press);
        onPressed();
      },
      style: OutlinedButton.styleFrom(
        animationDuration: VesperiumMotion.press,
        minimumSize: const Size(96, VesperiumSpace.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: VesperiumSpace.m,
          vertical: VesperiumSpace.xs,
        ),
        textStyle: context.tokens.body,
        foregroundColor: isOn
            ? VesperiumColors.midnight
            : VesperiumColors.parchment,
        backgroundColor: isOn ? VesperiumColors.antiqueGold : null,
        side: const BorderSide(color: VesperiumColors.antiqueGold),
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(7)),
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
    if (selected == null) return button;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        selected: isOn,
        child: button,
      ),
    );
  }
}

/// A button that lies on paper: dark wood with gold lettering.
class PaperButton extends StatelessWidget {
  const PaperButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () {
        playSound(context, SoundEffect.press);
        onPressed();
      },
      style: FilledButton.styleFrom(
        animationDuration: VesperiumMotion.press,
        minimumSize: const Size(160, VesperiumSpace.touchTarget),
        padding: const EdgeInsets.symmetric(
          horizontal: VesperiumSpace.l,
          vertical: VesperiumSpace.s,
        ),
        textStyle: context.tokens.heading,
        foregroundColor: VesperiumColors.candlelight,
        backgroundColor: VesperiumColors.darkWood,
        side: const BorderSide(color: VesperiumColors.antiqueGold),
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}
