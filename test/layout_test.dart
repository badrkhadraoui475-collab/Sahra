import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sahra/app.dart';
import 'package:sahra/core/l10n_helpers.dart';
import 'package:sahra/core/routing/route_args.dart';
import 'package:sahra/core/theme/app_theme.dart';
import 'package:sahra/core/widgets/event_widgets.dart';
import 'package:sahra/core/widgets/offline_banner.dart';
import 'package:sahra/core/widgets/state_views.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/booking.dart';
import 'package:sahra/models/checkout_session.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/models/payment_transaction.dart';
import 'package:sahra/providers/auth_provider.dart';
import 'package:sahra/providers/connectivity_provider.dart';
import 'package:sahra/providers/events_provider.dart';
import 'package:sahra/providers/favorites_provider.dart';
import 'package:sahra/providers/locale_provider.dart';
import 'package:sahra/providers/notifications_provider.dart';
import 'package:sahra/providers/theme_provider.dart';
import 'package:sahra/providers/tickets_provider.dart';
import 'package:sahra/screens/admin/admin_events_screen.dart';
import 'package:sahra/screens/admin/event_form_screen.dart';
import 'package:sahra/screens/booking/checkout_screen.dart';
import 'package:sahra/screens/event/event_details_screen.dart';
import 'package:sahra/screens/explore/explore_screen.dart';
import 'package:sahra/screens/payments/transactions_screen.dart';
import 'package:sahra/screens/settings/settings_screen.dart';
import 'package:sahra/screens/tickets/my_tickets_screen.dart';
import 'package:sahra/screens/tickets/ticket_details_screen.dart';
import 'package:sahra/screens/tickets/ticket_widgets.dart';
import 'package:sahra/services/ad_service.dart';
import 'package:sahra/services/booking_repository.dart';
import 'package:sahra/services/events_repository.dart';
import 'package:sahra/services/local_db.dart';
import 'package:sahra/services/notification_service.dart';
import 'package:sahra/services/payment_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Titre qui occupe deux lignes sur un billet, dans les trois langues.
const _longTitle = {
  'fr': "Carthage, 3 000 ans d'histoire",
  'en': 'Carthage, 3,000 years of history',
  'ar': 'قرطاج، 3000 سنة من التاريخ',
};

Event _event(
  String id, {
  bool featured = false,
  bool soldOut = false,
  String city = 'Tunis',
}) => Event(
  id: id,
  title: _longTitle,
  description: const {'fr': ''},
  category: EventCategory.concert,
  city: city,
  venue: "Théâtre de l'Opéra",
  startDate: DateTime(2100, 6, 1, 21),
  imageUrl: '',
  featured: featured,
  tickets: {
    'standard': TicketTier(
      id: 'standard',
      price: 40,
      capacity: 100,
      sold: soldOut ? 100 : 0,
    ),
  },
);

Booking _booking(
  String id, {
  String status = 'confirmed',
  DateTime? confirmedAt,
}) => Booking.fromMap(id, {
  'userId': 'a',
  'status': status,
  'eventTitle': _longTitle,
  'eventDate': DateTime(2100, 6, 1, 21).millisecondsSinceEpoch,
  'createdAt': DateTime(2100, 1, 1).millisecondsSinceEpoch,
  'confirmedAt': confirmedAt?.millisecondsSinceEpoch,
  'venue': 'Amphithéâtre',
  'city': 'Carthage',
  'tierId': 'standard',
  'quantity': 2,
});

class _FakeAuth extends ChangeNotifier implements AuthProvider {
  _FakeAuth({this.isAdmin = false});

  @override
  final bool isAdmin;

  @override
  String get uid => 'a';

