import 'package:eco_app_front/app/main_shell.dart';
import 'package:eco_app_front/app/widgets/app_bottom_bar.dart';
import 'package:eco_app_front/features/auth/presentation/pages/sign_in_page.dart';
import 'package:eco_app_front/features/onboarding/presentation/pages/get_started_page.dart';
import 'package:eco_app_front/features/onboarding/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('opens from splash to the main shell', (tester) async {
    await pumpEcoApp(tester);
    expect(find.byType(SplashPage), findsOneWidget);

    // The splash page moves on by itself after two seconds.
    await tester.pump(const Duration(seconds: 2));
    await pumpTransition(tester);
    expect(find.byType(GetStartedPage), findsOneWidget);
    expect(find.byType(SplashPage), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(GetStartedPage),
        matching: find.byType(GestureDetector),
      ),
    );
    await pumpTransition(tester);
    expect(find.byType(SignInPage), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SignInPage),
        matching: find.byType(InkWell),
      ),
    );
    await pumpTransition(tester);
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(AppBottomBar), findsOneWidget);

    // The Total Waste tab loads in the background with a short delay.
    await tester.pump(const Duration(seconds: 2));
  });

  for (final (locale, direction) in [
    (english, TextDirection.ltr),
    (arabic, TextDirection.rtl),
  ]) {
    testWidgets('pumpPage uses the language ${locale.languageCode}', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const SignInPage(),
        locale: locale,
        size: smallPhone,
      );

      final context = tester.element(find.byType(SignInPage));
      expect(Localizations.localeOf(context), locale);
      expect(Directionality.of(context), direction);
      expect(MediaQuery.sizeOf(context), smallPhone);
    });
  }
}
