import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/booking.dart';
import '../services/booking_repository.dart';

/// Billets de l'utilisateur : flux temps réel Firestore, recopiés dans
/// SQLite pour rester consultables (QR code compris) sans réseau.
class TicketsProvider extends ChangeNotifier {
  TicketsProvider(this._repository);

  final BookingRepository _repository;
  String? _uid;
  String? _requestedUid;
  bool _disposed = false;
  StreamSubscription<({List<Booking> bookings, bool fromCache})>? _subscription;
  List<Booking> _bookings = const [];
  bool _loading = false;
  Object? _error;
  bool _fromCache = false;

  List<Booking> get all => _bookings;
  bool get loading => _loading;
  Object? get error => _error;
  bool get fromCache => _fromCache;

  List<Booking> get upcoming =>
      _bookings.where((booking) => booking.isUpcoming).toList()
        ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

  List<Booking> get past =>
      _bookings.where((booking) => booking.isPast).toList()
        ..sort((a, b) => b.eventDate.compareTo(a.eventDate));

  List<Booking> get cancelled =>
      _bookings.where((booking) => booking.isInactive).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get upcomingCount => _bookings
      .where((b) => b.status == BookingStatus.confirmed && b.isUpcoming)
      .length;

  double get totalSpent => _bookings
      .where((booking) => booking.status == BookingStatus.confirmed)
      .fold(0, (sum, booking) => sum + booking.total);

  Set<String> get bookedEventIds => _bookings
      .where((booking) => booking.status == BookingStatus.confirmed)
      .map((booking) => booking.eventId)
      .toSet();

  Booking? byId(String id) {
    for (final booking in _bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  /// Appelé par le ProxyProvider pendant le build : changement reporté.
  void updateUser(String? uid) {
    if (uid == _requestedUid) return;
    _requestedUid = uid;
    Future.microtask(() => _switchUser(uid));
  }

  void _switchUser(String? uid) {
    if (_disposed || uid != _requestedUid || uid == _uid) return;
    final previous = _uid;
    _uid = uid;
    _subscription?.cancel();
    _subscription = null;
    _bookings = const [];
    _error = null;
    _fromCache = false;
    // Déconnexion (volontaire ou session révoquée) : les billets du compte,
    // QR codes et coordonnées compris, ne restent pas sur le téléphone. Ils
    // sont de nouveau téléchargés à la prochaine connexion.
    if (previous != null) {
      unawaited(
        _repository
            .clearCachedTickets(previous)
            .catchError(
              (Object error) =>
                  debugPrint('Billets locaux non purgés : $error'),
            ),
      );
    }
    if (uid == null) {
      _loading = false;
      notifyListeners();
      return;
    }
    _loading = true;
    notifyListeners();
    _start(uid);
  }

  Future<void> _start(String uid) async {
    // 1. Affichage immédiat de la copie locale (utile hors ligne).
    final cached = await _repository.cachedTickets(uid);
    if (_disposed || _uid != uid) return;
    if (cached.isNotEmpty) {
      _bookings = cached;
      _fromCache = true;
      _loading = false;
      notifyListeners();
    }
    // 2. Flux temps réel : chaque réponse du serveur est recopiée dans SQLite.
    _subscription = _repository
        .watchUserBookings(uid)
        .listen(
          (result) {
            final (:bookings, :fromCache) = result;
            if (fromCache && bookings.isEmpty && _bookings.isNotEmpty) {
              // Instantané vide venant du cache Firestore hors ligne : on
              // garde les billets SQLite.
              _loading = false;
              notifyListeners();
              return;
            }
            _bookings = bookings;
            // Hors ligne, Firestore répond aussitôt depuis son cache : la
            // note « billets enregistrés sur ce téléphone » reste affichée
            // jusqu'à la réponse du serveur.
            _fromCache = fromCache;
            _loading = false;
            _error = null;
            notifyListeners();
            // Seul ce que le serveur a confirmé remplace la copie locale (le
            // cache Firestore peut être incomplet).
            if (!fromCache) unawaited(_repository.cacheTickets(uid, bookings));
          },
          onError: (Object error) {
            _loading = false;
            _fromCache = _bookings.isNotEmpty;
            _error = _bookings.isEmpty ? error : null;
            notifyListeners();
          },
        );
  }

  Future<void> retry() async {
    final uid = _uid;
    if (uid == null) return;
    _uid = null;
    _switchUser(uid);
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
