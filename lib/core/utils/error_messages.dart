import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../l10n/app_localizations.dart';
import '../../services/api_client.dart';
import '../config/app_config.dart';

/// Traduit n'importe quelle erreur technique en message clair pour
/// l'utilisateur.
String describeError(AppLocalizations l10n, Object error) {
  if (error is FirebaseAuthException) return _authMessage(l10n, error.code);
  if (error is GoogleSignInException) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled ||
      GoogleSignInExceptionCode.interrupted => l10n.authErrorGoogleCancelled,
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        l10n.authErrorGoogleConfig,
      _ => l10n.errorGeneric,
    };
  }
  if (error is ApiException) return _apiMessage(l10n, error);
  if (error is DioException) {
    return _apiMessage(l10n, ApiException.fromDio(error));
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'unavailable' || 'network-request-failed' => l10n.errorNetwork,
      'permission-denied' || 'unauthenticated' => l10n.errorUnauthorized,
      'not-found' => l10n.errorNotFound,
      'deadline-exceeded' => l10n.errorTimeout,
      _ => l10n.errorGeneric,
    };
  }
  if (error is TimeoutException) return l10n.errorTimeout;
  if (error is SocketException) return l10n.errorNetwork;
  if (error is PlatformException && error.code == 'network_error') {
    return l10n.errorNetwork;
  }
  return l10n.errorGeneric;
}

String _authMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' ||
    'invalid-login-credentials' => l10n.authErrorInvalidCredentials,
    'invalid-email' => l10n.validationEmailInvalid,
    'user-disabled' => l10n.authErrorUserDisabled,
    'too-many-requests' => l10n.authErrorTooManyRequests,
    'email-already-in-use' => l10n.authErrorEmailInUse,
    'weak-password' => l10n.authErrorWeakPassword,
    'operation-not-allowed' => l10n.authErrorOperationNotAllowed,
    'account-exists-with-different-credential' => l10n.authErrorAccountExists,
    'network-request-failed' => l10n.errorNetwork,
    _ => l10n.errorGeneric,
  };
}

/// Cloud Functions absentes (404 sans code : pas encore déployées) ou
/// émulateur injoignable. Le message doit le dire, au lieu d'« Élément
/// introuvable » ou d'un simple problème de réseau.
bool _functionsMissing(Object error) =>
    error is ApiException &&
    error.serverCode == null &&
    (error.type == ApiErrorType.notFound ||
        (error.type == ApiErrorType.network && AppConfig.useEmulators));

/// Comme [describeError], pour les appels à l'API de paiement.
String describePaymentError(AppLocalizations l10n, Object error) =>
    _functionsMissing(error)
    ? l10n.errorPaymentService
    : describeError(l10n, error);

/// Comme [describeError], pour la notification de test (`testPush`).
String describeNotificationError(AppLocalizations l10n, Object error) =>
    _functionsMissing(error)
    ? l10n.errorNotificationService
    : describeError(l10n, error);

/// Comme [describeError], pour l'assistant.
String describeAssistantError(AppLocalizations l10n, Object error) =>
    _functionsMissing(error)
    ? l10n.assistantErrorNotEnabled
    : describeError(l10n, error);

String _apiMessage(AppLocalizations l10n, ApiException error) {
  switch (error.serverCode) {
    // Complet avant le paiement (checkout) : rien n'a été débité.
    case 'sold_out':
      return l10n.checkoutSoldOutNoCharge;
    // Complet après le paiement : remboursé (Stripe) ou à rembourser.
    case 'sold_out_refunded':
      return l10n.checkoutSoldOut;
    case 'sold_out_refund_pending':
      return l10n.checkoutSoldOutRefundPending;
    // Paiement arrivé après la clôture de la réservation (abandon,
    // expiration, annulation) : il est rendu.
    case 'booking_closed_refunded':
      return l10n.checkoutBookingClosedRefunded;
    case 'booking_closed_refund_pending':
      return l10n.checkoutBookingClosedRefundPending;
    // Réservation déjà close, sans paiement ou déjà remboursée.
    case 'booking_not_pending':
      return l10n.checkoutBookingClosed;
    case 'payment_not_completed':
      return l10n.checkoutNotCompleted;
    // Paiement précédent pour le même événement : pas de second débit.
    case 'booking_already_paid':
      return l10n.checkoutAlreadyPaid;
    case 'booking_payment_pending':
      return l10n.checkoutPreviousPending;
    // Passerelle injoignable pendant la vérification : le paiement a
    // peut-être abouti, ce n'est pas un échec.
    case 'gateway_unavailable':
      return l10n.checkoutVerificationUnavailable;
    case 'event_past':
      return l10n.checkoutEventPast;
    case 'invalid_event':
    case 'event_not_found':
      return l10n.checkoutEventUnavailable;
    case 'invalid_tier':
    case 'invalid_request':
      return l10n.checkoutInvalidOrder;
    case 'cancel_too_late':
      return l10n.ticketCancelTooLate;
    case 'booking_not_confirmed':
      return l10n.ticketCancelUnavailable;
    case 'forbidden':
      return l10n.errorForbidden;
    case 'too_many_requests':
      return l10n.authErrorTooManyRequests;
    case 'assistant_not_configured':
      return l10n.assistantErrorNotEnabled;
    case 'assistant_quota':
      return l10n.assistantErrorQuota;
    case 'assistant_unavailable':
    case 'assistant_blocked':
      return l10n.assistantError;
    // Clé de la passerelle absente du serveur : l'autre fonctionne peut-être.
    case 'stripe_not_configured':
    case 'konnect_not_configured':
      return l10n.checkoutGatewayNotConfigured;
    case 'gateway_error':
      return l10n.checkoutFailed;
  }
  // Jamais le texte du serveur (code technique, statut ou message de
  // développeur en français) : uniquement des messages traduits.
  return switch (error.type) {
    ApiErrorType.network => l10n.errorNetwork,
    ApiErrorType.timeout => l10n.errorTimeout,
    ApiErrorType.unauthorized => l10n.errorUnauthorized,
    ApiErrorType.notFound => l10n.errorNotFound,
    ApiErrorType.server => l10n.errorServer,
    _ => l10n.errorGeneric,
  };
}
