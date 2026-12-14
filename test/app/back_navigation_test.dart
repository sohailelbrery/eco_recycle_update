import 'package:eco_app_front/app/main_shell.dart';
import 'package:eco_app_front/app/routes.dart';
import 'package:eco_app_front/app/widgets/app_bottom_bar.dart';
import 'package:eco_app_front/features/sections/presentation/pages/sections_page.dart';
import 'package:eco_app_front/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  late List<MethodCall> platformCalls;

  int timesLeftApp() =>
      platformCalls.where((c) => c.method == 'SystemNavigator.pop').length;

  Future<void> openShell(
    WidgetTester tester, {
    int index = 0,
    String? menuRoute,
  }) async {
    platformCalls = [];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await pumpPage(
      tester,
      MainShell(initialIndex: index, initialMenuRoute: menuRoute),
    );
    // The Total Waste tab loads in the background with a short delay.
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await pumpTransition(tester);
  }

  int currentTab(WidgetTester tester) =>
      tester.widget<AppBottomBar>(find.byType(AppBottomBar)).index;

  testWidgets('Back on Home leaves the app once', (tester) async {
    await openShell(tester);

    await pressBack(tester);
    expect(timesLeftApp(), 1);
  });

  for (final tab in [1, 2, 3, 4]) {
    testWidgets('Back on tab $tab returns to Home', (tester) async {
      await openShell(tester, index: tab);
      expect(currentTab(tester), tab);

      await pressBack(tester);
      expect(currentTab(tester), 0);
      expect(timesLeftApp(), 0);
    });
  }

  testWidgets('Back closes a menu page, then goes Home, then leaves', (
    tester,
  ) async {
    await openShell(tester, index: 4);
    tester.widget<SectionsPage>(find.byType(SectionsPage)).openSettings();
    await pumpTransition(tester);
    expect(find.byType(SettingsPage), findsOneWidget);

    await pressBack(tester);
    expect(find.byType(SettingsPage), findsNothing);
    expect(find.byType(SectionsPage), findsOneWidget);
    expect(currentTab(tester), 4);

    await pressBack(tester);
    expect(currentTab(tester), 0);
    expect(timesLeftApp(), 0);

    await pressBack(tester);
    expect(timesLeftApp(), 1);
  });

  testWidgets('Back closes a dialog before anything else', (tester) async {
    await openShell(tester, index: 4, menuRoute: AppRoutes.settings);
    await tester.tap(find.byIcon(Icons.logout_rounded));
    await pumpTransition(tester);
    expect(find.byType(AlertDialog), findsOneWidget);

    await pressBack(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(currentTab(tester), 4);
  });

  // Newer Android versions only send Back to the app if it asks for it.
  testWidgets(
    'the app asks Android to send it the Back button',
    (tester) async {
      bool? lastRequest() =>
          platformCalls
                  .where(
                    (c) =>
                        c.method == 'SystemNavigator.setFrameworkHandlesBack',
                  )
                  .lastOrNull
                  ?.arguments
              as bool?;

      await openShell(tester, index: 4);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.widget<SectionsPage>(find.byType(SectionsPage)).openSettings();
      await pumpTransition(tester);
      expect(lastRequest(), isTrue);

      await pressBack(tester);
      expect(find.byType(SectionsPage), findsOneWidget);
      expect(lastRequest(), isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
