import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/config/tunisia.dart';
import '../core/utils/dates.dart';
import '../core/utils/localized_text.dart';
import '../core/utils/search.dart';

enum EventCategory {
  concert('concerts musique music حفلة حفلات موسيقى'),
  festival('festivals مهرجانات'),
  theatre('théâtre theater مسرحية مسرحيات'),
  sport('sports matchs رياضة مباراة مباريات'),
  conference('conférences talks محاضرة محاضرات ندوة ندوات'),
  comedy('humour humor comédie comedy كوميديا فكاهة');

  const EventCategory(this.searchTerms);

  /// Noms de la catégorie dans les trois langues, pour la recherche. Un
  /// pluriel qui contient le singulier suffit.
  final String searchTerms;

  static EventCategory fromId(String? id) => EventCategory.values.firstWhere(
    (category) => category.name == id,
    orElse: () => EventCategory.concert,
  );
}

/// Une catégorie de billets (standard, VIP) avec sa jauge.
class TicketTier {
  const TicketTier({
    required this.id,
    required this.price,
    required this.capacity,
    this.sold = 0,
  });

  static const standard = 'standard';
  static const vip = 'vip';

  final String id;
  final double price;
  final int capacity;
  final int sold;

  int get available => math.max(0, capacity - sold);
  bool get isSoldOut => available == 0;
  double get fillRatio =>
      capacity == 0 ? 1 : (sold / capacity).clamp(0, 1).toDouble();

  factory TicketTier.fromMap(String id, Map<String, dynamic> map) {
    // Champ absent : 0. Champ illisible : tout le document est refusé, plutôt
    // que d'afficher un prix ou un nombre de places faux.
    num read(String field) {
      if (map[field] == null) return 0;
      return _number(map[field]) ??
          (throw FormatException('tickets.$id.$field : ${map[field]}'));
    }

    return TicketTier(
      id: id,
      price: read('price').toDouble(),
      capacity: read('capacity').toInt(),
      sold: read('sold').toInt(),
    );
  }

  Map<String, dynamic> toMap() => {
    'price': price,
    'capacity': capacity,
    'sold': sold,
  };

  TicketTier copyWith({double? price, int? capacity, int? sold}) => TicketTier(
    id: id,
    price: price ?? this.price,
    capacity: capacity ?? this.capacity,
    sold: sold ?? this.sold,
  );
}