  @override
  String get firstName => 'Ramzi';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeInbox extends ChangeNotifier implements NotificationsProvider {
  @override
  int get unreadCount => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConnectivity extends ChangeNotifier implements ConnectivityProvider {
  @override
  bool isOnline = false;

  void setOnline(bool value) {
    isOnline = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEvents implements EventsRepository {
  _FakeEvents([this.events]);

  /// `null` : lecture impossible (hors ligne, sans cache).
  final List<Event>? events;

  @override
  Future<EventsResult> fetchAll() async => EventsResult(
    events: events ?? (throw TimeoutException('hors ligne')),
    fromCache: false,
    syncedAt: DateTime(2100),
  );

  @override
  Stream<Event?> watch(String id) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocalDb implements LocalDb {
  @override
  Future<List<Event>> favorites(String userId) async => [_event('favori')];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBookings implements BookingRepository {
  final _bookings = [
    _booking('ab12cd34'),
    _booking('ab12cd35', status: 'pending'),
    _booking('ab12cd36', status: 'cancelled'),
  ];

  @override
  Stream<({List<Booking> bookings, bool fromCache})> watchUserBookings(
    String uid,
  ) => Stream.value((bookings: _bookings, fromCache: true));

  @override
  Future<List<Booking>> cachedTickets(String uid) async => _bookings;

  @override
  Future<void> cacheTickets(String uid, List<Booking> bookings) async {}

  @override
  Stream<List<PaymentTransaction>> watchUserTransactions(String uid) =>
      Stream.value([
        for (final status in TransactionStatus.values)
          PaymentTransaction(
            id: status.name,
            userId: uid,
            bookingId: 'ab12cd34',
            gateway: PaymentGateway.stripe,
            amount: 1100,
            currency: 'TND',
            chargedAmount: 323.53,
            chargedCurrency: 'EUR',
            status: status,
            eventTitle: _longTitle,
            createdAt: DateTime(2100),
          ),
      ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePayments implements PaymentService {
  @override
  CheckoutSession? unverifiedFor(String eventId) => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAds implements AdService {
  @override
  void eventDetailsClosed() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMessaging implements FirebaseMessaging {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

late ThemeData _theme;
late ThemeData _dark;
late SharedPreferences _prefs;

/// La police de test dessine des carrés d'un cadratin, deux fois plus larges
/// que celles du thème : l'espacement négatif rend aux textes une largeur
/// réaliste (0,6 cadratin par caractère). Les hauteurs sont celles du thème.
ThemeData _realisticTheme(double scale) {
  TextStyle? narrow(TextStyle? style) =>
      style?.copyWith(letterSpacing: -0.4 * style.fontSize! * scale);
  final text = _theme.textTheme;
  final fields = _theme.inputDecorationTheme;
  return _theme.copyWith(
    inputDecorationTheme: fields.copyWith(
      labelStyle: narrow(fields.labelStyle),
      hintStyle: narrow(fields.hintStyle),
    ),
    textTheme: text.copyWith(
      headlineLarge: narrow(text.headlineLarge),
      headlineSmall: narrow(text.headlineSmall),
      titleLarge: narrow(text.titleLarge),
      titleMedium: narrow(text.titleMedium),
      titleSmall: narrow(text.titleSmall),
      bodyLarge: narrow(text.bodyLarge),
      bodyMedium: narrow(text.bodyMedium),
      bodySmall: narrow(text.bodySmall),
      labelLarge: narrow(text.labelLarge),
      labelMedium: narrow(text.labelMedium),
      labelSmall: narrow(text.labelSmall),
    ),
  );
}

/// Affiche [home] sur un téléphone de 360 dp de large. Un débordement de mise
/// en page (`RenderFlex overflowed`) fait échouer le test.
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  String language = 'fr',
  double scale = 1,
  double height = 1500,
  bool admin = false,
  EventsRepository? events,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(360, height);
  addTearDown(tester.view.reset);
  final repository =
      events ??
      _FakeEvents([
        _event('complet', featured: true, soldOut: true),
        _event('ouvert', featured: true),
        _event('favori'),
        _event('autre'),
      ]);
  await tester.pumpWidget(
    MultiProvider(
      // Nouvel état à chaque écran.
      key: UniqueKey(),
      providers: [
        Provider<EventsRepository>.value(value: repository),
        Provider<BookingRepository>(create: (_) => _FakeBookings()),
        Provider<PaymentService>(create: (_) => _FakePayments()),
        Provider<AdService>(create: (_) => _FakeAds()),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => _FakeAuth(isAdmin: admin),
        ),
        ChangeNotifierProvider<NotificationsProvider>(
          create: (_) => _FakeInbox(),
        ),
        ChangeNotifierProvider<ConnectivityProvider>(
          create: (_) => _FakeConnectivity(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider(_prefs)),
        ChangeNotifierProvider(
          create: (_) => EventsProvider(repository: repository, prefs: _prefs),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(_FakeLocalDb())..updateUser('a'),
        ),
        ChangeNotifierProvider(
          create: (_) => TicketsProvider(_FakeBookings())..updateUser('a'),
        ),
      ],
      child: MaterialApp(
        theme: _realisticTheme(scale),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            // L'animation des états vides tourne en boucle.
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Texte affiché en entier : ni points de suspension, ni fondu.
void _expectWhole(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.softWrap ||
        paragraph.getMaxIntrinsicWidth(double.infinity) <= paragraph.size.width,
    isTrue,
    reason: '« ${paragraph.text.toPlainText()} » est coupé',
  );
}

/// Texte sur une seule ligne : aucun mot coupé ni renvoyé à la ligne.
void _expectOneLine(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(
    paragraph.size.height,
    paragraph.getMaxIntrinsicHeight(double.infinity),
    reason: '« ${paragraph.text.toPlainText()} » prend plusieurs lignes',
  );
}

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

void main() {
  setUpAll(() async {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    // Aucune bannière publicitaire en test.
    messenger.setMockMessageHandler(
      'plugins.flutter.io/google_mobile_ads',
      (_) async => const StandardMethodCodec().encodeSuccessEnvelope(null),
    );
    // Styles du thème sans télécharger ses polices : leur chargement échoue,
    // une fois et sans conséquence.
    GoogleFonts.config.allowRuntimeFetching = false;
    runZonedGuarded(
      () {
        _theme = AppTheme.light();
        _dark = AppTheme.dark();
      },
      (_, _) {},
      zoneSpecification: ZoneSpecification(print: (_, _, _, _) {}),
    );
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  for (final language in ['fr', 'en', 'ar']) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('360 dp, $language, texte × $scale : rien ne déborde', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(Locale(language));

        await _pump(
          tester,
          const MyTicketsScreen(),
          language: language,
          scale: scale,
        );
        final cards = find.byType(TicketListCard);
        expect(cards, findsNWidgets(2));
        expect(tester.getSize(cards.first).height, greaterThan(128));
        _expectWhole(
          tester,
          find
              .text(
                [
                  l10n.ticketCount(2),
                  l10n.tierStandard,
                ].join(l10n.listSeparator),
              )
              .first,
        );
        _expectWhole(tester, find.text('${l10n.ticketsUpcoming} (2)'));
        _expectWhole(tester, find.text('${l10n.ticketsCancelled} (1)'));

        await _pump(
          tester,
          const ExploreScreen(),
          language: language,
          scale: scale,
        );
        // Carrousel bord à bord, à la hauteur de ses cartes (même hauteur,
        // complet ou non) plus la place de l'ombre.
        final carousel = tester.getSize(find.byType(FeaturedCarousel));
        expect(carousel.width, 360);
        final featured = find.byType(FeaturedEventCard);
        expect(featured, findsNWidgets(2));
        for (final card in [featured.first, featured.last]) {
          expect(tester.getSize(card).height, carousel.height - 10);
          expect(tester.getSize(card).width, closeTo(360 * 0.86 - 20, 0.1));
        }
        expect(find.byType(CompactEventCard), findsWidgets);

        await _pump(
          tester,
          const Scaffold(bottomNavigationBar: OfflineBanner()),
          language: language,
          scale: scale,
        );
        _expectWhole(tester, find.text(l10n.offlineBanner));
      });

      testWidgets('360 dp, $language, texte × $scale : libellés entiers', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(Locale(language));
        Future<void> pump(Widget home) =>
            _pump(tester, home, language: language, scale: scale);

        await pump(const TransactionsScreen());
        for (final status in TransactionStatus.values) {
          _expectOneLine(tester, find.text(l10n.transactionStatus(status)));
        }

        const name = 'Mohamed Ramzi Ben Abdallah Ben Salah Trabelsi';
        final event = _event('long');
        await pump(
          CheckoutScreen(
            args: CheckoutArgs(
              event: event,
              tier: event.tickets['standard']!,
              quantity: 10,
              attendee: const Attendee(
                name: name,
                email: 'a@example.com',
                phone: '22123456',
              ),
            ),
          ),
        );
        expect(find.text(name), findsOneWidget);
        _expectOneLine(tester, find.text(l10n.ticketHolder));

        await pump(const SettingsScreen());
        for (final label in [
          l10n.themeLight,
          l10n.themeDark,
          l10n.themeSystem,
        ]) {
          _expectOneLine(tester, find.text(label));
        }

        await pump(const EventFormScreen(args: EventFormArgs()));
        for (final label in [
          l10n.languageName('fr'),
          l10n.eventFormTime,
          l10n.eventFormStandardPrice,
          l10n.eventFormStandardCapacity,
          l10n.eventFormVipPrice,
          l10n.eventFormVipCapacity,
        ]) {
          _expectWhole(tester, find.text(label));
        }

        await pump(
          Scaffold(
            body: EventListTile(
              event: _event('ville', city: 'Sidi Bou Said'),
              heroTag: 'ville',
              onTap: () {},
            ),
          ),
        );
        final lines = find.descendant(
          of: find.byType(IconLine),
          matching: find.byType(Text),
        );
        expect(lines, findsNWidgets(2), reason: 'date et ville');
        _expectWhole(tester, lines.first);
        _expectWhole(tester, lines.last);
      });
    }
  }

  testWidgets('organisateur sans événement : erreur ou import, sans que le '
      'bouton flottant couvre l’action', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    for (final (events, action) in [
      // Lecture impossible : ce n'est pas un catalogue vide.
      (_FakeEvents(), l10n.commonRetry),
      (_FakeEvents(const []), l10n.adminImportDemo),
    ]) {
      await _pump(
        tester,
        const AdminEventsScreen(),
        scale: 1.3,
        height: 600,
        admin: true,
        events: events,
      );
      final button = find.ancestor(
        of: find.text(action),
        matching: find.byWidgetPredicate(
          (widget) => widget is ButtonStyleButton,
        ),
      );
      expect(button, findsOneWidget);
      expect(
        tester
            .getRect(button)
            .overlaps(tester.getRect(find.byType(FloatingActionButton))),
        isFalse,
      );
    }
    expect(find.byType(ErrorState), findsNothing);
  });

  testWidgets('« Payé avec… » seulement après un paiement abouti', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    final paid = DateTime(2100, 1, 2);
    for (final (status, confirmedAt) in [
      ('pending', null),
      ('failed', null),
      ('expired', null),
      ('confirmed', paid),
      // Annulé après paiement : la mention reste.
      ('cancelled', paid),
    ]) {
      await _pump(
        tester,
        TicketDetailsScreen(
          args: TicketDetailsArgs(
            bookingId: 'ab12cd34',
            booking: _booking(
              'ab12cd34',
              status: status,
              confirmedAt: confirmedAt,
            ),
          ),
        ),
      );
      expect(
        find.text(l10n.ticketPaidWith(PaymentGateway.stripe.label)),
        confirmedAt == null ? findsNothing : findsOneWidget,
        reason: status,
      );
    }
  });

  testWidgets('retour lisible sur l’affiche, puis dans la barre repliée', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(), height: 700);
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => EventDetailsScreen(
                args: EventDetailsArgs(event: _event('fiche'), heroTag: 'h'),
              ),
            ),
          ),
    );
    await tester.pumpAndSettle();
    Color? arrow() =>
        IconTheme.of(tester.element(find.byType(BackButtonIcon))).color;
    expect(arrow(), Colors.white);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(arrow(), _theme.colorScheme.onSurface);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(EventDetailsScreen), findsNothing);
  });

  test('indications de saisie : contraste d’au moins 4,5:1', () {
    for (final theme in [_theme, _dark]) {
      final fields = theme.inputDecorationTheme;
      expect(
        _contrast(fields.hintStyle!.color!, fields.fillColor!),
        greaterThan(4.5),
        reason: '${theme.brightness}',
      );
    }
  });

  testWidgets('le carrousel défile et ouvre la carte touchée', (tester) async {
    final opened = <String>[];
    await _pump(
      tester,
      Scaffold(
        body: Column(
          children: [
            FeaturedCarousel(
              events: [_event('premier'), _event('second')],
              onOpen: (event, heroTag) => opened.addAll([event.id, heroTag]),
            ),
          ],
        ),
      ),
    );
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FeaturedEventCard).last);
    expect(opened, ['second', 'featured-second']);
  });

  testWidgets('le bandeau hors ligne disparaît au retour du réseau', (
    tester,
  ) async {
    await _pump(tester, const Scaffold(bottomNavigationBar: OfflineBanner()));
    final banner = find.byType(OfflineBanner);
    expect(tester.getSize(banner).height, greaterThan(0));
    final network =
        tester.element(banner).read<ConnectivityProvider>()
            as _FakeConnectivity;
    network.setOnline(true);
    await tester.pumpAndSettle();
    expect(tester.getSize(banner).height, 0);
  });

  testWidgets('effacer les filtres oublie aussi la recherche en cours', (
    tester,
  ) async {
    await _pump(tester, const ExploreScreen());
    final events = tester
        .element(find.byType(ExploreScreen))
        .read<EventsProvider>();
    events.setCategory(EventCategory.concert);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'jaz');
    await tester.pump(const Duration(milliseconds: 100));
    final l10n = lookupAppLocalizations(const Locale('fr'));
    await tester.tap(find.text(l10n.exploreClearFilters));
    // Au-delà du délai de 300 ms de la recherche.
    await tester.pump(const Duration(seconds: 1));
    expect(events.query, isEmpty);
    expect(events.hasFilters, isFalse);
  });

  testWidgets('seul le code de réservation est espacé (lettres arabes liées)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: TicketCard(booking: _booking('ab12cd34')),
        ),
      ),
      language: 'ar',
    );
    final text = tester.widget<Text>(
      find.text('المرجع AB12CD34', findRichText: false),
    );
    final spaced = <String>[];
    text.textSpan!.visitChildren((span) {
      if (span.style?.letterSpacing != null) spaced.add(span.toPlainText());
      return true;
    });
    expect(spaced, ['AB12CD34']);
    expect(text.style?.letterSpacing, isNot(greaterThan(0)));
    // Lecteur d'écran : le QR code est annoncé dans la langue choisie.
    expect(
      tester.getSemantics(find.byType(QrImageView)).label,
      contains(lookupAppLocalizations(const Locale('ar')).ticketQrLabel),
    );
    semantics.dispose();
  });

  test('langue du téléphone : première langue prise en charge de la liste', () {
    Locale resolve(Locale? chosen, List<Locale>? device) =>
        resolveAppLocale(chosen, device, LocaleProvider.supportedLocales);

    const italian = Locale('it', 'IT');
    const arabic = Locale('ar', 'TN');
    expect(resolve(null, const [italian, arabic]), const Locale('ar'));
    expect(resolve(null, const [italian]), LocaleProvider.fallback);
    expect(resolve(null, null), LocaleProvider.fallback);
    // Le choix fait dans l'application passe avant le téléphone.
    expect(
      resolve(const Locale('en'), const [italian, arabic]),
      const Locale('en'),
    );
  });

  test('canal Android renommé avec la langue, identifiant inchangé', () async {
    FlutterLocalNotificationsPlatform.instance =
        AndroidFlutterLocalNotificationsPlugin();
    final created = <(String, String)>[];
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            expect(call.method, 'createNotificationChannel');
            final channel = call.arguments as Map;
            created.add((channel['id'] as String, channel['name'] as String));
            return null;
          },
        );

    final service = NotificationService(
      navigatorKey: GlobalKey<NavigatorState>(),
      messaging: _FakeMessaging(),
    );
    await service.updateChannel(const Locale('fr'));
    await service.updateChannel(const Locale('fr'));
    await service.updateChannel(const Locale('en'));
    await service.updateChannel(const Locale('ar'));
    // `sahra_bookings` est aussi utilisé par functions/src/notifications.js.
    expect(created, [
      ('sahra_bookings', 'Réservations'),
      ('sahra_bookings', 'Bookings'),
      ('sahra_bookings', 'الحجوزات'),
    ]);
  });
}
