import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/booking.dart';
import '../models/event.dart';

/// Base de données locale SQLite (sqflite) pour le fonctionnement hors ligne :
/// - `events_cache` : dernier catalogue téléchargé ;
/// - `favorites` : favoris de chaque utilisateur (stockés uniquement ici) ;
/// - `tickets_cache` : billets, pour afficher le QR code sans réseau.
class LocalDb {
  LocalDb({this.fileName = 'sahra.db'});

  final String fileName;
  Database? _db;

  static const _syncKey = 'events_synced_at';

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('LocalDb.open() doit être appelé au démarrage.');
    }
    return db;
  }

  Future<void> open() async {
    if (_db != null) return;
    final directory = await getDatabasesPath();
    _db = await openDatabase(
      p.join(directory, fileName),
      version: 1,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE events_cache (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        start_date INTEGER NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE favorites (
        user_id TEXT NOT NULL,
        event_id TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        PRIMARY KEY (user_id, event_id)
      )''');
    await db.execute('''
      CREATE TABLE tickets_cache (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        data TEXT NOT NULL,
        event_date INTEGER NOT NULL
      )''');
    await db.execute('CREATE INDEX idx_tickets_user ON tickets_cache(user_id)');
    await db.execute('CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT)');
  }

  Map<String, dynamic> _decode(Object? data) =>
      jsonDecode(data as String) as Map<String, dynamic>;

  // ---------------------------------------------------------------------------
  // Catalogue
  // ---------------------------------------------------------------------------

  Future<void> replaceEvents(List<Event> events) async {
    await _database.transaction((txn) async {
      await txn.delete('events_cache');
      final batch = txn.batch();
      for (final event in events) {
        batch.insert('events_cache', {
          'id': event.id,
          'data': jsonEncode(event.toJson()),
          'start_date': event.startDate.millisecondsSinceEpoch,
        });
      }
      batch.insert('meta', {
        'key': _syncKey,
        'value': DateTime.now().millisecondsSinceEpoch.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await batch.commit(noResult: true);
    });
  }

  Future<List<Event>> cachedEvents() async {
    final rows = await _database.query(
      'events_cache',
      orderBy: 'start_date ASC',
    );
    return rows.map((row) => Event.fromJson(_decode(row['data']))).toList();
  }

  Future<Event?> cachedEvent(String id) async {
    final rows = await _database.query(
      'events_cache',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Event.fromJson(_decode(rows.first['data']));
  }

  Future<DateTime?> eventsSyncedAt() async {
    final rows = await _database.query(
      'meta',
      where: 'key = ?',
      whereArgs: [_syncKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final millis = int.tryParse(rows.first['value'] as String? ?? '');
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> clearEvents() async {
    await _database.delete('events_cache');
    await _database.delete('meta', where: 'key = ?', whereArgs: [_syncKey]);
  }

  // ---------------------------------------------------------------------------
  // Favoris
  // ---------------------------------------------------------------------------

  Future<List<Event>> favorites(String userId) async {
    final rows = await _database.query(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return rows.map((row) => Event.fromJson(_decode(row['data']))).toList();
  }

  Future<void> addFavorite(String userId, Event event) async {
    await _database.insert('favorites', {
      'user_id': userId,
      'event_id': event.id,
      'data': jsonEncode(event.toJson()),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeFavorite(String userId, String eventId) async {
    await _database.delete(
      'favorites',
      where: 'user_id = ? AND event_id = ?',
      whereArgs: [userId, eventId],
    );
  }

  /// Met à jour la copie locale des favoris (prix, places) après une
  /// synchronisation du catalogue.
  Future<void> refreshFavorites(String userId, List<Event> fresh) async {
    final byId = {for (final event in fresh) event.id: event};
    final rows = await _database.query(
      'favorites',
      columns: ['event_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final batch = _database.batch();
    for (final row in rows) {
      final event = byId[row['event_id']];
      if (event == null) continue;
      batch.update(
        'favorites',
        {'data': jsonEncode(event.toJson())},
        where: 'user_id = ? AND event_id = ?',
        whereArgs: [userId, event.id],
      );
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // Billets
  // ---------------------------------------------------------------------------

  Future<void> replaceTickets(String userId, List<Booking> bookings) async {
    await _database.transaction((txn) async {
      await txn.delete(
        'tickets_cache',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      final batch = txn.batch();
      for (final booking in bookings) {
        batch.insert('tickets_cache', {
          'id': booking.id,
          'user_id': userId,
          'data': jsonEncode(booking.toJson()),
          'event_date': booking.eventDate.millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Booking>> cachedTickets(String userId) async {
    final rows = await _database.query(
      'tickets_cache',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'event_date ASC',
    );
    return rows.map((row) => Booking.fromJson(_decode(row['data']))).toList();
  }

  /// Billet [id] s'il appartient à [userId] : la table garde les billets de
  /// chaque compte passé sur le téléphone.
  Future<Booking?> cachedTicket(String userId, String id) async {
    final rows = await _database.query(
      'tickets_cache',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
      limit: 1,
    );
    return rows.isEmpty ? null : Booking.fromJson(_decode(rows.first['data']));
  }

  /// Déconnexion : les billets du compte (QR code, coordonnées de
  /// l'acheteur) ne restent pas sur le téléphone.
  Future<void> clearTickets(String userId) async {
    await _database.delete(
      'tickets_cache',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
