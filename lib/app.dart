import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/routing/app_router.dart';
import 'core/routing/navigator_key.dart';
import 'core/routing/routes.dart';
import 'core/routing/shell_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/snackbars.dart';
import 'l10n/app_localizations.dart';
import 'providers/assistant_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/connectivity_provider.dart';
import 'providers/events_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/notifications_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/tickets_provider.dart';
import 'services/ad_service.dart';
import 'services/ai_service.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/booking_repository.dart';
import 'services/deezer_api.dart';
import 'services/events_repository.dart';
import 'services/local_db.dart';
import 'services/notification_service.dart';
import 'services/payment_service.dart';
import 'services/user_repository.dart';
import 'services/weather_api.dart';

/// Racine de l'application : injection des services et des providers.
class SahraApp extends StatelessWidget {
  const SahraApp({
    super.key,
    required this.prefs,
    required this.localDb,
    required this.notifications,
    required this.ads,
  });

  final SharedPreferences prefs;
  final LocalDb localDb;
  final NotificationService notifications;
  final AdService ads;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services (sans état observable).
        Provider<SharedPreferences>.value(value: prefs),
        Provider<LocalDb>.value(value: localDb),
        Provider<NotificationService>.value(value: notifications),
        Provider<AdService>.value(value: ads),
        Provider<ApiClient>(create: (_) => ApiClient()),
        Provider<EventsRepository>(
          create: (_) => EventsRepository(localDb: localDb),
        ),
        Provider<BookingRepository>(
          create: (_) => BookingRepository(localDb: localDb),
        ),
        Provider<WeatherApi>(create: (_) => WeatherApi()),
        Provider<DeezerApi>(create: (_) => DeezerApi()),
        Provider<AiService>(
          create: (context) => AiService(context.read<ApiClient>()),
        ),

        // État de l'application (ChangeNotifier).
        ChangeNotifierProvider(create: (_) => ShellController()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        ChangeNotifierProvider(create: (_) => LocaleProvider(prefs)),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: AuthService(),
            users: UserRepository(),
            notifications: notifications,
          ),
        ),
        // Paiements à vérifier propres au compte connecté.
        ProxyProvider<AuthProvider, PaymentService>(
          create: (context) => PaymentService(context.read<ApiClient>()),
          update: (_, auth, payments) => payments!..updateUser(auth.uid),
        ),
        // Catalogue commun ; recherche, filtre et événements consultés
        // propres au compte connecté.
        ChangeNotifierProxyProvider<AuthProvider, EventsProvider>(
          create: (context) => EventsProvider(
            repository: context.read<EventsRepository>(),
            prefs: prefs,
          ),
          update: (_, auth, events) => events!..updateUser(auth.uid),
        ),
        // Données liées à l'utilisateur connecté. Les copies locales des
        // favoris suivent chaque catalogue lu sur le serveur.
        ChangeNotifierProxyProvider2<
          AuthProvider,
          EventsProvider,
          FavoritesProvider
        >(
          create: (_) => FavoritesProvider(localDb),
          update: (_, auth, events, favorites) => favorites!
            ..updateUser(auth.uid)
            ..updateCatalog(
              events.all,
              events.fromCache ? null : events.syncedAt,
            ),
        ),
        ChangeNotifierProxyProvider<AuthProvider, TicketsProvider>(
          create: (context) =>
              TicketsProvider(context.read<BookingRepository>()),
          update: (_, auth, tickets) => tickets!..updateUser(auth.uid),
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationsProvider>(
          create: (_) => NotificationsProvider(),
          update: (_, auth, inbox) => inbox!..updateUser(auth.uid),
        ),
        ChangeNotifierProvider(
          create: (context) => AssistantProvider(context.read<AiService>()),
        ),
      ],
      child: const _SahraMaterialApp(),
    );
  }
}

/// Langue affichée : choix de l'utilisateur, sinon première langue du
/// téléphone prise en charge (toute sa liste, pas seulement la première),
/// sinon français.
Locale resolveAppLocale(
  Locale? chosen,
  List<Locale>? device,
  Iterable<Locale> supported,
) {
  final codes = supported.map((locale) => locale.languageCode).toSet();
  final match = [
    ?chosen,
    ...?device,
  ].where((locale) => codes.contains(locale.languageCode)).firstOrNull;
  return LocaleProvider.resolve(match, supported);
}

class _SahraMaterialApp extends StatelessWidget {
  const _SahraMaterialApp();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final locale = context.watch<LocaleProvider>();
    final notifications = context.read<NotificationService>();
    return MaterialApp(
      title: 'Sahra',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: theme.mode,
      locale: locale.locale,
      supportedLocales: LocaleProvider.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Appelé au démarrage, puis à chaque changement de langue dans
      // l'application ou dans les réglages du téléphone.
      localeListResolutionCallback: (device, supported) {
        final resolved = resolveAppLocale(locale.locale, device, supported);
        unawaited(notifications.updateChannel(resolved));
        return resolved;
      },
      initialRoute: Routes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
