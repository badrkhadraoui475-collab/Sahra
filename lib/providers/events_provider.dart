import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/search.dart';
import '../models/event.dart';
import '../services/events_repository.dart';

/// Catalogue, recherche et filtre par catégorie.
///
/// Recherche, filtre et événements consultés appartiennent au compte
/// connecté : ils repartent de zéro au changement de compte, et les
/// événements consultés sont enregistrés séparément pour chaque compte.
class EventsProvider extends ChangeNotifier {
  EventsProvider({
    required EventsRepository repository,
    required SharedPreferences prefs,
  }) : _repository = repository,
       _prefs = prefs {
    // Ancienne liste commune à tous les comptes du téléphone : impossible
    // d'en attribuer les entrées, on la retire.
    if (prefs.containsKey(_legacyViewedKey)) {
      unawaited(prefs.remove(_legacyViewedKey));
    }
    load();
  }

  static const _legacyViewedKey = 'viewed_event_ids';
  static String _viewedKey(String uid) => 'viewed_event_ids_$uid';

  final EventsRepository _repository;
  final SharedPreferences _prefs;
  String? _uid;
  String? _requestedUid;
  bool _disposed = false;
  List<String> _viewedIds = [];

  List<Event> _events = const [];
  bool _loading = false;
  Object? _error;
  bool _fromCache = false;
  DateTime? _syncedAt;
  EventCategory? _category;
  String _query = '';

  List<Event> get all => _events;
  bool get loading => _loading;
  Object? get error => _error;
  bool get fromCache => _fromCache;
  DateTime? get syncedAt => _syncedAt;
  EventCategory? get category => _category;
  String get query => _query;
  bool get hasFilters => _category != null || _query.trim().isNotEmpty;

  List<Event> get upcoming =>
      _events.where((event) => !event.isPast).toList(growable: false);

  List<Event> get featured =>
      upcoming.where((event) => event.featured).take(6).toList();

  List<Event> get filtered {
    Iterable<Event> result = upcoming;
    final category = _category;
    if (category != null) {
      result = result.where((event) => event.category == category);
    }
    final terms = searchTerms(_query);
    if (terms.isNotEmpty) {
      result = result.where((event) => matchesSearch(event.searchIndex, terms));
    }
    return result.toList();
  }

  /// Derniers événements consultés (signal faible pour les recommandations).
  List<Event> get viewedEvents =>
      _viewedIds.map(byId).whereType<Event>().toList(growable: false);

  Event? byId(String id) {
    for (final event in _events) {
      if (event.id == id) return event;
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
    _uid = uid;
    _viewedIds = [if (uid != null) ...?_prefs.getStringList(_viewedKey(uid))];
    _query = '';
    _category = null;
    notifyListeners();
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.fetchAll();
      _events = result.events;
      _fromCache = result.fromCache;
      _syncedAt = result.syncedAt;
    } catch (error) {
      _error = error;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  void setCategory(EventCategory? category) {
    if (category == _category) return;
    _category = category;
    notifyListeners();
  }

  void setQuery(String query) {
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  void clearFilters() {
    _category = null;
    _query = '';
    notifyListeners();
  }

  void markViewed(String eventId) {
    final uid = _uid;
    if (uid == null) return;
    _viewedIds
      ..remove(eventId)
      ..insert(0, eventId);
    if (_viewedIds.length > 20) _viewedIds.removeRange(20, _viewedIds.length);
    _prefs.setStringList(_viewedKey(uid), _viewedIds);
  }

  Future<void> clearCache() async {
    await _repository.clearCache();
    _syncedAt = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
