import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseException, User;
import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/models/app_user.dart';
import 'package:sahra/models/booking.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/providers/auth_provider.dart';
import 'package:sahra/providers/events_provider.dart';
import 'package:sahra/providers/favorites_provider.dart';
import 'package:sahra/providers/tickets_provider.dart';
import 'package:sahra/services/auth_service.dart';
import 'package:sahra/services/booking_repository.dart';
import 'package:sahra/services/events_repository.dart';
import 'package:sahra/services/local_db.dart';
import 'package:sahra/services/notification_service.dart';
import 'package:sahra/services/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Event _event(String id, {double price = 35, int sold = 0}) => Event(
  id: id,
  title: {'fr': id},
  description: const {'fr': ''},
  category: EventCategory.concert,
  city: 'Sousse',
  venue: 'Salle',
  startDate: DateTime(2030, 6, 1),
  imageUrl: '',
  tickets: {
    'standard': TicketTier(
      id: 'standard',
      price: price,
      capacity: 100,
      sold: sold,
    ),
  },
);

Booking _booking(String id) => Booking.fromMap(id, {
  'userId': 'a',
  'status': 'confirmed',
  'eventDate': DateTime(2030, 6, 1).millisecondsSinceEpoch,
  'createdAt': DateTime(2030, 1, 1).millisecondsSinceEpoch,
  'eventTitle': {'fr': 'Concert'},
});

