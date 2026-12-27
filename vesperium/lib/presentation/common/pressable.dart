import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Makes a drawn button answer: it gives a little under the finger, and can
/// be reached and pressed with a keyboard or a game controller.
///
/// It says nothing to screen readers. Whoever uses it must.
class Pressable extends StatefulWidget {
  const Pressable({required this.onPressed, required this.child, super.key});

  final VoidCallback onPressed;
  final Widget child;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _isDown = false;
  bool _isFocused = false;

  void _press(bool isDown) => setState(() => _isDown = isDown);

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      includeFocusSemantics: false,
      onShowFocusHighlight: (isFocused) =>
          setState(() => _isFocused = isFocused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _isDown && !reduceMotionOf(context) ? 0.9 : 1,
          duration: VesperiumMotion.press,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: focusRing(isShown: _isFocused),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// The mark of where the keyboard is.
Decoration focusRing({required bool isShown}) => BoxDecoration(
  shape: BoxShape.circle,
  border: isShown
      ? Border.all(color: VesperiumColors.gleam, width: 2.5)
      : null,
);
