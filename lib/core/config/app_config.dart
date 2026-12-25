import 'dart:io';

import '../../firebase_options.dart';

/// Configuration de l'application.
///
/// `flutter run` suffit. Une valeur propre à un poste (autre compte Stripe,
/// autre serveur) se donne au lancement :
/// `flutter run --dart-define-from-file=config/dev.json`
/// (voir `config/dev.example.json`). Aucune clé secrète n'est stockée ici :
/// les clés Stripe `sk_test_…`, Konnect et Gemini restent dans les Cloud
/// Functions.
abstract final class AppConfig {
  static const appName = 'Sahra';
  static const version = '1.0.0';

  /// Région des Cloud Functions (même région que la base Firestore).
  static const functionsRegion = 'europe-west1';

  static const _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');
  static const _testPushUrlOverride = String.fromEnvironment('TEST_PUSH_URL');
  static const _assistantUrlOverride = String.fromEnvironment('ASSISTANT_URL');

  /// `--dart-define=USE_EMULATORS=true` : Auth, Firestore et Functions en
  /// local (`firebase emulators:start`), sans plan Blaze.
  static const useEmulators = bool.fromEnvironment('USE_EMULATORS');
  static const _emulatorHostOverride = String.fromEnvironment('EMULATOR_HOST');

  /// L'émulateur Android joint la machine hôte via 10.0.2.2.
  static String get emulatorHost => _emulatorHostOverride.isNotEmpty
      ? _emulatorHostOverride
      : (Platform.isAndroid ? '10.0.2.2' : 'localhost');

  /// Clé publiable Stripe (mode test uniquement, `pk_test_…`). Elle est
  /// publique par nature, contrairement à la clé `sk_test_…` : la garder ici
  /// permet de payer quelle que soit la façon de lancer l'application (bouton
  /// de l'IDE, `flutter run` seul…).
  static const stripePublishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue:
        'pk_test_51QKQqD06ZLu3ue22PiIraUyZfqnFePXuH3cYWNvxTwejnvDjizf7yLOFyV2xn2xmLNBJSK8LNEQwd3IRRpDNuzZA007wpryBAz',
  );

  static String get projectId =>
      DefaultFirebaseOptions.currentPlatform.projectId;

  /// URL de base de notre API REST (Cloud Function `api`).
  static String get apiBaseUrl => _functionUrl('api', _apiBaseUrlOverride);

  /// URL de la Cloud Function `testPush` (notification de test), séparée de
  /// l'API de paiement : son attente n'occupe jamais la fonction `api`.
  static String get testPushUrl =>
      _functionUrl('testPush', _testPushUrlOverride);

  /// URL de la Cloud Function `assistant`, qui interroge Gemini avec la clé
  /// gardée sur le serveur.
  static String get assistantUrl =>
      _functionUrl('assistant', _assistantUrlOverride);

  static String _functionUrl(String name, String override) {
    if (override.isNotEmpty) return override;
    if (useEmulators) {
      return 'http://$emulatorHost:5001/$projectId/$functionsRegion/$name';
    }
    return 'https://$functionsRegion-$projectId.cloudfunctions.net/$name';
  }

  /// Chemin du webhook Konnect, intercepté dans la WebView de paiement.
  static const konnectReturnPath = '/payments/konnect/webhook';

  /// Seules les clés de test sont acceptées : le projet ne doit jamais
  /// encaisser de vrais paiements.
  static bool get stripeConfigured =>
      stripePublishableKey.startsWith('pk_test_');

  static const currency = 'TND';
  static const maxTicketsPerOrder = 10;

  /// Stripe ne gère pas le dinar : en mode test, le serveur débite l'équivalent
  /// en euros (taux `EUR_TO_TND` des Cloud Functions). Cette valeur sert
  /// uniquement à afficher une estimation avant le paiement.
  static const displayTndPerEur = 3.4;

  /// Open-Meteo fournit 16 jours de prévisions.
  static const forecastHorizonDays = 16;
}
