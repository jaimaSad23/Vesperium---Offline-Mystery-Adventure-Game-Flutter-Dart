import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Counts slow frames, for measuring in profile builds.
///
/// Prints one line for every 600 frames, for example:
/// `Frames: 600, slow to build: 2, slow to draw: 5, worst: 21.4 ms`
abstract final class FrameWatch {
  static const int _round = 600;

  static void start() {
    var frames = 0;
    var slowBuilds = 0;
    var slowDraws = 0;
    var worst = Duration.zero;
    SchedulerBinding.instance.addTimingsCallback((timings) {
      final rate = WidgetsBinding
          .instance
          .platformDispatcher
          .views
          .first
          .display
          .refreshRate;
      final budget = Duration(microseconds: 1000000 ~/ (rate < 1 ? 60 : rate));
      for (final timing in timings) {
        frames++;
        if (timing.buildDuration > budget) slowBuilds++;
        if (timing.rasterDuration > budget) slowDraws++;
        for (final part in [timing.buildDuration, timing.rasterDuration]) {
          if (part > worst) worst = part;
        }
      }
      if (frames < _round) return;
      debugPrint(
        'Frames: $frames, slow to build: $slowBuilds, '
        'slow to draw: $slowDraws, '
        'worst: ${(worst.inMicroseconds / 1000).toStringAsFixed(1)} ms',
      );
      frames = slowBuilds = slowDraws = 0;
      worst = Duration.zero;
    });
  }
}
