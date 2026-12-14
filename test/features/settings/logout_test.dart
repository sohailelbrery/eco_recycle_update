import 'package:eco_app_front/app/main_shell.dart';
import 'package:eco_app_front/app/routes.dart';
import 'package:eco_app_front/features/auth/presentation/pages/sign_in_page.dart';
import 'package:eco_app_front/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Future<void> openLogoutDialog(WidgetTester tester) async {
    await pumpPage(
      tester,
      const MainShell(initialIndex: 4, initialMenuRoute: AppRoutes.settings),
    );
    // The Total Waste tab loads in the background with a short delay.
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await pumpTransition(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  testWidgets('confirming logout opens Sign In with no way back', (
    tester,
  ) async {
    await openLogoutDialog(tester);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await pumpTransition(tester);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(MainShell, skipOffstage: false), findsNothing);

    await tester.binding.handlePopRoute();
    await pumpTransition(tester);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.byType(MainShell, skipOffstage: false), findsNothing);
  });

  testWidgets('cancelling logout stays on Settings', (tester) async {
    await openLogoutDialog(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await pumpTransition(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SettingsPage), findsOneWidget);
  });
}
