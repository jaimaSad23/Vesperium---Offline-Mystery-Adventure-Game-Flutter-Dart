import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vesperium/presentation/theme/vesperium_tokens.dart';

import '../helpers/app_harness.dart';

void main() {
  testWidgets('loading shows the title card, then the menu', (tester) async {
    await startApp(tester, FakeSettingsRepository(stillSettings));
    expect(find.text('Lighting the lamps'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);

    await tester.pump(VesperiumMotion.titleCard);
    await tester.pumpAndSettle();
    expect(find.text('Lighting the lamps'), findsNothing);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('the menu still opens when settings cannot load', (tester) async {
    await startApp(tester, FakeSettingsRepository()..broken = true);
    await tester.pump(VesperiumMotion.titleCard);
    await tester.pump(VesperiumMotion.page);
    await tester.pump(VesperiumMotion.page);
    expect(find.text('Settings'), findsOneWidget);
  });

  const pages = {
    'The Invitation': 'You have been appointed.',
    'Settings': 'Ambience',
    'Credits': 'Your privacy',
  };

  for (final MapEntry(key: label, value: content) in pages.entries) {
    testWidgets('$label opens, and both ways back work', (tester) async {
      await openMenu(tester, FakeSettingsRepository(stillSettings));

      await tapText(tester, label);
      expect(find.text(content), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text(content), findsNothing);
      expect(find.text('Leave'), findsOneWidget);

      await tapText(tester, label);
      expect(find.text(content), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(content), findsNothing);
      expect(find.text('Leave'), findsOneWidget);
    });
  }

  testWidgets('Leave closes the app', (tester) async {
    await openMenu(tester, FakeSettingsRepository(stillSettings));
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      calls.add(call.method);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tapText(tester, 'Leave');
    expect(calls, contains('SystemNavigator.pop'));
  });
}
