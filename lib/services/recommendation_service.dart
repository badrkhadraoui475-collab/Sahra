import 'dart:math' as math;

import '../models/event.dart';

/// Recommandations « Pour vous » calculées sur l'appareil (filtrage par
/// contenu, une technique classique d'apprentissage automatique).
///
/// 1. Chaque événement devient un vecteur de caractéristiques pondérées
///    (catégorie, ville, gamme de prix, week-end, mots-clés).
/// 2. Le profil de l'utilisateur est la somme des vecteurs des événements
///    réservés (poids 3), mis en favori (poids 2) et consultés (poids 1).
/// 3. Les événements à venir sont classés par similarité cosinus avec ce
///    profil. Aucune donnée ne quitte le téléphone et cela marche hors ligne.
class RecommendationService {
  const RecommendationService();

  static const _minimumScore = 0.15;

  static Map<String, double> featuresOf(Event event) {
    final features = <String, double>{
      'category:${event.category.name}': 1.0,
      // Une même ville, même saisie en arabe ou sans accent.
      'city:${event.cityIn('fr').toLowerCase()}': 0.6,
      'price:${_priceBand(event.minPrice)}': 0.4,
    };
    if (event.isWeekend) features['weekend'] = 0.3;
    for (final tag in event.tags) {
      features['tag:${tag.toLowerCase()}'] = 0.5;
    }
    return features;
  }

  static String _priceBand(double price) {
    if (price < 30) return 'low';
    if (price < 80) return 'mid';
    return 'high';
  }

  static double cosineSimilarity(Map<String, double> a, Map<String, double> b) {
    if (a.isEmpty || b.isEmpty) return 0;
    var dot = 0.0;
    for (final entry in a.entries) {
      dot += entry.value * (b[entry.key] ?? 0);
    }
    double norm(Map<String, double> vector) =>
        math.sqrt(vector.values.fold(0.0, (sum, v) => sum + v * v));
    final denominator = norm(a) * norm(b);
    return denominator == 0 ? 0 : dot / denominator;
  }

  /// Profil de goûts : somme pondérée des vecteurs des événements aimés.
  static Map<String, double> buildProfile({
    required Iterable<Event> booked,
    required Iterable<Event> liked,
    required Iterable<Event> viewed,
  }) {
    final profile = <String, double>{};
    void add(Event event, double weight) {
      featuresOf(event).forEach((key, value) {
        profile[key] = (profile[key] ?? 0) + value * weight;
      });
    }

    for (final event in booked) {
      add(event, 3);
    }
    for (final event in liked) {
      add(event, 2);
    }
    for (final event in viewed) {
      add(event, 1);
    }
    return profile;
  }

  /// Catégories préférées, de la plus forte à la plus faible.
  static List<String> topCategories(
    Map<String, double> profile, {
    int take = 3,
  }) {
    final categories =
        profile.entries
            .where((entry) => entry.key.startsWith('category:'))
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    return categories
        .take(take)
        .map((entry) => entry.key.substring('category:'.length))
        .toList();
  }

  List<Event> recommend({
    required List<Event> catalog,
    required List<Event> booked,
    required List<Event> liked,
    List<Event> viewed = const [],
    int limit = 6,
    DateTime? now,
  }) {
    final profile = buildProfile(booked: booked, liked: liked, viewed: viewed);
    if (profile.isEmpty) return const [];

    final reference = now ?? DateTime.now();
    final excluded = {
      ...booked.map((event) => event.id),
      ...liked.map((event) => event.id),
    };
    final scored = <(Event, double)>[];
    for (final event in catalog) {
      if (excluded.contains(event.id)) continue;
      if (event.startDate.isBefore(reference) || event.isSoldOut) continue;
      final soon = event.startDate.difference(reference).inDays <= 14;
      final score =
          cosineSimilarity(profile, featuresOf(event)) + (soon ? 0.05 : 0);
      if (score >= _minimumScore) scored.add((event, score));
    }
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(limit).map((entry) => entry.$1).toList();
  }
}
