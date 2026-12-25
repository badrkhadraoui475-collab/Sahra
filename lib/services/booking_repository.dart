import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/booking.dart';
import '../models/payment_transaction.dart';
import 'local_db.dart';

/// Réservations et transactions (lecture seule côté client : seules les
/// Cloud Functions écrivent dans `bookings` et `transactions`).
class BookingRepository {
  BookingRepository({required LocalDb localDb, FirebaseFirestore? firestore})
    : _local = localDb,
      _db = firestore ?? FirebaseFirestore.instance;

  final LocalDb _local;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');

  /// Billets de l'utilisateur. `fromCache` : instantané lu dans le cache
  /// local de Firestore (hors ligne), pas encore confirmé par le serveur ;
  /// les métadonnées produisent un nouvel instantané quand le serveur répond.
  Stream<({List<Booking> bookings, bool fromCache})> watchUserBookings(
    String uid,
  ) => _bookings
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => (
          bookings: snapshot.docs.map(Booking.fromFirestore).toList(),
          fromCache: snapshot.metadata.isFromCache,
        ),
      );

  Stream<Booking?> watchBooking(String id) => _bookings
      .doc(id)
      .snapshots()
      .map(
        (snapshot) => snapshot.exists ? Booking.fromFirestore(snapshot) : null,
      );

  /// Billet [id] de l'utilisateur [uid] : Firestore, ou copie SQLite quand le
  /// réseau manque. `null` si le billet n'existe pas ou appartient à un autre
  /// compte (appui sur la notification d'un compte précédent).
  Future<Booking?> getBooking(String uid, String id) async {
    try {
      final snapshot = await _bookings
          .doc(id)
          .get()
          .timeout(const Duration(seconds: 10));
      if (!snapshot.exists) return null;
      // Hors ligne, le cache de Firestore (commun à tous les comptes du
      // téléphone) répond sans les règles de sécurité : on vérifie le titulaire.
      final booking = Booking.fromFirestore(snapshot);
      return booking.userId == uid ? booking : null;
    } on FirebaseException catch (error) {
      // Billet d'un autre compte : les règles refusent la lecture, et la copie
      // locale ne doit pas la contourner.
      if (error.code == 'permission-denied') return null;
      if (!_isNetworkError(error)) rethrow;
    } on TimeoutException {
      // Réseau trop lent : copie locale.
    }
    return _local.cachedTicket(uid, id);
  }

  static bool _isNetworkError(FirebaseException error) =>
      error.code == 'unavailable' || error.code == 'deadline-exceeded';

  Stream<List<PaymentTransaction>> watchUserTransactions(String uid) => _db
      .collection('transactions')
      .where('userId', isEqualTo: uid)
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map(PaymentTransaction.fromFirestore).toList(),
      );

  /// Dernières réservations, tous utilisateurs (organisateurs uniquement).
  Stream<List<Booking>> watchRecentBookings({int limit = 50}) => _bookings
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(Booking.fromFirestore).toList());

  Future<void> cacheTickets(String uid, List<Booking> bookings) =>
      _local.replaceTickets(uid, bookings);

  Future<List<Booking>> cachedTickets(String uid) => _local.cachedTickets(uid);

  Future<void> clearCachedTickets(String uid) => _local.clearTickets(uid);
}
