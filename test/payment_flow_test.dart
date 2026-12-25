import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/core/config/app_config.dart';
import 'package:sahra/core/utils/error_messages.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/services/ad_service.dart';
import 'package:sahra/services/api_client.dart';
import 'package:sahra/services/payment_service.dart';

/// Codes d'erreur renvoyés par l'API (functions/src) et leur statut HTTP.
const _serverCodes = {
  'sold_out': (409, ApiErrorType.conflict),
  'sold_out_refunded': (409, ApiErrorType.conflict),
  'sold_out_refund_pending': (409, ApiErrorType.conflict),
  'booking_closed_refunded': (409, ApiErrorType.conflict),
  'booking_closed_refund_pending': (409, ApiErrorType.conflict),
  'booking_not_pending': (409, ApiErrorType.conflict),
  'booking_not_confirmed': (409, ApiErrorType.conflict),
  'booking_already_paid': (409, ApiErrorType.conflict),
  'booking_payment_pending': (409, ApiErrorType.conflict),
  'payment_not_completed': (409, ApiErrorType.conflict),
  'cancel_too_late': (409, ApiErrorType.conflict),
  'event_past': (409, ApiErrorType.conflict),
  'gateway_unavailable': (502, ApiErrorType.server),
  'gateway_error': (502, ApiErrorType.server),
  'stripe_not_configured': (503, ApiErrorType.server),
  'konnect_not_configured': (503, ApiErrorType.server),
  'invalid_event': (422, ApiErrorType.badRequest),
  'invalid_tier': (400, ApiErrorType.badRequest),
  'invalid_request': (400, ApiErrorType.badRequest),
  'event_not_found': (404, ApiErrorType.notFound),
  'forbidden': (403, ApiErrorType.forbidden),
  'too_many_requests': (429, ApiErrorType.unknown),
};

ApiException _api(String code, {String message = 'failed'}) {
  final (status, type) = _serverCodes[code]!;
  return ApiException(
    type,
    statusCode: status,
    serverCode: code,
    message: message,
  );
}

void main() {
  test("codes serveur : message traduit, jamais le texte de l'API", () {
    for (final language in const ['fr', 'en', 'ar']) {
      final l10n = lookupAppLocalizations(Locale(language));
      for (final code in _serverCodes.keys) {
        final message = describeError(l10n, _api(code));
        expect(message, isNot('failed'), reason: '$language/$code');
        expect(message, isNot(code), reason: '$language/$code');
        expect(message, isNot(l10n.errorGeneric), reason: '$language/$code');
      }
      // Code inconnu : message générique, pas le message du serveur.
      expect(
        describeError(
          l10n,
          const ApiException(
            ApiErrorType.badRequest,
            statusCode: 400,
            serverCode: 'nouveau_code',
            message: 'Champ invalide : attendee.phone',
          ),
        ),
        l10n.errorGeneric,
      );
    }
  });

  test('clé Stripe de test intégrée : `flutter run` seul suffit', () {
    expect(AppConfig.stripeConfigured, isTrue);
  });

  test('codes serveur : messages exacts du parcours de paiement', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    expect(
      describeError(l10n, _api('konnect_not_configured')),
      l10n.checkoutGatewayNotConfigured,
    );
    expect(
      describeError(l10n, _api('booking_not_pending')),
      l10n.checkoutBookingClosed,
    );
    // Passerelle injoignable : le paiement a peut-être abouti.
    expect(
      describeError(l10n, _api('gateway_unavailable')),
      l10n.checkoutVerificationUnavailable,
    );
    expect(
      describeError(l10n, _api('booking_closed_refund_pending')),
      l10n.checkoutBookingClosedRefundPending,
    );
    // Réseau : plus de message « service de paiement » hors du paiement.
    const offline = ApiException(ApiErrorType.network);
    expect(describeError(l10n, offline), l10n.errorNetwork);
    // API de paiement absente (404 sans code) : on le dit.
    const missing = ApiException(ApiErrorType.notFound, statusCode: 404);
    expect(describePaymentError(l10n, missing), l10n.errorPaymentService);
    expect(
      describeNotificationError(l10n, missing),
      l10n.errorNotificationService,
    );
    expect(describeError(l10n, missing), l10n.errorNotFound);
  });

  test("réponse d'erreur : champs typés, le reste est conservé", () {
    ApiException read(Object? body) {
      final request = RequestOptions(path: '/bookings/checkout');
      return ApiException.fromDio(
        DioException.badResponse(
          statusCode: 409,
          requestOptions: request,
          response: Response(
            requestOptions: request,
            statusCode: 409,
            data: body,
          ),
        ),
      );
    }

    final pending = read({
      'error': 'booking_payment_pending',
      'message': 'Un paiement précédent est en cours.',
      'bookingId': 'b1',
    });
    expect(pending.type, ApiErrorType.conflict);
    expect(pending.serverCode, 'booking_payment_pending');
    expect(pending.data['bookingId'], 'b1');

    // Corps qui ne vient pas de notre API : pas d'erreur de type.
    for (final body in [
      {
        'error': {'code': 409, 'message': 'x'},
        'message': 1,
      },
      '<html></html>',
      null,
    ]) {
      final error = read(body);
      expect(error.type, ApiErrorType.conflict);
      expect(error.serverCode, isNull);
      expect(error.message, isNull);
    }
  });

  test('confirmation après paiement : nouvel essai ou issue inconnue', () {
    const timeout = ApiException(ApiErrorType.timeout);
    const offline = ApiException(ApiErrorType.network);
    final unavailable = _api('gateway_unavailable');
    final notCompleted = _api('payment_not_completed');
    final soldOut = _api('sold_out_refunded');

    expect(PaymentService.shouldRetryConfirm(offline), isTrue);
    expect(PaymentService.shouldRetryConfirm(unavailable), isTrue);
    expect(PaymentService.shouldRetryConfirm(notCompleted), isTrue);
    // Un délai dépassé a déjà duré 45 s : nouvel essai à la demande.
    expect(PaymentService.shouldRetryConfirm(timeout), isFalse);
    expect(PaymentService.shouldRetryConfirm(soldOut), isFalse);

    // Sans réponse définitive, le paiement reste à revérifier.
    expect(PaymentService.isConclusive(timeout), isFalse);
    expect(PaymentService.isConclusive(offline), isFalse);
    expect(PaymentService.isConclusive(unavailable), isFalse);
    expect(PaymentService.isConclusive(soldOut), isTrue);
    expect(PaymentService.isConclusive(_api('forbidden')), isTrue);
  });

  test('interstitielle automatique : 3 fiches, au plus toutes les 2 min', () {
    final now = DateTime(2026, 11, 25, 20);
    bool due(int views, Duration? since) => AdService.shouldShowAutomatic(
      views: views,
      lastShownAt: since == null ? null : now.subtract(since),
      now: now,
    );
    expect(due(2, null), isFalse);
    expect(due(3, null), isTrue);
    expect(due(3, const Duration(seconds: 90)), isFalse);
    expect(due(5, const Duration(minutes: 2)), isTrue);
  });
}
