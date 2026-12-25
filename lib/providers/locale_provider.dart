import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Langue de l'interface (français, anglais, arabe), conservée entre les
/// sessions. L'arabe bascule toute l'interface de droite à gauche (RTL)
/// grâce à `GlobalWidgetsLocalizations`.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._prefs) : _locale = _read(_prefs);

  static const _key = 'locale';
  static const supportedLocales = [Locale('fr'), Locale('en'), Locale('ar')];
  static const fallback = Locale('fr');

  final SharedPreferences _prefs;

  /// `null` : langue du téléphone si elle est prise en charge.
  Locale? _locale;

  Locale? get locale => _locale;

  static Locale? _read(SharedPreferences prefs) {
    final code = prefs.getString(_key);
    if (code == null) return null;
    return supportedLocales.firstWhere(
      (locale) => locale.languageCode == code,
      orElse: () => fallback,
    );
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    _locale = locale;
    Intl.defaultLocale = locale.languageCode;
    notifyListeners();
    await _prefs.setString(_key, locale.languageCode);
  }

  /// Résolution de la langue affichée : choix de l'utilisateur, sinon langue
  /// du système, sinon français.
  static Locale resolve(Locale? deviceLocale, Iterable<Locale> supported) {
    final match = supported.where(
      (locale) => locale.languageCode == deviceLocale?.languageCode,
    );
    final resolved = match.isNotEmpty ? match.first : fallback;
    Intl.defaultLocale = resolved.languageCode;
    return resolved;
  }
}
