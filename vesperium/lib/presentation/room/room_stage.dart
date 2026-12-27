import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:vesperium/domain/content/room.dart';
import 'package:vesperium/domain/engine/condition.dart';
import 'package:vesperium/domain/engine/game_state.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/art/room_life_art.dart';
import 'package:vesperium/presentation/art/room_mystery_art.dart';
import 'package:vesperium/presentation/common/art_cache.dart';
import 'package:vesperium/presentation/common/game_scope.dart';
import 'package:vesperium/presentation/common/settings_scope.dart';
import 'package:vesperium/presentation/room/room_art.dart';
import 'package:vesperium/presentation/room/scene_transform.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// Draws one room and reports what the player touches in it.
///
/// Everything touchable glints when the room opens, and again whenever the
/// player touches empty space. The "Show objects" setting keeps the marks on.
class RoomStage extends StatefulWidget {
  const RoomStage({
    required this.room,
    required this.state,
    required this.onTouched,
    this.focus,
    super.key,
  });

  final Room room;
  final GameState state;
  final ValueChanged<RoomObject> onTouched;

  /// The object the view leans toward, if any.
  final RoomObject? focus;

  @override
  State<RoomStage> createState() => _RoomStageState();
}

class _RoomStageState extends State<RoomStage> with TickerProviderStateMixin {
  static const double _leanScale = 1.16;

  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: VesperiumMotion.atmosphere,
  );
  late final AnimationController _glint = AnimationController(
    vsync: this,
    duration: VesperiumMotion.glint,
  );
  late final Animation<double> _glintLight = _glint.drive(
    TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 15),
      TweenSequenceItem(tween: ConstantTween(1), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 40),
    ]),
  );

  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: VesperiumMotion.touch,
  );
  Offset _burstAt = Offset.zero;

  /// Remembered while leaning back, so the view returns the way it came.
  Offset _leanTowards = Offset.zero;

  @override
  void initState() {
    super.initState();
    _glint.forward();
  }

  @override
  void didUpdateWidget(RoomStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.room.id != widget.room.id) _glint.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotionOf(context)) {
      _life.value = 0;
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
  }

  @override
  void dispose() {
    _life.dispose();
    _glint.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _touch(SceneTransform transform, Offset point) {
    if (!reduceMotionOf(context)) {
      setState(() => _burstAt = point);
      _burst.forward(from: 0);
    }
    final object = transform.objectAt(point, widget.room.objects);
    if (object == null) {
      _glint.forward(from: 0);
    } else {
      widget.onTouched(object);
    }
  }

  @override
  Widget build(BuildContext context) {
    final alwaysMarked = SettingsScope.of(context).value.showObjects;
    final still = reduceMotionOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final transform = SceneTransform.fit(constraints.biggest);
        final focus = widget.focus;
        if (focus != null) {
          _leanTowards = transform.toScreen(
            Offset(focus.area.centreX, focus.area.centreY),
          );
        }
        return ClipRect(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: focus == null || still ? 1 : _leanScale),
            duration: still ? Duration.zero : VesperiumMotion.lean,
            curve: Curves.easeInOutCubic,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              origin: _leanTowards - transform.screen.center(Offset.zero),
              child: child,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) => _touch(transform, details.localPosition),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(
                      painter: _RoomPainter(
                        room: widget.room,
                        state: widget.state,
                        transform: transform,
                        cache: GameScope.artOf(context),
                        time: _life,
                      ),
                    ),
                  ),
                  CustomPaint(painter: _BurstPainter(_burst, _burstAt)),
                  for (final object in widget.room.objects)
                    _Hotspot(
                      object: object,
                      area: transform.touchArea(object.area),
                      light: alwaysMarked
                          ? kAlwaysCompleteAnimation
                          : _glintLight,
                      onTouched: () => widget.onTouched(object),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The mark on a touchable object, and its button for screen readers.
///
/// Touches themselves are handled by the stage, which picks the nearest
/// object where enlarged areas overlap.
class _Hotspot extends StatefulWidget {
  const _Hotspot({
    required this.object,
    required this.area,
    required this.light,
    required this.onTouched,
  });

  final RoomObject object;
  final Rect area;
  final Animation<double> light;
  final VoidCallback onTouched;

  @override
  State<_Hotspot> createState() => _HotspotState();
}

class _HotspotState extends State<_Hotspot> {
  /// Whether a keyboard or game controller is on this object.
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: widget.area,
      child: Semantics(
        button: true,
        label: widget.object.label,
        onTap: widget.onTouched,
        child: FocusableActionDetector(
          includeFocusSemantics: false,
          onShowFocusHighlight: (isFocused) =>
              setState(() => _isFocused = isFocused),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onTouched();
                return null;
              },
            ),
          },
          child: FadeTransition(
            opacity: _isFocused ? kAlwaysCompleteAnimation : widget.light,
            child: CustomPaint(
              painter: _MarkPainter(
                isExit: widget.object is RoomExit,
                isFocused: _isFocused,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.isExit, required this.isFocused});

  final bool isExit;
  final bool isFocused;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    // Doors are marked in violet and by a ring, so colour is not needed.
    canvas
      ..drawCircle(
        centre,
        26,
        glow(centre, 26, isExit ? 0xFFB48CFF : 0xFFFFE2A3, 0.85),
      )
      ..drawPath(
        starPath(centre, 12),
        Paint()..color = VesperiumColors.gleam,
      );
    if (isExit) canvas.drawCircle(centre, 17, line(0xFFE3CCFF, 1.8));
    if (isFocused) canvas.drawCircle(centre, 23, line(0xFFFFF3D0, 2.5));
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) =>
      oldDelegate.isExit != isExit || oldDelegate.isFocused != isFocused;
}

