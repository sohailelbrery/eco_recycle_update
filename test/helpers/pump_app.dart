import 'package:eco_app_front/app/app.dart';
import 'package:eco_app_front/app/locale_controller.dart';
import 'package:eco_app_front/app/router.dart';
import 'package:eco_app_front/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Screen sizes every new page is checked at, in logical pixels.
const smallPhone = Size(360, 640);
const largePhone = Size(412, 915);

const english = Locale('en');
const arabic = Locale('ar');

/// Opens the whole app from its first route.
Future<LocaleController> pumpEcoApp(
  WidgetTester tester, {
  Locale locale = english,
  Size size = largePhone,
}) {
  return _pump(tester, const EcoApp(), locale: locale, size: size);
}

/// Opens a single [page] with the app's languages, routes and providers.
Future<LocaleController> pumpPage(
  WidgetTester tester,
  Widget page, {
  Locale locale = english,
  Size size = largePhone,
}) {
  return _pump(
    tester,
    Consumer<LocaleController>(
      builder: (_, controller, _) => MaterialApp(
        locale: controller.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: page,
      ),
    ),
    locale: locale,
    size: size,
  );
}

/// Moves past a page transition and loads the new page's images. Some pages
/// animate forever, so `pumpAndSettle` would time out on them.
Future<void> pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await loadImages(tester);
}

/// Loads every image on screen, so that images without a fixed size get one.
Future<void> loadImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate().toList()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
}

Future<LocaleController> _pump(
  WidgetTester tester,
  Widget child, {
  required Locale locale,
  required Size size,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  final controller = LocaleController()..setLocale(locale);
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider<LocaleController>.value(
      value: controller,
      child: child,
    ),
  );
  await loadImages(tester);
  return controller;
}
