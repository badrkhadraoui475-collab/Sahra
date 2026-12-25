import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/services/recommendation_service.dart';

Event _event(
  String id,
  EventCategory category,
  String city,
  double price, {
  int daysAhead = 5,
  List<String> tags = const [],
  int sold = 0,
}) {
  return Event(
    id: id,
    title: {'fr': id},
    description: const {'fr': ''},
    category: category,
    city: city,
    venue: 'Salle',
    startDate: DateTime(2030, 1, 1).add(Duration(days: daysAhead)),
    imageUrl: '',
    tags: tags,
    tickets: {
      'standard': TicketTier(
        id: 'standard',
        price: price,
        capacity: 100,
        sold: sold,
      ),
    },
  );
}

void main() {
  const service = RecommendationService();
  final now = DateTime(2030, 1, 1);

  test('similarité cosinus : identique = 1, sans point commun = 0', () {
    expect(RecommendationService.cosineSimilarity({'a': 1}, {'a': 1}), 1);
    expect(RecommendationService.cosineSimilarity({'a': 1}, {'b': 1}), 0);
    expect(RecommendationService.cosineSimilarity({}, {'b': 1}), 0);
  });

  test('aucune recommandation sans historique', () {
    final catalog = [_event('a', EventCategory.concert, 'Tunis', 40)];
    expect(
      service.recommend(catalog: catalog, booked: [], liked: [], now: now),
      isEmpty,
    );
  });

  test('privilégie la catégorie et la ville des événements aimés', () {
    final liked = [_event('liked', EventCategory.concert, 'Tunis', 40)];
    final catalog = [
      _event('concert-tunis', EventCategory.concert, 'Tunis', 45),
      _event('sport-sfax', EventCategory.sport, 'Sfax', 15),
      _event('concert-sousse', EventCategory.concert, 'Sousse', 45),
      ...liked,
    ];
    final result = service.recommend(
      catalog: catalog,
      booked: [],
      liked: liked,
      now: now,
    );
    expect(result.first.id, 'concert-tunis');
    expect(result.map((e) => e.id), isNot(contains('liked')));
    expect(result.map((e) => e.id), isNot(contains('sport-sfax')));
  });

  test('ville saisie autrement : même préférence', () {
    for (final city in ['Radès', 'RADES', 'رادس']) {
      final event = _event('derby', EventCategory.sport, city, 15);
      expect(
        RecommendationService.featuresOf(event),
        containsPair('city:radès', 0.6),
        reason: city,
      );
    }
  });

  test('exclut les événements complets ou passés', () {
    final liked = [_event('liked', EventCategory.theatre, 'Tunis', 30)];
    final catalog = [
      _event('complet', EventCategory.theatre, 'Tunis', 30, sold: 100),
      _event('passe', EventCategory.theatre, 'Tunis', 30, daysAhead: -3),
      _event('ok', EventCategory.theatre, 'Tunis', 30),
    ];
    final ids = service
        .recommend(catalog: catalog, booked: [], liked: liked, now: now)
        .map((e) => e.id);
    expect(ids, ['ok']);
  });

  test('catégories préférées triées par poids', () {
    final profile = RecommendationService.buildProfile(
      booked: [_event('b', EventCategory.sport, 'Radès', 15)],
      liked: [_event('l', EventCategory.concert, 'Tunis', 40)],
      viewed: const [],
    );
    expect(RecommendationService.topCategories(profile), ['sport', 'concert']);
  });
}
