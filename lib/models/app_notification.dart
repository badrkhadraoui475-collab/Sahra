import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/dates.dart';

/// Notification reçue, archivée par les Cloud Functions dans
/// `users/{uid}/notifications` au moment de l'envoi du push.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    required this.createdAt,
    this.bookingId,
    this.eventId,
  });

  static const typeBookingConfirmed = 'booking_confirmed';
  static const typeBookingCancelled = 'booking_cancelled';
  static const typeEventReminder = 'event_reminder';
  static const typeTest = 'test';

  final String id;
  final String title;
  final String body;
  final String type;
  final String? bookingId;
  final String? eventId;
  final bool read;
  final DateTime createdAt;

  factory AppNotification.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? const {};
    return AppNotification(
      id: doc.id,
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      type: map['type'] as String? ?? typeTest,
      bookingId: map['bookingId'] as String?,
      eventId: map['eventId'] as String?,
      read: map['read'] as bool? ?? false,
      createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }
}