/// Laisse s'exécuter les microtâches et les Future déjà résolus.
Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _FakeEvents implements EventsRepository {
  _FakeEvents(this.events);

  final List<Event> events;

  @override
  Future<EventsResult> fetchAll() async =>
      EventsResult(events: events, fromCache: false, syncedAt: DateTime(2030));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocalDb implements LocalDb {
  final favoritesByUser = <String, Map<String, Event>>{};

  @override
  Future<List<Event>> favorites(String userId) async => [
    ...?favoritesByUser[userId]?.values,
  ];

  @override
  Future<void> refreshFavorites(String userId, List<Event> fresh) async {
    final stored = favoritesByUser[userId] ?? {};
    for (final event in fresh) {
      if (stored.containsKey(event.id)) stored[event.id] = event;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBookings implements BookingRepository {
  final snapshots =
      StreamController<({List<Booking> bookings, bool fromCache})>();
  List<Booking> local = const [];
  final saved = <List<Booking>>[];
  final cleared = <String>[];

  @override
  Stream<({List<Booking> bookings, bool fromCache})> watchUserBookings(
    String uid,
  ) => snapshots.stream;

  @override
  Future<List<Booking>> cachedTickets(String uid) async => local;

  @override
  Future<void> cacheTickets(String uid, List<Booking> bookings) async =>
      saved.add(bookings);

  @override
  Future<void> clearCachedTickets(String uid) async => cleared.add(uid);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  _FakeUser(this.uid);

  @override
  final String uid;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthService implements AuthService {
  final _users = StreamController<User?>.broadcast();

  @override
  Stream<User?> authStateChanges() => _users.stream;

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) => _signIn('a');

  @override
  Future<User> signInWithGoogle() => _signIn('b');

  Future<User> _signIn(String uid) async {
    final user = _FakeUser(uid);
    _users.add(user);
    return user;
  }

  @override
  Future<void> signOut() async => _users.add(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Profils créés : saisie de l'inscription reçue par chaque compte.
class _FakeUsers implements UserRepository {
  bool offline = false;
  final profiles = <String, ({String? name, String? phone})>{};

  @override
  Stream<AppUser?> watch(String uid) => const Stream.empty();

  @override
  Future<void> ensureProfile(
    User user, {
    String? displayName,
    String? phone,
    String? locale,
  }) async {
    if (offline) {
      throw FirebaseException(plugin: 'firestore', code: 'unavailable');
    }
    profiles[user.uid] = (name: displayName, phone: phone);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Messagerie dont le démarrage ne se termine jamais : message initial sans
/// réponse, ou boîte de dialogue de permission laissée ouverte.
class _StuckNotifications implements NotificationService {
  @override
  Future<void> startMessaging() => Completer<void>().future;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Future<String?> getToken() async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  Future<void> clearSession() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('inscription', () {
    late _FakeUsers users;
    late AuthProvider auth;

    setUp(() {
      users = _FakeUsers();
      auth = AuthProvider(
        authService: _FakeAuthService(),
        users: users,
        notifications: _StuckNotifications(),
      );
    });
    tearDown(() => auth.dispose());

    Future<void> register() async {
      await auth.register(
        name: ' Amina ',
        email: 'a@example.com',
        password: 'Sahra2026',
        phone: '22123456',
      );
      await _settle();
    }

    test('profil créé même si la messagerie ne démarre pas', () async {
      await register();
      expect(users.profiles, {'a': (name: 'Amina', phone: '22123456')});
    });

    test('profil créé au retour du réseau', () async {
      users.offline = true;
      await register();
      expect(users.profiles, isEmpty);
      users.offline = false;
      auth.retryBootstrap();
      await _settle();
      expect(users.profiles, {'a': (name: 'Amina', phone: '22123456')});
    });

    test('saisie inachevée jamais reprise par le compte suivant', () async {
      users.offline = true;
      await register();
      await auth.signOut();
      await _settle();
      users.offline = false;
      await auth.signInWithGoogle();
      await _settle();
      expect(users.profiles, {'b': (name: null, phone: null)});
    });
  });

  test(
    'session : recherche et événements consultés propres au compte',
    () async {
      SharedPreferences.setMockInitialValues({
        // Ancienne liste commune à tous les comptes.
        'viewed_event_ids': ['concert'],
      });
      final prefs = await SharedPreferences.getInstance();
      final events = EventsProvider(
        repository: _FakeEvents([_event('concert'), _event('festival')]),
        prefs: prefs,
      );
      await _settle();
      expect(prefs.containsKey('viewed_event_ids'), isFalse);

      events.updateUser('a');
      await _settle();
      events
        ..markViewed('concert')
        ..setQuery('fairuz')
        ..setCategory(EventCategory.concert);
      expect(events.viewedEvents.map((event) => event.id), ['concert']);

      // Déconnexion puis autre compte : rien ne reste de la session de A.
      events.updateUser(null);
      await _settle();
      expect(events.query, isEmpty);
      expect(events.category, isNull);
      expect(events.viewedEvents, isEmpty);
      events.updateUser('b');
      await _settle();
      expect(events.viewedEvents, isEmpty);
      events.markViewed('festival');

      // A se reconnecte : ses événements consultés sont conservés.
      events.updateUser('a');
      await _settle();
      expect(events.viewedEvents.map((event) => event.id), ['concert']);
    },
  );

  test(
    'favoris : copies rafraîchies par chaque catalogue du serveur',
    () async {
      final db = _FakeLocalDb()
        ..favoritesByUser['a'] = {'concert': _event('concert')};
      final favorites = FavoritesProvider(db)..updateUser('a');
      await _settle();
      expect(favorites.favorites.single.minPrice, 35);

      // Catalogue lu dans le cache (pas de date de synchronisation) : ignoré.
      favorites.updateCatalog([_event('concert', price: 40)], null);
      await _settle();
      expect(favorites.favorites.single.minPrice, 35);

      // Synchronisation : nouveau prix, concert complet.
      favorites.updateCatalog([
        _event('concert', price: 50, sold: 100),
        _event('autre'),
      ], DateTime(2030, 1, 2));
      await _settle();
      expect(favorites.favorites.single.minPrice, 50);
      expect(favorites.favorites.single.isSoldOut, isTrue);
      expect(db.favoritesByUser['a']!['concert']!.minPrice, 50);
      expect(favorites.isFavorite('autre'), isFalse);
    },
  );

  test(
    'billets : note hors ligne, copie SQLite et purge à la déconnexion',
    () async {
      final repository = _FakeBookings()..local = [_booking('b1')];
      final tickets = TicketsProvider(repository)..updateUser('a');
      await _settle();
      expect(tickets.fromCache, isTrue);

      // Cache local de Firestore (hors ligne) : toujours « sur ce téléphone »,
      // et rien n'est recopié dans SQLite.
      repository.snapshots.add((bookings: [_booking('b1')], fromCache: true));
      await _settle();
      expect(tickets.fromCache, isTrue);
      expect(repository.saved, isEmpty);

      // Réponse du serveur : affichée et recopiée.
      repository.snapshots.add((
        bookings: [_booking('b1'), _booking('b2')],
        fromCache: false,
      ));
      await _settle();
      expect(tickets.fromCache, isFalse);
      expect(tickets.all, hasLength(2));
      expect(repository.saved.single, hasLength(2));

      // Déconnexion : billets retirés de l'écran et du téléphone.
      tickets.updateUser(null);
      await _settle();
      expect(tickets.all, isEmpty);
      expect(repository.cleared, ['a']);
      await repository.snapshots.close();
    },
  );
}
