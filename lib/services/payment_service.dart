import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import '../core/config/app_config.dart';
import '../models/booking.dart';
import '../models/checkout_session.dart';
import 'api_client.dart';

/// Parcours de paiement en mode test :
/// 1. `POST /bookings/checkout` : l'API crée la réservation « pending », la
///    transaction, et le PaymentIntent Stripe ou le paiement Konnect ;
/// 2. paiement dans la PaymentSheet Stripe ou la page Konnect (WebView) ;
/// 3. `POST /bookings/{id}/confirm` : l'API vérifie le paiement auprès de la
///    passerelle puis confirme la réservation (le montant n'est jamais
///    calculé ni validé par l'application).
///
/// Un paiement dont l'issue n'est pas connue reste à vérifier : aucun autre
/// n'est lancé pour le même événement, ni par l'application
/// ([unverifiedFor]), ni par le serveur (`/checkout` revérifie les
/// réservations en cours, même si l'application a été fermée entre-temps).
class PaymentService {
  PaymentService(this._api);

  final ApiClient _api;

  String? _uid;
  final _unverified = <String, CheckoutSession>{};

  /// Compte connecté : les paiements à vérifier sont propres à chacun.
  void updateUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _unverified.clear();
  }

  /// Paiement à vérifier pour cet événement. Gardé ici et non par l'écran :
  /// quitter puis rouvrir le récapitulatif ne doit pas proposer de payer une
  /// seconde fois.
  CheckoutSession? unverifiedFor(String eventId) => _unverified[eventId];

  /// [session] est à vérifier, ou `null` quand l'issue est connue.
  void setUnverified(String eventId, CheckoutSession? session) {
    if (session == null) {
      _unverified.remove(eventId);
    } else {
      _unverified[eventId] = session;
    }
  }

  static Future<void> initStripe() async {
    if (!AppConfig.stripeConfigured) return;
    Stripe.publishableKey = AppConfig.stripePublishableKey;
    await Stripe.instance.applySettings();
  }

  /// Paiement précédent pour le même événement, abouti ou encore en cours :
  /// le serveur refuse d'en créer un autre (409 `booking_already_paid` ou
  /// `booking_payment_pending`) et renvoie sa réservation dans
  /// [ApiException.data].
  Future<CheckoutSession> startCheckout({
    required String eventId,
    required String tierId,
    required int quantity,
    required Attendee attendee,
    required PaymentGateway gateway,
  }) async {
    final json = await _api.post('/bookings/checkout', {
      'eventId': eventId,
      'tierId': tierId,
      'quantity': quantity,
      'attendee': attendee.toMap(),
      'gateway': gateway.name,
    });
    return CheckoutSession.fromJson(json);
  }

  /// Ouvre la PaymentSheet. Renvoie `false` si l'utilisateur la ferme.
  Future<bool> payWithStripe(
    CheckoutSession session, {
    required Brightness brightness,
  }) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: session.clientSecret,
          merchantDisplayName: AppConfig.appName,
          style: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return true;
    } on StripeException catch (error) {
      if (error.error.code == FailureCode.Canceled) return false;
      rethrow;
    }
  }

  /// Demande au serveur de vérifier le paiement et de confirmer la réservation.
  /// Idempotent côté serveur : on peut le rappeler sans risque.
  Future<BookingStatus> confirm(String bookingId) async {
    final json = await _api.post('/bookings/$bookingId/confirm');
    return BookingStatus.fromId(json['status'] as String?);
  }

  /// Délais entre deux appels de [confirmWithRetry].
  static const confirmRetryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  /// Au-delà, plus de nouvel essai automatique : une réponse aussi lente
  /// (délai dépassé, passerelle injoignable) se revérifie à la demande.
  static const confirmRetryBudget = Duration(seconds: 20);

  /// Erreur de `/confirm` qui vaut la peine d'être redemandée tout de suite :
  /// coupure réseau, erreur serveur passagère, ou paiement pas encore
  /// finalisé (Konnect peut mettre quelques secondes).
  static bool shouldRetryConfirm(ApiException error) =>
      error.serverCode == 'payment_not_completed' ||
      error.type == ApiErrorType.network ||
      error.type == ApiErrorType.server;

  /// Réponse définitive du serveur sur la réservation (complet, réservation
  /// close, introuvable…). Toute autre erreur (réseau, délai, passerelle
  /// injoignable) laisse l'issue inconnue : le paiement a peut-être abouti,
  /// il faut le revérifier et surtout ne pas payer une seconde fois.
  static bool isConclusive(ApiException error) =>
      error.type == ApiErrorType.conflict ||
      error.serverCode == 'booking_not_found' ||
      error.serverCode == 'forbidden';

  /// [confirm] après un paiement, avec de nouveaux essais espacés (voir
  /// [shouldRetryConfirm]). Relance la dernière erreur s'ils échouent tous.
  Future<BookingStatus> confirmWithRetry(String bookingId) async {
    final elapsed = Stopwatch()..start();
    for (var attempt = 0; ; attempt++) {
      try {
        return await confirm(bookingId);
      } on ApiException catch (error) {
        if (attempt >= confirmRetryDelays.length ||
            elapsed.elapsed > confirmRetryBudget ||
            !shouldRetryConfirm(error)) {
          rethrow;
        }
        await Future<void>.delayed(confirmRetryDelays[attempt]);
      }
    }
  }

  /// Libère une réservation non payée (paiement annulé ou échoué). Le serveur
  /// revérifie d'abord le paiement : renvoie le statut final (`confirmed` si
  /// le paiement a finalement abouti, `pending` s'il est encore en cours ou
  /// si la page Konnect peut encore être payée), ou `null` sans réponse claire
  /// (réseau, passerelle injoignable) ; la tâche planifiée tranchera alors,
  /// après vérification.
  Future<BookingStatus?> abandon(
    String bookingId, {
    required String reason,
  }) async {
    try {
      final json = await _api.post('/bookings/$bookingId/abandon', {
        'reason': reason,
      });
      return BookingStatus.fromId(json['status'] as String?);
    } on ApiException {
      return null;
    }
  }

  Future<void> cancelBooking(String bookingId) =>
      _api.post('/bookings/$bookingId/cancel');

  /// Push de test envoyé par la Cloud Function `testPush` après
  /// [delaySeconds] secondes, pour vérifier la réception en arrière-plan
  /// (une demande toutes les 30 s au plus, sinon erreur 429).
  /// Renvoie le nombre d'appareils atteints : 0 si aucun n'est enregistré.
  Future<int> sendTestNotification({int delaySeconds = 5}) async {
    final json = await _api.post(AppConfig.testPushUrl, {
      'delaySeconds': delaySeconds,
    });
    return (json['sent'] as num?)?.toInt() ?? 0;
  }
}
