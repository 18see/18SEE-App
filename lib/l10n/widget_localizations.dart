import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Material and Cupertino widget chrome (OK, Cancel, and so on) ships in
/// English. These delegates load those English strings for every locale.
class EnglishMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const EnglishMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return SynchronousFuture<MaterialLocalizations>(const DefaultMaterialLocalizations());
  }

  @override
  bool shouldReload(EnglishMaterialLocalizationsDelegate old) => false;
}

class EnglishCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const EnglishCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return SynchronousFuture<CupertinoLocalizations>(const DefaultCupertinoLocalizations());
  }

  @override
  bool shouldReload(EnglishCupertinoLocalizationsDelegate old) => false;
}

const List<LocalizationsDelegate<dynamic>> widgetLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  EnglishMaterialLocalizationsDelegate(),
  EnglishCupertinoLocalizationsDelegate(),
];
