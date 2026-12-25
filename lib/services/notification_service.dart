import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/routing/route_args.dart';
import '../core/routing/routes.dart';
import '../l10n/app_localizations.dart';
import '../providers/locale_provider.dart';

/// Notifications push (Firebase Cloud Messaging).
///
/// - Premier plan : `onMessage` ; sur Android la notification est affichée
///   avec flutter_local_notifications (FCM ne l'affiche pas seul), sur iOS
///   le système l'affiche grâce à `setForegroundNotificationPresentationOptions`.
/// - Arrière-plan / application fermée : affichage par le système, handler
///   `firebaseMessagingBackgroundHandler` dans `main.dart`.
/// - Appui : `onMessageOpenedApp`, `getInitialMessage` ou la réponse de la
///   notification locale ouvrent le billet concerné (`data.bookingId`).
class NotificationService {
  NotificationService({
    required this.navigatorKey,
    FirebaseMessaging? messaging,
  }) : _messaging = messaging ?? FirebaseMessaging.instance;

  final GlobalKey<NavigatorState> navigatorKey;
  final FirebaseMessaging _messaging;
  final _local = FlutterLocalNotificationsPlugin();

  static const _androidIcon = 'ic_stat_sahra';

  /// Langue du canal Android, `null` tant qu'il n'a pas été créé.
  Locale? _channelLocale;

  bool _messagingStarted = false;
  bool _shellReady = false;
  bool _tokenToDelete = false;
  Map<String, dynamic>? _pendingTap;
  final _foregroundController = StreamController<RemoteMessage>.broadcast();

  /// Messages reçus pendant que l'application est ouverte.
  Stream<RemoteMessage> get foregroundMessages => _foregroundController.stream;

  /// Canal Android des réservations. L'identifiant est aussi celui du serveur
  /// et d'AndroidManifest.xml, il ne change pas ; le nom et la description,
  /// visibles dans les réglages du téléphone, suivent la langue.
  static AndroidNotificationChannel channelFor(Locale locale) {
    final l10n = lookupAppLocalizations(locale);
    return AndroidNotificationChannel(
      'sahra_bookings',
      l10n.notificationChannelName,
      description: l10n.notificationChannelDescription,
      importance: Importance.high,
    );
  }

  /// Crée le canal dès que la langue affichée est connue, puis le renomme si
  /// elle change : Android garde les réglages de l'utilisateur. Sans effet
  /// sur iOS.
  Future<void> updateChannel(Locale locale) async {
    if (locale == _channelLocale) return;
    _channelLocale = locale;
    try {
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channelFor(locale));
    } catch (error) {
      debugPrint('Canal de notification non créé : $error');
    }
  }

  /// Appelé dans `main()` : appui sur une notification locale.
  Future<void> initLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings(_androidIcon),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _local.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) =>
          _onTap(_decode(response.payload)),
    );

    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _onTap(_decode(launch!.notificationResponse?.payload));
    }
  }

  /// Appelé dans `main()` dès que Firebase est prêt : appui sur une
  /// notification push. L'événement n'est émis qu'une fois ; arrivé pendant le
  /// démarrage ou l'écran de connexion, il est gardé jusqu'à [markShellReady].
  void listenToTaps() => FirebaseMessaging.onMessageOpenedApp.listen(
    (message) => _onTap(message.data),
  );

  /// Appelé après la connexion : premier plan et message initial, puis
  /// permission. Ne dépend ni du réseau ni du profil Firestore.
  Future<void> startMessaging() async {
    if (_messagingStarted) return;
    _messagingStarted = true;

    // Écouteur d'abord : la boîte de dialogue de permission ne retarde pas
    // l'ouverture du billet touché dans une notification.
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Application lancée par un appui alors qu'elle était fermée. Attente
    // bornée : avec le cycle de vie UIScene, le plugin iOS peut ne jamais
    // répondre, et la permission ne serait alors jamais demandée.
    final initial = await _messaging.getInitialMessage().timeout(
      const Duration(seconds: 3),
      onTimeout: () => null,
    );
    if (initial != null) _onTap(initial.data);

    // Android 13+ : firebase_messaging demande déjà POST_NOTIFICATIONS, la
    // permission dont dépendent aussi les notifications locales du premier
    // plan. Une seconde demande à la suite ferait d'un seul refus un refus
    // définitif (Android 11+).
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> getToken() async {
    // Jeton du compte précédent non invalidé (déconnexion hors ligne) : il
    // est encore enregistré dans son profil, on en demande un nouveau.
    if (_tokenToDelete) await deleteToken();
    try {
      if (Platform.isIOS) {
        // Sans jeton APNs (simulateur sans clé APNs), pas de jeton FCM.
        final apns = await _messaging.getAPNSToken();
        if (apns == null) return null;
      }
      // firebase_messaging 17 propose aussi register()/onRegistered (FID) ;
      // on garde le jeton FCM classique, accepté par l'Admin SDK des
      // Cloud Functions (messaging().sendEachForMulticast).
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } catch (error) {
      debugPrint('Jeton FCM indisponible : $error');
      return null;
    }
  }

  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  /// Invalide le jeton de l'appareil (passe par le réseau) : délai borné pour
  /// que la déconnexion aboutisse hors ligne.
  Future<void> deleteToken() async {
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken().timeout(const Duration(seconds: 3));
      _tokenToDelete = false;
    } catch (_) {
      // Pas de réseau (ou rien à supprimer) : nouvel essai avant le jeton
      // du prochain compte connecté (getToken).
      _tokenToDelete = true;
    }
  }

  void _onForegroundMessage(RemoteMessage message) {
    _foregroundController.add(message);
    final notification = message.notification;
    if (notification == null || !Platform.isAndroid) return;
    final channel = channelFor(_channelLocale ?? LocaleProvider.fallback);
    _local.show(
      id: (message.messageId ?? '${DateTime.now()}').hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: _androidIcon,
          color: const Color(0xFF1F4FA3),
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// La coquille principale est affichée : on peut naviguer. Un appui reçu
  /// pendant l'écran de démarrage ou de connexion est rejoué ici.
  void markShellReady() {
    _shellReady = true;
    final pending = _pendingTap;
    if (pending == null) return;
    _pendingTap = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _route(pending));
  }

  void markShellGone() => _shellReady = false;

  /// Fin de session : retire les notifications affichées (locales et FCM,
  /// même centre de notifications sur Android et iOS) et oublie un appui en
  /// attente, pour qu'un autre compte ne rouvre pas les billets de celui-ci.
  Future<void> clearSession() async {
    _pendingTap = null;
    _shellReady = false;
    try {
      await _local.cancelAll();
    } catch (error) {
      debugPrint('Notifications non effacées : $error');
    }
  }

  void _onTap(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) return;
    if (_shellReady && navigatorKey.currentState != null) {
      _route(data);
    } else {
      _pendingTap = data;
    }
  }

  void _route(Map<String, dynamic> data) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      _pendingTap = data;
      return;
    }
    final bookingId = data['bookingId'] as String?;
    if (bookingId != null && bookingId.isNotEmpty) {
      navigator.pushNamed(
        Routes.ticketDetails,
        arguments: TicketDetailsArgs(bookingId: bookingId),
      );
    } else {
      navigator.pushNamed(Routes.notifications);
    }
  }

  Map<String, dynamic>? _decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      return (jsonDecode(payload) as Map).cast<String, dynamic>();
    } catch (_) {
      return null;
    }
  }
}
