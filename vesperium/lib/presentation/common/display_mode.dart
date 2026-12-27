import 'package:flutter/services.dart';

/// Locks the game to landscape and hides the system bars.
///
/// A swipe from the edge shows the bars briefly, then they hide again.
Future<void> applyGameDisplayMode() async {
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
}
