import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/config/tunisia.dart';
import '../core/utils/dates.dart';
import '../core/utils/localized_text.dart';

enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  failed,
  expired;

  static BookingStatus fromId(String? id) => BookingStatus.values.firstWhere(
    (status) => status.name == id,
    orElse: () => BookingStatus.pending,
  );
}

enum PaymentGateway {
  stripe,
  konnect;

  String get label => this == PaymentGateway.stripe ? 'Stripe' : 'Konnect';

  static PaymentGateway fromId(String? id) =>
      id == 'konnect' ? PaymentGateway.konnect : PaymentGateway.stripe;
}

/// Personne au nom de laquelle les billets sont émis.
class Attendee {
  const Attendee({
    required this.name,
    required this.email,
    required this.phone,
  });

  final String name;
  final String email;
  final String phone;

  factory Attendee.fromMap(Map<String, dynamic>? map) => Attendee(
    name: map?['name'] as String? ?? '',
    email: map?['email'] as String? ?? '',
    phone: map?['phone'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
  };
}

/// Réservation : créée « pending » par l'API, confirmée côté serveur après
/// vérification du paiement auprès de Stripe ou Konnect.
class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.eventId,
    required this.eventTitle,
    required this.eventImage,
    required this.eventDate,
    required this.venue,
    required this.city,
    required this.tierId,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.currency,
    required this.attendee,
    required this.status,
    required this.gateway,
    required this.createdAt,
    this.transactionId,
    this.confirmedAt,
    this.failureReason,
  });

  final String id;
  final String userId;
  final String eventId;
  final Map<String, String> eventTitle;
  final String eventImage;
  final DateTime eventDate;
  final String venue;
  final String city;
  final String tierId;
  final int quantity;
  final double unitPrice;
  final double total;
  final String currency;
  final Attendee attendee;
  final BookingStatus status;
  final PaymentGateway gateway;
  final DateTime createdAt;
  final String? transactionId;
  final DateTime? confirmedAt;
  final String? failureReason;

  /// Référence courte affichée à l'utilisateur et lue au contrôle.
  String get reference =>
      (id.length > 8 ? id.substring(0, 8) : id).toUpperCase();

  /// Contenu du QR code présenté à l'entrée.
  String get qrPayload => 'SAHRA:$id';

  String titleIn(String languageCode) =>
      LocalizedText.resolve(eventTitle, languageCode);
  String cityIn(String languageCode) => cityName(city, languageCode);

  /// Date à l'heure de Tunis : la seule à afficher (voir [toTunisTime]).
  DateTime get eventDateInTunis => toTunisTime(eventDate);

  /// Un événement reste « à venir » jusqu'à six heures après son début.
  bool get _eventNotOver =>
      eventDate.isAfter(DateTime.now().subtract(const Duration(hours: 6)));

  bool get isUpcoming =>
      (status == BookingStatus.confirmed || status == BookingStatus.pending) &&
      _eventNotOver;
  bool get isPast => status == BookingStatus.confirmed && !_eventNotOver;
  bool get isInactive =>
      status == BookingStatus.cancelled ||
      status == BookingStatus.failed ||
      status == BookingStatus.expired;

  /// Annulation possible jusqu'à 24 h avant l'événement (règle aussi
  /// vérifiée par l'API).
  bool get canCancel =>
      status == BookingStatus.confirmed &&
      eventDate.difference(DateTime.now()) > const Duration(hours: 24);

  factory Booking.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Booking.fromMap(doc.id, doc.data() ?? const {});

  factory Booking.fromMap(String id, Map<String, dynamic> map) {
    return Booking(
      id: id,
      userId: map['userId'] as String? ?? '',
      eventId: map['eventId'] as String? ?? '',
      eventTitle: LocalizedText.fromDynamic(map['eventTitle']),
      eventImage: map['eventImage'] as String? ?? '',
      eventDate: parseDate(map['eventDate']) ?? DateTime.now(),
      venue: map['venue'] as String? ?? '',
      city: map['city'] as String? ?? '',
      tierId: map['tierId'] as String? ?? 'standard',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'TND',
      attendee: Attendee.fromMap(
        (map['attendee'] as Map?)?.cast<String, dynamic>(),
      ),
      status: BookingStatus.fromId(map['status'] as String?),
      gateway: PaymentGateway.fromId(map['gateway'] as String?),
      createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
      transactionId: map['transactionId'] as String?,
      confirmedAt: parseDate(map['confirmedAt']),
      failureReason: map['failureReason'] as String?,
    );
  }

  /// Sérialisation pour le cache hors ligne (SQLite).
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'eventId': eventId,
    'eventTitle': eventTitle,
    'eventImage': eventImage,
    'eventDate': eventDate.millisecondsSinceEpoch,
    'venue': venue,
    'city': city,
    'tierId': tierId,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'total': total,
    'currency': currency,
    'attendee': attendee.toMap(),
    'status': status.name,
    'gateway': gateway.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'transactionId': transactionId,
    'confirmedAt': dateToMillis(confirmedAt),
    'failureReason': failureReason,
  };

  factory Booking.fromJson(Map<String, dynamic> json) =>
      Booking.fromMap(json['id'] as String, json);
}
