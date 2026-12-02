import 'package:flutter/material.dart';
import 'app_text.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const List<Locale> supportedLocales = AppText.supportedLocales;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(AppText.localeNotifier.value);
  }

  String translate(String key) {
    final normalized = AppText.normalizeLanguage(locale.languageCode);
    return AppText.text[normalized]?[key] ??
        AppText.text['ENGLISH']?[key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'hi', 'mr'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      true;
}

extension AppLocalizationExtension on BuildContext {
  String tr(String key) => AppLocalizations.of(this).translate(key);
}
