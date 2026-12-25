import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/utils/dates.dart';
import '../models/event.dart';

/// Événements de démonstration (`assets/data/demo_events.json`), importés
/// depuis l'espace organisateur. Les dates sont relatives au jour de
/// l'import pour que le catalogue soit toujours « à venir ».
abstract final class DemoData {
  static Future<List<Event>> load({DateTime? now}) async {
    final raw = await rootBundle.loadString('assets/data/demo_events.json');
    final items = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    // Jour et heures à Tunis, quel que soit le fuseau du téléphone.
    final today = toTunisTime(now ?? DateTime.now());
    return items.map((json) {
      final offset = (json['dayOffset'] as num).toInt();
      final time = (json['time'] as String).split(':');
      final start = fromTunisTime(
        today.year,
        today.month,
        today.day + offset,
        int.parse(time[0]),
        int.parse(time[1]),
      );
      return Event.fromMap(json['id'] as String, {
        ...json,
        'startDate': start.millisecondsSinceEpoch,
      });
    }).toList();
  }
}
