import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/routing/navigator_key.dart';
import 'firebase_options.dart';
import 'services/ad_service.dart';
import 'services/local_db.dart';
import 'services/notification_service.dart';
import 'services/payment_service.dart';

/// Réception d'un push quand l'application est en arrière-plan ou fermée.
/// Exécuté dans un isolat séparé : Firebase doit y être initialisé.
/// Les messages avec un bloc `notification` sont affichés par le système ;
/// l'appui est traité au retour dans l'application (NotificationService).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('Push reçu en arrière-plan : ${message.messageId}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Avant tout autre appel à la messagerie : l'appui qui a ouvert
  // l'application ne doit pas être perdu.
  final notifications = NotificationService(navigatorKey: rootNavigatorKey)
    ..listenToTaps();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  if (AppConfig.useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator(AppConfig.emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(
      AppConfig.emulatorHost,
      8080,
    );
  }

  await initializeDateFormatting();
  // « 25 », pas « ٢٥ », dans les sélecteurs de date de Material aussi (voir
  // Formatters).
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  final prefs = await SharedPreferences.getInstance();
  final localDb = LocalDb();
  await localDb.open();

  await notifications.initLocalNotifications();

  try {
    await PaymentService.initStripe();
  } catch (error) {
    debugPrint('Stripe non initialisé : $error');
  }

  final ads = AdService();
  unawaited(ads.init());

  runApp(
    SahraApp(
      prefs: prefs,
      localDb: localDb,
      notifications: notifications,
      ads: ads,
    ),
  );
}
