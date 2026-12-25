import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import 'bidi.dart';

/// Formats de prix, dates et nombres selon la langue de l'interface.
///
/// Les dates sont affichées telles quelles : celle d'un événement doit déjà
/// être à l'heure de Tunis (`Event.startInTunis`, `Booking.eventDateInTunis`).
abstract final class Formatters {
  static String _locale(BuildContext context) =>
      Localizations.localeOf(context).languageCode;

  /// Chiffres latins même en arabe, comme dans les prix, les notifications et
  /// l'usage tunisien : « 21:30 », pas « ٢١:٣٠ ».
  static String _date(DateFormat format, DateTime date) =>
      (format..useNativeDigits = false).format(date);

  /// `35 DT`, `35,5 DT`, `35.5 د.ت` : au plus trois décimales (millimes).
  static String price(BuildContext context, double amount) {
    final number = NumberFormat('#,##0.###', _locale(context)).format(amount);
    return '$number ${AppLocalizations.of(context).currencySuffix}';
  }

  /// Montant dans une devise étrangère (Stripe débite en euros en test).
  static String money(BuildContext context, double amount, String currency) {
    return NumberFormat.simpleCurrency(
      locale: _locale(context),
      name: currency,
    ).format(amount);
  }

  /// `samedi 12 juillet 2026`
  static String fullDate(BuildContext context, DateTime date) =>
      _date(DateFormat.yMMMMEEEEd(_locale(context)), date);

  /// `12 juil.`
  static String shortDate(BuildContext context, DateTime date) =>
      _date(DateFormat.MMMd(_locale(context)), date);

  /// `sam. 12 juil.`
  static String dayAndDate(BuildContext context, DateTime date) =>
      _date(DateFormat.MMMEd(_locale(context)), date);

  /// `21:30`
  static String time(BuildContext context, DateTime date) =>
      _date(DateFormat.Hm(_locale(context)), date);

  /// `12 juil., 21:30`
  static String dateTime(BuildContext context, DateTime date) =>
      list(context, [shortDate(context, date), time(context, date)]);

  /// `sam. 12 juil., 21:30`
  static String dayAndTime(BuildContext context, DateTime date) =>
      list(context, [dayAndDate(context, date), time(context, date)]);

  /// `samedi 12 juillet 2026, 21:30`
  static String fullDateAndTime(BuildContext context, DateTime date) =>
      list(context, [fullDate(context, date), time(context, date)]);

  /// `2 billets, VIP` : éléments d'une même ligne, séparés par la virgule de
  /// la langue (« ، » en arabe). Un élément vide est ignoré.
  static String list(BuildContext context, List<String> items) => [
    for (final item in items)
      if (item.isNotEmpty) isolate(context, item),
  ].join(AppLocalizations.of(context).listSeparator);

  /// Jour du mois et mois abrégé, pour les « tampons » de date des cartes.
  static String day(BuildContext context, DateTime date) =>
      _date(DateFormat.d(_locale(context)), date);
  static String month(BuildContext context, DateTime date) =>
      _date(DateFormat.MMM(_locale(context)), date);

  /// `1,2 k` fans.
  static String compact(BuildContext context, int value) =>
      NumberFormat.compact(locale: _locale(context)).format(value);

  /// `3:27`
  static String duration(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }
}
