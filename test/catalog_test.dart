// Firestore interdit (@sealed) d'implémenter ses classes hors du paquet ; ce
// test en écrit des versions réduites, sans réseau ni Firebase.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sahra/core/theme/app_theme.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/providers/auth_provider.dart';
import 'package:sahra/providers/events_provider.dart';
import 'package:sahra/screens/admin/admin_events_screen.dart';
import 'package:sahra/services/demo_data.dart';
import 'package:sahra/services/events_repository.dart';
import 'package:sahra/services/local_db.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Collection `events` en mémoire ; garde ce que les lots écrivent.
class _FakeFirestore implements FirebaseFirestore {
  _FakeFirestore(this.docs);

  final Map<String, Map<String, dynamic>> docs;
  final created = <String, Map<String, dynamic>>{};
  final updated = <String, Map<String, dynamic>>{};
  int commits = 0;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _FakeCollection(this);

  @override
  WriteBatch batch() => _FakeBatch(this);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCollection implements CollectionReference<Map<String, dynamic>> {
  const _FakeCollection(this._db);

  final _FakeFirestore _db;

  @override
  Query<Map<String, dynamic>> orderBy(
    Object field, {
    bool descending = false,
  }) => this;

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([
    GetOptions? options,
  ]) async => _FakeSnapshot([
    for (final entry in _db.docs.entries) _FakeDoc(entry.key, entry.value),
  ]);

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeRef(path!);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSnapshot implements QuerySnapshot<Map<String, dynamic>> {
  _FakeSnapshot(this.docs);

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDoc implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _FakeDoc(this.id, this._data);

  @override
  final String id;
  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRef implements DocumentReference<Map<String, dynamic>> {
  const _FakeRef(this.id);

  @override
  final String id;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBatch implements WriteBatch {
  _FakeBatch(this._db);

  final _FakeFirestore _db;

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _db.created[document.id] = data as Map<String, dynamic>;

  @override
  void update<T>(DocumentReference<T> document, T data) =>
      _db.updated[document.id] = data as Map<String, dynamic>;

  @override
  Future<void> commit() async => _db.commits++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocalDb implements LocalDb {
  List<Event> saved = const [];

  @override
  Future<void> replaceEvents(List<Event> events) async => saved = events;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepository implements EventsRepository {
  final imports = <List<Event>>[];

  @override
  Future<EventsResult> fetchAll() async => EventsResult(
    events: [Event.fromMap('derby', _document(DateTime(2020)))],
    fromCache: false,
    syncedAt: DateTime(2030),
  );

  @override
  Future<int> importAll(List<Event> events) async {
    imports.add(events);
    return 13;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAdmin extends ChangeNotifier implements AuthProvider {
  @override
  bool get isAdmin => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Document tel qu'il est enregistré dans Firestore.
Map<String, dynamic> _document(
  Object? startDate, {
  Object? price = 15.0,
  int sold = 0,
}) => {
  'title': {'fr': 'Derby'},
  'category': 'sport',
  'startDate': startDate is DateTime
      ? Timestamp.fromDate(startDate)
      : startDate,
  'tickets': {
    'standard': {'price': price, 'capacity': 2000, 'sold': sold},
  },
};

void main() {
  final past = DateTime.now().subtract(const Duration(hours: 1));
  final future = DateTime.now().add(const Duration(days: 9));

  // Le fichier de démo lu par un test ne sert pas au suivant : `testWidgets`
  // attendrait sans fin ce résultat venu d'une autre zone.
  tearDown(rootBundle.clear);

  test('Event : champs saisis à la main en « string »', () {
    final event = Event.fromMap('manuel', {
      'title': 'Concert',
      'category': 'concert',
      'venue': 1001,
      'latitude': '36,8',
      'longitude': 'est',
      'featured': 'true',
      'tags': 'jazz, plein air,',
      'tickets': {
        'standard': {'price': '40,5', 'capacity': '2 000', 'sold': null},
      },
    });
    expect(event.minPrice, 40.5);
    expect(event.available, 2000);
    expect(event.venue, '1001');
    expect(event.latitude, 36.8);
    expect(event.hasLocation, isFalse);
    expect(event.featured, isTrue);
    expect(event.tags, ['jazz', 'plein air']);
    // Un prix illisible n'est jamais affiché comme « 0 DT ».
    for (final price in ['gratuit', '', true, double.nan]) {
      expect(
        () => Event.fromMap('x', _document(future, price: price)),
        throwsFormatException,
      );
    }
  });

  test(
    'catalogue : un document illisible est ignoré, pas les autres',
    () async {
      final local = _FakeLocalDb();
      final repository = EventsRepository(
        localDb: local,
        firestore: _FakeFirestore({
          'derby': _document(future),
          'illisible': _document(future, price: 'quarante'),
          'jazz': _document(future, price: '40'),
        }),
      );
      final result = await repository.fetchAll();
      expect(result.fromCache, isFalse);
      expect(result.events.map((event) => event.id), ['derby', 'jazz']);
      expect(local.saved, result.events);
    },
  );

  test("import de démo : rien n'est écrasé", () async {
    final demo = [
      for (final id in ['passe', 'a-venir', 'absent', 'sans-date'])
        Event.fromMap(id, _document(future, sold: 1640)),
    ];
    final firestore = _FakeFirestore({
      'passe': _document(past, sold: 1670),
      'a-venir': _document(future, sold: 1700),
      'sans-date': _document('bientôt'),
      'cree-par-un-organisateur': _document(past),
    });
    final repository = EventsRepository(
      localDb: _FakeLocalDb(),
      firestore: firestore,
    );
    expect(await repository.importAll(demo), 3);
    expect(firestore.commits, 1);
    // Créé en entier, avec les places déjà vendues du fichier de démo.
    expect(firestore.created.keys, ['absent']);
    expect(firestore.created['absent']!['tickets'], {
      'standard': {'price': 15.0, 'capacity': 2000, 'sold': 1640},
    });
    // Passé : seule la date change, jamais les compteurs `sold`.
    expect(firestore.updated.keys, ['passe', 'sans-date']);
    for (final data in firestore.updated.values) {
      expect(data.keys, unorderedEquals(['startDate', 'updatedAt']));
      expect((data['startDate'] as Timestamp).toDate(), demo.first.startDate);
    }

    // Tout est déjà à venir : aucune écriture.
    final upToDate = _FakeFirestore({
      for (final event in demo) event.id: event.toFirestore(),
    });
    expect(
      await EventsRepository(
        localDb: _FakeLocalDb(),
        firestore: upToDate,
      ).importAll(demo),
      0,
    );
    expect(upToDate.commits, 0);
  });

  test('dates de démo : jour et heure de Tunis (UTC+1)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // 23 h 30 UTC le 25 décembre : déjà le 26 à Tunis.
    final events = await DemoData.load(now: DateTime.utc(2026, 12, 25, 23, 30));
    DateTime startOf(String id) =>
        events.firstWhere((event) => event.id == id).startDate.toUtc();
    expect(events, hasLength(15));
    // J+2 à 21 h, puis J+13 à 9 h 30, au mois suivant.
    expect(startOf('hommage-fairuz'), DateTime.utc(2026, 12, 28, 20));
    expect(startOf('journee-ia-startups'), DateTime.utc(2027, 1, 8, 8, 30));
  });

  test("résultat de l'import dans les trois langues", () {
    String done(String language, int count) =>
        lookupAppLocalizations(Locale(language)).adminImportDone(count);
    expect(done('fr', 1), '1 événement de démo créé ou reprogrammé.');
    expect(done('fr', 13), '13 événements de démo créés ou reprogrammés.');
    expect(done('en', 1), '1 demo event created or rescheduled.');
    expect(done('en', 13), '13 demo events created or rescheduled.');
    expect(done('ar', 2), contains('فعاليتين'));
    expect(done('ar', 5), contains('5 فعاليات'));
    expect(done('ar', 13), contains('13 فعالية'));
    for (final language in ['fr', 'en', 'ar']) {
      expect(done(language, 0), isNot(contains('0')));
    }
  });

  testWidgets("import de démo : confirmation avant d'écrire", (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = _FakeRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(create: (_) => _FakeAdmin()),
          Provider<EventsRepository>.value(value: repository),
          ChangeNotifierProvider(
            create: (_) => EventsProvider(repository: repository, prefs: prefs),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(extensions: const [SahraColors.light]),
          home: const AdminEventsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Le bouton reste accessible quand le catalogue n'est pas vide.
    expect(find.text('Derby'), findsOneWidget);
    final button = find.byTooltip('Importer les événements de démo');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.textContaining('places vendues sont conservées'), findsOne);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(repository.imports, isEmpty);

    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Importer'));
    await tester.pumpAndSettle();
    expect(repository.imports.single, hasLength(15));
    expect(find.text('13 événements de démo créés ou reprogrammés.'), findsOne);
  });
}