class _RoomPainter extends CustomPainter {
  _RoomPainter({
    required this.room,
    required this.state,
    required this.transform,
    required this.cache,
    required this.time,
  }) : super(repaint: time);

  final Room room;
  final GameState state;
  final SceneTransform transform;
  final ArtCache cache;
  final Animation<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    final art = RoomArt.of(room.id);
    final covered = transform.covered;
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()..color = VesperiumColors.midnight,
      )
      ..save()
      ..clipRect(covered)
      ..translate(transform.origin.dx, transform.origin.dy)
      ..scale(transform.scale);
    final moment = time.value;
    canvas.save();
    _driftCamera(canvas, moment);
    cache.draw(canvas, pictureName(room), art.paintStill);
    art.paintChanges?.call(canvas, moment, state);
    for (final exit in room.exits) {
      if (exit.opens is Always || !exit.opens.isMet(state)) continue;
      final area = exit.area;
      paintUnlocked(
        canvas,
        Rect.fromLTRB(area.x, area.y, area.right, area.bottom),
      );
    }
    paintRoomLife(canvas, moment, art.lights, art.dustRise);
    art.paintExtra?.call(canvas, moment);
    paintMist(canvas, moment, art.mist);
    canvas.restore();
    paintForeground(canvas, moment);
    canvas.restore();
    _paintBands(canvas, size, covered);
  }

  /// The view is never quite still, as if someone were breathing.
  static void _driftCamera(Canvas canvas, double moment) {
    if (moment == 0) return;
    const closer = 1.012;
    const middle = Offset(1000, 450);
    canvas
      ..translate(
        middle.dx + sin(moment * 2 * pi) * 9,
        middle.dy + sin(moment * 4 * pi) * 3,
      )
      ..scale(closer)
      ..translate(-middle.dx, -middle.dy);
  }

  /// On squarer screens, gold rules close the picture above and below.
  void _paintBands(Canvas canvas, Size size, Rect covered) {
    if (covered.top < 4) return;
    for (final y in [covered.top, covered.bottom]) {
      canvas
        ..drawLine(Offset(0, y), Offset(size.width, y), line(0xFFC9A45C, 2))
        ..drawPath(
          starPath(Offset(size.width / 2, y), 12),
          Paint()..color = VesperiumColors.antiqueGold,
        );
    }
  }

  @override
  bool shouldRepaint(_RoomPainter oldDelegate) =>
      oldDelegate.room.id != room.id ||
      oldDelegate.state != state ||
      oldDelegate.transform != transform ||
      oldDelegate.cache != cache;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.progress, this.at) : super(repaint: progress);

  final Animation<double> progress;
  final Offset at;

  @override
  void paint(Canvas canvas, Size size) {
    final value = progress.value;
    if (value > 0 && value < 1) paintTouch(canvas, at, value);
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) => oldDelegate.at != at;
}

/// The name of a room's finished picture in the [ArtCache].
String pictureName(Room room) => 'room.${room.id.key}';
