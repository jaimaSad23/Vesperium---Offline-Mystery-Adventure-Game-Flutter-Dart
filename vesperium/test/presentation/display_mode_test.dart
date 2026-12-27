import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/common/display_mode.dart';

void main() {
  testWidgets('locks landscape and hides the system bars', (tester) async {
    final calls = <String, Object?>{};
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls[call.method] = call.arguments;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await applyGameDisplayMode();

    expect(calls['SystemChrome.setPreferredOrientations'], [
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ]);
    expect(
      calls['SystemChrome.setEnabledSystemUIMode'],
      'SystemUiMode.immersiveSticky',
    );
  });
}
