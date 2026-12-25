import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/dates.dart';
import '../core/utils/localized_text.dart';
import 'booking.dart';

enum TransactionStatus {
  pending,
  succeeded,
  failed,
  refunded,
  refundPending;

  static TransactionStatus fromId(String? id) => switch (id) {
    'succeeded' => TransactionStatus.succeeded,
    'failed' => TransactionStatus.failed,
    'refunded' => TransactionStatus.refunded,
    'refund_pending' => TransactionStatus.refundPending,
    _ => TransactionStatus.pending,
  };
}

/// Trace d'un paiement, écrite par les Cloud Functions dans la collection
/// `transactions` (réussi, échoué ou remboursé).
class PaymentTransaction {
  const PaymentTransaction({
    required this.id,
    required this.userId,
    required this.bookingId,
    required this.gateway,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.chargedAmount,
    this.chargedCurrency,
    this.providerRef,
    this.failureReason,
    this.eventTitle = const {},
  });

  final String id;
  final String userId;
  final String bookingId;
  final PaymentGateway gateway;
  final double amount;
  final String currency;
  final double? chargedAmount;
  final String? chargedCurrency;
  final TransactionStatus status;
  final String? providerRef;
  final String? failureReason;

  /// Titre de l'événement dans chaque langue (`{fr, en, ar}`).
  final Map<String, String> eventTitle;
  final DateTime createdAt;

  String titleIn(String languageCode) =>
      LocalizedText.resolve(eventTitle, languageCode);

  factory PaymentTransaction.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => PaymentTransaction.fromMap(doc.id, doc.data() ?? const {});

  factory PaymentTransaction.fromMap(String id, Map<String, dynamic> map) {
    return PaymentTransaction(
      id: id,
      userId: map['userId'] as String? ?? '',
      bookingId: map['bookingId'] as String? ?? '',
      gateway: PaymentGateway.fromId(map['gateway'] as String?),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'TND',
      chargedAmount: (map['chargedAmount'] as num?)?.toDouble(),
      chargedCurrency: map['chargedCurrency'] as String?,
      status: TransactionStatus.fromId(map['status'] as String?),
      providerRef: map['providerRef'] as String?,
      failureReason: map['failureReason'] as String?,
      eventTitle: _title(map),
      createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  /// `eventTitles` (toutes les langues) ; les transactions plus anciennes
  /// n'ont que `eventTitle`, dans la langue utilisée au moment du paiement.
  static Map<String, String> _title(Map<String, dynamic> map) {
    final titles = LocalizedText.fromDynamic(map['eventTitles']);
    return titles.isNotEmpty
        ? titles
        : LocalizedText.fromDynamic(map['eventTitle']);
  }
}
