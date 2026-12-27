import 'package:material_ui/material_ui.dart';
import 'package:vesperium/domain/puzzles/dial_code_rules.dart';
import 'package:vesperium/domain/puzzles/tube_routing_rules.dart';
import 'package:vesperium/presentation/art/paint_tools.dart';
import 'package:vesperium/presentation/common/vesperium_buttons.dart';
import 'package:vesperium/presentation/puzzles/board_parts.dart';
import 'package:vesperium/presentation/theme/vesperium_colors.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

/// A Drawer for Nobody: three dials beside the filing rule.
class DialsBoard extends StatelessWidget {
  const DialsBoard({required this.view, required this.rule, super.key});

  final BoardView view;

  /// The clue that shows how names are filed.
  final String rule;

  @override
  Widget build(BuildContext context) {
    return BoardSides(
      left: Center(
        child: SingleChildScrollView(
          child: Row(
            children: [
              for (var dial = 0; dial < DialCodeRules.dials; dial++)
                Expanded(child: _Dial(view: view, dial: dial)),
            ],
          ),
        ),
      ),
      right: BoardText(
        view: view,
        notes: [rule],
        children: [
          GiltButton(
            label: 'Pull the drawer',
            onPressed: () => view.move(DialCodeRules.drawer),
          ),
        ],
      ),
    );
  }
}

class _Dial extends StatelessWidget {
  const _Dial({required this.view, required this.dial});

  final BoardView view;
  final int dial;

  int get _figure => view.board[dial];

