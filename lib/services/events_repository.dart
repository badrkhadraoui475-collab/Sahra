import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/dates.dart';
import '../models/event.dart';
import 'local_db.dart';

class EventsResult {
  const EventsResult({
    required this.events,
    required this.fromCache,
    this.syncedAt,
  });

  final List<Event> events;

  /// `true` quand le réseau a échoué et que le catalogue vient de SQLite.
  final bool fromCache;
  final DateTime? syncedAt;
}

/// Catalogue des événements : Cloud Firestore en ligne, SQLite hors ligne.
class EventsRepository {
  EventsRepository({required LocalDb localDb, FirebaseFirestore? firestore})
    : _local = localDb,
      _db = firestore ?? FirebaseFirestore.instance;

  final LocalDb _local;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  /// Lit le catalogue sur le serveur et le met en cache ; en cas d'échec
  /// (hors ligne, délai dépassé), renvoie la dernière copie locale.
  Future<EventsResult> fetchAll() async {
    try {
      final snapshot = await _events
          .orderBy('startDate')
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 12));
      final events = <Event>[];
      for (final doc in snapshot.docs) {
        try {
          events.add(Event.fromFirestore(doc));
        } catch (error) {
          // Un document mal saisi ne doit ni vider le catalogue, ni passer
          // pour une panne de réseau (catch ci-dessous).
          debugPrint('Événement ${doc.id} ignoré, données illisibles : $error');
        }
      }
      await _local.replaceEvents(events);
      return EventsResult(
        events: events,
        fromCache: false,
        syncedAt: DateTime.now(),
      );
    } catch (error) {
      final cached = await _local.cachedEvents();
      if (cached.isEmpty) rethrow;
      return EventsResult(
        events: cached,
        fromCache: true,
        syncedAt: await _local.eventsSyncedAt(),
      );
    }
  }

  /// Suivi en temps réel d'un événement (places restantes).
  Stream<Event?> watch(String id) => _events
      .doc(id)
      .snapshots()
      .map(
        (snapshot) => snapshot.exists ? Event.fromFirestore(snapshot) : null,
      );

  Future<String> create(Event event) async {
    final ref = await _events.add({
      ...event.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Met à jour un événement sans toucher aux compteurs `sold`, modifiés
  /// en parallèle par les Cloud Functions à chaque réservation.
  Future<void> update(Event original, Event edited) {
    final data = edited.toFirestore()..remove('tickets');
    for (final tier in edited.tickets.values) {
      if (original.tickets.containsKey(tier.id)) {
        data['tickets.${tier.id}.price'] = tier.price;
        data['tickets.${tier.id}.capacity'] = tier.capacity;
      } else {
        data['tickets.${tier.id}'] = tier.copyWith(sold: 0).toMap();
      }
    }
    for (final entry in original.tickets.entries) {
      final removed = !edited.tickets.containsKey(entry.key);
      if (removed && entry.value.sold == 0) {
        data['tickets.${entry.key}'] = FieldValue.delete();
      }
    }
    data['updatedAt'] = FieldValue.serverTimestamp();
    return _events.doc(original.id).update(data);
  }

  Future<void> delete(String id) => _events.doc(id).delete();

  /// Importe les événements de démo : ceux qui manquent sont créés, ceux qui
  /// sont passés reçoivent leur nouvelle date. Rien d'autre n'est écrit : les
  /// compteurs `sold` (tenus par les Cloud Functions à chaque réservation) et
  /// les événements encore à venir restent tels quels.
  ///
  /// Renvoie le nombre d'événements créés ou reprogrammés.
  Future<int> importAll(List<Event> events) async {
    // Lecture sur le serveur : un cache périmé ferait recréer un événement
    // existant, avec les compteurs `sold` du fichier de démo.
    final snapshot = await _events
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 12));
    final startDates = {
      for (final doc in snapshot.docs)
        doc.id: parseDate(doc.data()['startDate']),
    };
    final now = DateTime.now();
    final batch = _db.batch();
    var writes = 0;
    for (final event in events) {
      final ref = _events.doc(event.id);
      if (!startDates.containsKey(event.id)) {
        batch.set(ref, {
          ...event.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else if (startDates[event.id]?.isBefore(now) ?? true) {
        // Passé, ou date illisible : seule la date change.
        batch.update(ref, {
          'startDate': Timestamp.fromDate(event.startDate),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        continue;
      }
      writes++;
    }
    if (writes > 0) await batch.commit();
    return writes;
  }

  Future<DateTime?> lastSync() => _local.eventsSyncedAt();

  Future<void> clearCache() => _local.clearEvents();
}