class Event {
  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.city,
    required this.venue,
    required this.startDate,
    required this.imageUrl,
    required this.tickets,
    this.latitude,
    this.longitude,
    this.artist,
    this.organizer = 'Sahra',
    this.featured = false,
    this.tags = const [],
  });

  final String id;
  final Map<String, String> title;
  final Map<String, String> description;
  final EventCategory category;
  final String city;
  final String venue;
  final double? latitude;
  final double? longitude;
  final DateTime startDate;
  final String imageUrl;
  final String? artist;
  final String organizer;
  final Map<String, TicketTier> tickets;
  final bool featured;
  final List<String> tags;

  String titleIn(String languageCode) =>
      LocalizedText.resolve(title, languageCode);
  String descriptionIn(String languageCode) =>
      LocalizedText.resolve(description, languageCode);
  String cityIn(String languageCode) => cityName(city, languageCode);

  /// Début à l'heure de Tunis : la seule à afficher (voir [toTunisTime]).
  DateTime get startInTunis => toTunisTime(startDate);

  /// Catégories de billets triées par prix croissant.
  List<TicketTier> get tiers =>
      tickets.values.toList()..sort((a, b) => a.price.compareTo(b.price));

  double get minPrice => tickets.isEmpty
      ? 0
      : tickets.values.map((tier) => tier.price).reduce(math.min);
  int get capacity => tickets.values.fold(0, (total, t) => total + t.capacity);
  int get sold => tickets.values.fold(0, (total, t) => total + t.sold);
  int get available =>
      tickets.values.fold(0, (total, t) => total + t.available);
  bool get isSoldOut => available == 0;
  bool get isPast => startDate.isBefore(DateTime.now());
  bool get hasLocation => latitude != null && longitude != null;

  /// Vendredi soir, samedi ou dimanche.
  bool get isWeekend {
    final start = startInTunis;
    return start.weekday == DateTime.saturday ||
        start.weekday == DateTime.sunday ||
        (start.weekday == DateTime.friday && start.hour >= 18);
  }

  /// Texte parcouru par la recherche ([matchesSearch]), toutes langues
  /// confondues.
  String get searchIndex => normalizeSearch(
    [
      ...title.values,
      category.searchTerms,
      for (final code in LocalizedText.supported) cityIn(code),
      venue,
      artist ?? '',
      organizer,
      ...tags,
    ].join(' '),
  );

  factory Event.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Event.fromMap(doc.id, doc.data() ?? const {});

  factory Event.fromMap(String id, Map<String, dynamic> map) {
    final rawTickets = map['tickets'];
    final artist = _text(map['artist'])?.trim();
    return Event(
      id: id,
      title: LocalizedText.fromDynamic(map['title']),
      description: LocalizedText.fromDynamic(map['description']),
      category: EventCategory.fromId(_text(map['category'])),
      city: _text(map['city']) ?? '',
      venue: _text(map['venue']) ?? '',
      latitude: _number(map['latitude'])?.toDouble(),
      longitude: _number(map['longitude'])?.toDouble(),
      startDate: parseDate(map['startDate']) ?? DateTime.now(),
      imageUrl: _text(map['imageUrl']) ?? '',
      artist: (artist == null || artist.isEmpty) ? null : artist,
      organizer: _text(map['organizer']) ?? 'Sahra',
      tickets: {
        if (rawTickets is Map)
          for (final entry in rawTickets.cast<String, dynamic>().entries)
            if (entry.value is Map)
              entry.key: TicketTier.fromMap(
                entry.key,
                (entry.value as Map).cast<String, dynamic>(),
              ),
      },
      featured: _flag(map['featured']),
      tags: _tags(map['tags']),
    );
  }

  Map<String, dynamic> _fields() => {
    'title': title,
    'description': description,
    'category': category.name,
    'city': city,
    'venue': venue,
    'latitude': latitude,
    'longitude': longitude,
    'imageUrl': imageUrl,
    'artist': artist,
    'organizer': organizer,
    'tickets': {
      for (final entry in tickets.entries) entry.key: entry.value.toMap(),
    },
    'featured': featured,
    'tags': tags,
  };

  /// Données écrites dans Firestore.
  Map<String, dynamic> toFirestore() => {
    ..._fields(),
    'startDate': Timestamp.fromDate(startDate),
  };

  /// Données écrites dans le cache SQLite (JSON).
  Map<String, dynamic> toJson() => {
    ..._fields(),
    'id': id,
    'startDate': startDate.millisecondsSinceEpoch,
  };

  factory Event.fromJson(Map<String, dynamic> json) =>
      Event.fromMap(json['id'] as String, json);

  Event copyWith({
    String? id,
    Map<String, String>? title,
    Map<String, String>? description,
    EventCategory? category,
    String? city,
    String? venue,
    double? latitude,
    double? longitude,
    DateTime? startDate,
    String? imageUrl,
    String? artist,
    String? organizer,
    Map<String, TicketTier>? tickets,
    bool? featured,
    List<String>? tags,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      city: city ?? this.city,
      venue: venue ?? this.venue,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      startDate: startDate ?? this.startDate,
      imageUrl: imageUrl ?? this.imageUrl,
      artist: artist ?? this.artist,
      organizer: organizer ?? this.organizer,
      tickets: tickets ?? this.tickets,
      featured: featured ?? this.featured,
      tags: tags ?? this.tags,
    );
  }
}

// Lecture tolérante : dans un document saisi à la main (console Firestore,
// script), un nombre, un booléen ou une liste est souvent de type « string ».

String? _text(Object? value) => switch (value) {
  String() => value,
  num() || bool() => '$value',
  _ => null,
};

/// « 40 » et « 40,5 » sont acceptés ; `null` si la valeur est absente ou
/// illisible.
num? _number(Object? value) {
  final number = switch (value) {
    num() => value,
    String() => num.tryParse(
      value.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'),
    ),
    _ => null,
  };
  return number != null && number.isFinite ? number : null;
}

bool _flag(Object? value) =>
    value == true || (value is String && value.trim().toLowerCase() == 'true');

/// Liste de textes, ou un seul texte avec des virgules.
List<String> _tags(Object? value) => switch (value) {
  List() => value.whereType<String>().toList(),
  String() => [
    for (final tag in value.split(','))
      if (tag.trim().isNotEmpty) tag.trim(),
  ],
  _ => const [],
};
