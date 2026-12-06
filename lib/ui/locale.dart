import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';

/// Oyunun desteklediği diller.
const appLocales = [Locale('en'), Locale('tr')];

/// Uygulamanın ve Material bileşenlerinin çeviri kaynakları.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Hangi dilde açılacağına karar verir.
///
/// Oyuncu menüden bir dil seçtiyse ([override]) o kullanılır. Seçmediyse
/// telefonun dil listesine bakılır: ilk sıradaki dil Türkçe ise Türkçe, değilse
/// İngilizce (küresel varsayılan).
Locale resolveAppLocale(String? override, List<Locale>? deviceLocales) {
  if (override != null) {
    for (final l in appLocales) {
      if (l.languageCode == override) return l;
    }
  }
  final first = (deviceLocales == null || deviceLocales.isEmpty)
      ? null
      : deviceLocales.first;
  return first?.languageCode == 'tr' ? const Locale('tr') : const Locale('en');
}

extension AppLocalizationsX on BuildContext {
  /// Kısayol: `context.l10n.menuPlay`
  AppLocalizations get l10n => AppLocalizations.of(this);
}