  Widget _button(String name, IconData icon, int step) => IconButton(
    tooltip: 'Dial ${dial + 1} $name',
    color: VesperiumColors.antiqueGold,
    constraints: const BoxConstraints(
      minWidth: VesperiumSpace.touchTarget,
      minHeight: VesperiumSpace.touchTarget,
    ),
    onPressed: () => view.move(dial, (_figure + step) % DialCodeRules.figures),
    icon: Icon(icon),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button('up', Icons.keyboard_arrow_up, 1),
        Semantics(
          liveRegion: true,
          label: 'Dial ${dial + 1} shows $_figure',
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 104),
            child: AspectRatio(
              aspectRatio: 1,
              child: CustomPaint(
                painter: BoardPainter(view.board, _paintDial),
                child: Center(
                  child: Text(
                    '$_figure',
                    textScaler: TextScaler.noScaling,
                    style: context.tokens.title.copyWith(
                      fontSize: 40,
                      height: 1,
                      color: VesperiumColors.darkWood,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        _button('down', Icons.keyboard_arrow_down, -1),
      ],
    );
  }

  void _paintDial(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    final ring = Rect.fromCircle(center: centre, radius: radius);
    canvas
      ..drawCircle(centre.translate(0, 4), radius, solid(0x88000000))
      ..drawCircle(centre, radius, down(ring, [0xFFF2D08A, 0xFF6E4A22]))
      ..drawCircle(centre, radius * 0.84, solid(0xFFEFE2C2))
      ..drawCircle(
        centre,
        radius * 0.84,
        glow(centre, radius * 0.84, 0xFFFFFFFF, 0.6),
      )
      ..drawCircle(centre, radius * 0.7, line(0x668A6838, 1.4));
  }
}

/// The Bindery Post: five valves on a board of tubes.
class TubesBoard extends StatelessWidget {
  const TubesBoard({required this.view, super.key});

  final BoardView view;

  static const Map<TubeStop, MapPlace> _places = {
    TubeStop.valve1: (0, 0.5),
    TubeStop.valve3: (0.27, 0.12),
    TubeStop.valve2: (0.34, 0.8),
    TubeStop.valve4: (0.58, 0.46),
    TubeStop.stamp: (0.72, 0.84),
    TubeStop.valve5: (0.8, 0.3),
    TubeStop.bindery: (1, 0.02),
    TubeStop.cellar: (1, 0.62),
    TubeStop.bell: (0.52, 1),
  };

  @override
  Widget build(BuildContext context) {
    final [dryer, stamp, bindery, cellar, bell] = view.puzzle.details;
    final named = {
      TubeStop.stamp: stamp,
      TubeStop.bindery: bindery,
      TubeStop.cellar: cellar,
      TubeStop.bell: bell,
    };
    return BoardSides(
      left: BoardMap(
        painter: BoardPainter(view.board, _paintTubes),
        places: _places.values.toList(),
        children: [
          for (final stop in _places.keys)
            if (named[stop] case final name?)
              _Name(name)
            else
              _valve(stop, dryer),
        ],
      ),
      right: BoardText(
        view: view,
        children: [
          for (final MapEntry(:key, :value) in TubeRoutingRules.outlets.entries)
            _Outlet(
              name: _nameOf(key, dryer),
              to: _target(key, value, named),
            ),
          const SizedBox(height: VesperiumSpace.s),
          GiltButton(
            label: 'Send the capsule',
            onPressed: () => view.move(TubeRoutingRules.lever),
          ),
        ],
      ),
    );
  }

  static String _nameOf(TubeStop valve, String dryer) =>
      valve == TubeStop.valve3
      ? '${valve.index + 1}, ${dryer.toLowerCase()}'
      : '${valve.index + 1}';

  String _target(
    TubeStop valve,
    (TubeStop, TubeStop) outlets,
    Map<TubeStop, String> named,
  ) {
    final to = view.board[valve.index] == 0 ? outlets.$1 : outlets.$2;
    return named[to] ?? 'Valve ${to.index + 1}';
  }

  Widget _valve(TubeStop stop, String dryer) {
    final setting = view.board[stop.index] == 0 ? 'A' : 'B';
    return BoardKnob(
      key: ValueKey('valve ${stop.index + 1}'),
      label: 'Valve ${_nameOf(stop, dryer)}, set to $setting',
      text: '${stop.index + 1}$setting',
      isLit: stop == TubeStop.valve3,
      onPressed: () => view.move(stop.index),
    );
  }

  void _paintTubes(Canvas canvas, Size size) {
    Offset at(TubeStop stop) => BoardMap.at(_places[stop]!, size, knobSize);
    void tube(TubeStop from, TubeStop to, {required bool isOpen}) {
      final a = at(from);
      final b = at(to);
      canvas.drawLine(a, b, line(0xFF0B0914, isOpen ? 13 : 9));
      canvas.drawLine(
        a,
        b,
        line(isOpen ? 0xFFE6C079 : 0xFF4A4458, isOpen ? 8 : 5),
      );
      if (!isOpen) return;
      canvas.drawLine(a, b, line(0x88FFF8E4, 2));
      canvas.drawPath(
        starPath(Offset.lerp(a, b, 0.6)!, 9),
        solid(0xFFFFFFFF),
      );
    }

    // The open tubes lie over the closed ones.
    for (final isOpen in const [false, true]) {
      for (final MapEntry(:key, :value) in TubeRoutingRules.outlets.entries) {
        final isB = view.board[key.index] == 1;
        if (isOpen != isB) tube(key, value.$1, isOpen: isOpen);
        if (isOpen == isB) tube(key, value.$2, isOpen: isOpen);
      }
      final isStamping = view.board[TubeStop.valve4.index] == 1;
      if (isOpen == isStamping) {
        tube(TubeStop.stamp, TubeStop.valve5, isOpen: isOpen);
      }
    }
  }
}

/// The name of a place where a tube ends.
class _Name extends StatelessWidget {
  const _Name(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: VesperiumColors.midnight,
        border: Border.all(color: VesperiumColors.antiqueGold),
      ),
      child: Text(
        text,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
        style: context.tokens.note.copyWith(color: VesperiumColors.parchment),
      ),
    );
  }
}

class _Outlet extends StatelessWidget {
  const _Outlet({required this.name, required this.to});

  final String name;
  final String to;

  @override
  Widget build(BuildContext context) => Text(
    'Valve $name leads to: $to',
    style: context.tokens.note.copyWith(color: VesperiumColors.parchment),
  );
}
