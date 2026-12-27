import 'package:flutter/widgets.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Lets [children] rise out of the dark one after another.
///
/// With reduced motion they are simply there.
class Reveal extends StatefulWidget {
  const Reveal({
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.duration = VesperiumMotion.reveal,
    super.key,
  });

  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  /// The part of the whole time that each child takes to appear.
  static const double _share = 0.45;

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _progress.value = 1;
    } else if (_progress.value == 0) {
      _progress.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Animation<double> _childProgress(int index) {
    final last = widget.children.length - 1;
    final start = last == 0 ? 0.0 : index / last * (1 - _share);
    return _progress.drive(
      CurveTween(
        curve: Interval(start, start + _share, curve: Curves.easeOut),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (final (index, child) in widget.children.indexed)
          FadeTransition(
            opacity: _childProgress(index),
            child: SlideTransition(
              position: _childProgress(index).drive(
                Tween(begin: const Offset(0, 0.25), end: Offset.zero),
              ),
              child: child,
            ),
          ),
      ],
    );
  }
}
