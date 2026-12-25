import 'package:cloud_firestore/cloud_firestore.dart';

/// La Tunisie n'applique pas l'heure d'été : UTC+1 toute l'année.
const _tunisOffset = Duration(hours: 1);

/// Jour et heure qu'il est à Tunis à l'instant [date], quel que soit le fuseau
/// du téléphone. Un événement s'affiche et se saisit à cette heure, celle des
/// notifications du serveur.
///
/// Pour l'affichage et le jour de la semaine seulement : le résultat est un
/// instant décalé, à ne pas enregistrer ni comparer à `DateTime.now()`.
DateTime toTunisTime(DateTime date) => date.toUtc().add(_tunisOffset);

/// Instant d'un jour et d'une heure lus à Tunis.
DateTime fromTunisTime(
  int year,
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
  int second = 0,
]) =>
    DateTime.utc(year, month, day, hour, minute, second).subtract(_tunisOffset);

/// Convertit les différentes représentations de date rencontrées
/// (Timestamp Firestore, millisecondes du cache SQLite, ISO 8601 de l'API).
/// Une chaîne sans fuseau est une heure de Tunis, comme sur le serveur
/// (`toEventDate` de functions/src/helpers.js).
DateTime? parseDate(Object? value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is double) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }
  if (value is String) {
    final date = DateTime.tryParse(value);
    if (date == null || date.isUtc) return date?.toLocal();
    return fromTunisTime(
      date.year,
      date.month,
      date.day,
      date.hour,
      date.minute,
      date.second,
    ).toLocal();
  }
  if (value is Map) {
    final seconds = value['_seconds'] ?? value['seconds'];
    if (seconds is num) {
      return DateTime.fromMillisecondsSinceEpoch((seconds * 1000).toInt());
    }
  }
  return null;
}

/// Date sérialisable en JSON pour le cache local.
int? dateToMillis(DateTime? date) => date?.millisecondsSinceEpoch;
