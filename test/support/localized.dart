import 'package:material_ui/material_ui.dart';
import 'package:see_app/l10n/app_localizations.dart';
import 'package:see_app/l10n/widget_localizations.dart';

Widget localized(Widget home, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ...widgetLocalizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  );
}
