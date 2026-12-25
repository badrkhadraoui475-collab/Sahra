import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/core/config/tunisia.dart';
import 'package:sahra/core/l10n_helpers.dart';
import 'package:sahra/core/utils/search.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/providers/events_provider.dart';
import 'package:sahra/services/demo_data.dart';
import 'package:sahra/services/events_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DemoRepository implements EventsRepository {
  @override
  Future<EventsResult> fetchAll() async => EventsResult(
    events: await DemoData.load(),
    fromCache: false,
    syncedAt: DateTime(2030),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _arabic = RegExp(r'^[\u0600-\u06FF ]+$');
final _ascii = RegExp(r'^[A-Za-z ]+$');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late EventsProvider provider;

  /// Événements de démo trouvés, comme dans l'écran Explorer.
  Set<String> search(String query) {
    provider.setQuery(query);
    return {for (final event in provider.filtered) event.id};
  }

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    provider = EventsProvider(
      repository: _DemoRepository(),
      prefs: await SharedPreferences.getInstance(),
    );
    while (provider.loading) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(provider.upcoming, hasLength(15));
  });
  tearDownAll(rootBundle.clear);

  Set<String> category(EventCategory category) => {
    for (final event in provider.all)
      if (event.category == category) event.id,
  };

  Set<String> city(String city) => {
    for (final event in provider.all)
      if (event.city == city) event.id,
  };

  test('recherche : catégories dans les trois langues', () {
    final concerts = category(EventCategory.concert);
    expect(concerts, hasLength(4));
    for (final query in ['concert', 'Concerts', 'حفلة', 'حفلات', 'الحفلات']) {
      expect(search(query), concerts, reason: query);
    }
    // Le libellé de chaque filtre trouve au moins les événements du filtre.
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final value in EventCategory.values) {
        final label = l10n.category(value);
        expect(search(label), containsAll(category(value)), reason: label);
      }
    }
  });

  test('recherche : villes en arabe, sans accents ou autrement écrites', () {
    expect(city('Tunis'), hasLength(4));
    for (final (query, name) in [
      ('تونس', 'Tunis'),
      ('TUNIS', 'Tunis'),
      ('سوسة', 'Sousse'),
      ('جربه', 'Djerba'),
      ('rades', 'Radès'),
      ('رادس', 'Radès'),
      ('sidi bou said', 'Sidi Bou Saïd'),
      ('سيدي بو سعيد', 'Sidi Bou Saïd'),
    ]) {
      expect(search(query), city(name), reason: query);
    }
  });

  test('recherche : accents, hamza, voyelles brèves et mots séparés', () {
    for (final (query, expected) in [
      ('ام كلثوم', 'hommage-oum-kalthoum'),
      ('أُمُّ كُلْثُوم', 'hommage-oum-kalthoum'),
      ('kalthoum oum', 'hommage-oum-kalthoum'),
      ('concert à Tunis', 'hommage-oum-kalthoum'),
      ('concert, tunis', 'hommage-oum-kalthoum'),
      ('حفلة في تونس', 'hommage-oum-kalthoum'),
      // « é » en deux caractères, comme le tapent certains claviers.
      ('e\u0301lectro', 'carthage-electro'),
      ('STAND-UP', 'standup-sfax'),
      ('théâtre de l’opéra', 'malade-imaginaire'),
      ('٣٠٠٠ سنة', 'carthage-3000-ans'),
    ]) {
      expect(search(query), {expected}, reason: query);
    }
    expect(search('theatre'), contains('standup-sfax'));
    expect(search('opérette'), isEmpty);
    expect(search('concert radès'), isEmpty);
    expect(search('   '), hasLength(15));
  });

  test('villes : les 24 gouvernorats et la démo sont traduits', () {
    expect(tunisianGovernorates, hasLength(24));
    for (final city in {
      ...tunisianGovernorates,
      for (final event in provider.all) event.city,
    }) {
      final arabic = cityName(city, 'ar');
      final english = cityName(city, 'en');
      expect(cityName(city, 'fr'), city);
      expect(arabic, matches(_arabic), reason: city);
      expect(english, matches(_ascii), reason: city);
      // Retrouvée depuis n'importe quelle langue, sans tenir compte des
      // accents : l'organisateur saisit la ville librement.
      for (final name in [arabic, english, city.toUpperCase(), ' $city ']) {
        expect(cityName(name, 'fr'), city, reason: name);
      }
    }
    expect(cityName('Paris', 'ar'), 'Paris');
    expect(cityName('', 'ar'), '');
  });

  test('normalizeSearch : lettres, chiffres et marques invisibles', () {
    expect(normalizeSearch(' L’Œuvre d’été : « Ça » ! '), 'l oeuvre d ete ca');
    expect(normalizeSearch('مُؤَسَّسَةُ الإِنشاء'), 'موسسه الانشا');
    expect(normalizeSearch('ڨابس ٢٠٢٦'), 'قابس 2026');
    expect(normalizeSearch('\u2068Balti\u2069 مـهـرجان'), 'balti مهرجان');
  });
}
