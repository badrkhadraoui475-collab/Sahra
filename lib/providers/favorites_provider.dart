import 'package:flutter/foundation.dart';

import '../models/event.dart';
import '../services/local_db.dart';

/// Favoris de l'utilisateur, stockés uniquement dans SQLite : disponibles
/// hors ligne, sans aller-retour réseau.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._db);

  final LocalDb _db;
  String? _uid;
  String? _requestedUid;
  bool _disposed = false;
  List<Event> _favorites = const [];
  Set<String> _ids = const {};
  bool _loading = false;

  /// Dernier catalogue lu sur le serveur : il rafraîchit les copies locales
  /// des favoris (prix, places, date) au chargement et à chaque
  /// synchronisation.
  List<Event> _fresh = const [];
  DateTime? _freshAt;

  List<Event> get favorites => _favorites;
  bool get loading => _loading;
  int get count => _favorites.length;

  bool isFavorite(String eventId) => _ids.contains(eventId);

  /// Appelé par le ProxyProvider pendant le build : le changement
  /// d'utilisateur est reporté pour ne pas notifier en pleine construction.
  void updateUser(String? uid) {
    if (uid == _requestedUid) return;
    _requestedUid = uid;
    Future.microtask(() => _switchUser(uid));
  }

  void _switchUser(String? uid) {
    if (_disposed || uid != _requestedUid || uid == _uid) return;
    _uid = uid;
    _favorites = const [];
    _ids = const {};
    if (uid == null) {
      notifyListeners();
      return;
    }
    _load(uid);
  }

  Future<void> _load(String uid) async {
    _loading = true;
    notifyListeners();
    try {
      // Catalogue synchronisé avant la connexion : appliqué d'abord.
      await _refreshCopies(uid);
      final favorites = await _db.favorites(uid);
      if (_disposed || _uid != uid) return;
      _favorites = favorites;
      _ids = favorites.map((event) => event.id).toSet();
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Ajoute ou retire ; renvoie `true` si l'événement est désormais favori.
  Future<bool> toggle(Event event) async {
    if (isFavorite(event.id)) {
      await remove(event);
      return false;
    }
    await add(event);
    return true;
  }

  Future<void> add(Event event) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.addFavorite(uid, event);
    _favorites = [event, ..._favorites.where((e) => e.id != event.id)];
    _ids = {..._ids, event.id};
    notifyListeners();
  }

  Future<void> remove(Event event) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.removeFavorite(uid, event.id);
    _favorites = _favorites.where((e) => e.id != event.id).toList();
    _ids = {..._ids}..remove(event.id);
    notifyListeners();
  }

  /// Appelé par le ProxyProvider pendant le build : seul un catalogue lu sur
  /// le serveur ([syncedAt] non nul) est appliqué, une fois par
  /// synchronisation ; les simples changements de filtre sont ignorés.
  void updateCatalog(List<Event> events, DateTime? syncedAt) {
    if (syncedAt == null || syncedAt == _freshAt || events.isEmpty) return;
    _freshAt = syncedAt;
    _fresh = events;
    Future.microtask(_applyCatalog);
  }

  /// Rafraîchit prix, places et date des favoris affichés et de leur copie
  /// SQLite. Sans utilisateur, [_load] s'en charge à la connexion.
  Future<void> _applyCatalog() async {
    final uid = _uid;
    if (_disposed || uid == null) return;
    if (!await _refreshCopies(uid) || _disposed || _uid != uid) return;
    final byId = {for (final event in _fresh) event.id: event};
    // Mise à jour en mémoire : un favori ajouté ou retiré pendant
    // l'écriture n'est pas écrasé.
    _favorites = [for (final event in _favorites) byId[event.id] ?? event];
    notifyListeners();
  }

  Future<bool> _refreshCopies(String uid) async {
    if (_fresh.isEmpty) return false;
    try {
      await _db.refreshFavorites(uid, _fresh);
      return true;
    } catch (error) {
      debugPrint('Favoris non rafraîchis : $error');
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
