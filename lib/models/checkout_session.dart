import 'booking.dart';

/// Réponse de `POST /bookings/checkout` : la réservation « pending » et de
/// quoi lancer le paiement chez la passerelle choisie.
class CheckoutSession {
  const CheckoutSession({
    required this.bookingId,
    required this.gateway,
    required this.amount,
    required this.currency,
    this.transactionId,
    this.chargedAmount,
    this.chargedCurrency,
    this.clientSecret,
    this.payUrl,
    this.paymentRef,
  });

  final String bookingId;
  final String? transactionId;
  final PaymentGateway gateway;

  /// Montant de la commande en dinars.
  final double amount;
  final String currency;

  /// Montant réellement débité (Stripe débite en euros en mode test).
  final double? chargedAmount;
  final String? chargedCurrency;

  /// Stripe : secret du PaymentIntent pour la PaymentSheet.
  final String? clientSecret;

  /// Konnect : page de paiement à ouvrir dans la WebView.
  final String? payUrl;
  final String? paymentRef;

  factory CheckoutSession.fromJson(Map<String, dynamic> json) {
    return CheckoutSession(
      bookingId: json['bookingId'] as String,
      transactionId: json['transactionId'] as String?,
      gateway: PaymentGateway.fromId(json['gateway'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      currency: json['currency'] as String? ?? 'TND',
      chargedAmount: (json['chargedAmount'] as num?)?.toDouble(),
      chargedCurrency: json['chargedCurrency'] as String?,
      clientSecret: json['clientSecret'] as String?,
      payUrl: json['payUrl'] as String?,
      paymentRef: json['paymentRef'] as String?,
    );
  }
}
