import 'package:findit/src/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Wraps a widget with the app's localization setup (English) so widget
/// tests render real localized strings.
///
/// Mirrors the delegate wiring of FindItApp: AppLocalizations.delegate plus
/// material_ui's global delegates (see lib/src/app.dart for why the generated
/// list is not used directly).
Widget wrapWithApp(Widget child) {
  return MaterialApp(
    localizationsDelegates: <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: child,
  );
}

/// Gives widget tests a tall canvas (1000×2400 logical pixels) so long
/// screens — forms, report lists — render fully instead of leaving widgets
/// unbuilt below the default 800×600 viewport.
void useTallCanvas(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
