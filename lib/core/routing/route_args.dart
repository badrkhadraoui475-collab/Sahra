import '../../models/booking.dart';
import '../../models/checkout_session.dart';
import '../../models/event.dart';

/// Arguments typés passés entre écrans via `Navigator.pushNamed(…, arguments:)`.

class EventDetailsArgs {
  const EventDetailsArgs({required this.event, required this.heroTag});

  final Event event;

  /// Tag unique de l'image partagée (Hero) : une même affiche peut
  /// apparaître dans plusieurs listes d'un même écran.
  final String heroTag;
}

class ArtistArgs {
  const ArtistArgs({required this.name});

  final String name;
}

class BookingArgs {
  const BookingArgs({required this.event});

  final Event event;
}

class CheckoutArgs {
  const CheckoutArgs({
    required this.event,
    required this.tier,
    required this.quantity,
    required this.attendee,
  });

  final Event event;
  final TicketTier tier;
  final int quantity;
  final Attendee attendee;

  double get total => tier.price * quantity;
}

class KonnectPaymentArgs {
  const KonnectPaymentArgs({required this.session});

  final CheckoutSession session;
}

class BookingConfirmationArgs {
  const BookingConfirmationArgs({required this.bookingId});

  final String bookingId;
}

class TicketDetailsArgs {
  const TicketDetailsArgs({
    required this.bookingId,
    this.booking,
    this.heroTag,
  });

  final String bookingId;

  /// Billet déjà chargé (depuis la liste) ; absent quand on arrive depuis
  /// une notification.
  final Booking? booking;
  final String? heroTag;
}

class EventFormArgs {
  const EventFormArgs({this.event});

  /// Événement à modifier ; `null` pour une création.
  final Event? event;
}
