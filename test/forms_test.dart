import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sahra/core/l10n_helpers.dart';
import 'package:sahra/core/routing/route_args.dart';
import 'package:sahra/core/theme/app_theme.dart';
import 'package:sahra/core/utils/validators.dart';
import 'package:sahra/core/widgets/phone_field.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/app_user.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/providers/auth_provider.dart';
import 'package:sahra/providers/events_provider.dart';
import 'package:sahra/providers/locale_provider.dart';
import 'package:sahra/providers/theme_provider.dart';
import 'package:sahra/screens/admin/event_form_screen.dart';
import 'package:sahra/screens/auth/forgot_password_screen.dart';
import 'package:sahra/screens/auth/login_screen.dart';
import 'package:sahra/screens/auth/register_screen.dart';
import 'package:sahra/screens/booking/booking_screen.dart';
import 'package:sahra/screens/profile/edit_profile_screen.dart';
import 'package:sahra/services/events_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _fr = lookupAppLocalizations(const Locale('fr'));
final _ar = lookupAppLocalizations(const Locale('ar'));

Event _event({DateTime? start, int? vipSold}) => Event(
  id: 'fairuz',
  title: const {'fr': 'Hommage à Fairuz'},
  description: const {'fr': 'Une soirée.'},
  category: EventCategory.concert,
  city: 'Sousse',
  venue: 'Théâtre',
  startDate: start ?? DateTime(2100, 6, 1, 21),
  imageUrl: '',
  tickets: {
    'standard': const TicketTier(
      id: 'standard',
      price: 40,
      capacity: 800,
      sold: 12,
    ),
    if (vipSold != null)
      'vip': TicketTier(id: 'vip', price: 85, capacity: 120, sold: vipSold),
  },
);

class _FakeAuth extends ChangeNotifier implements AuthProvider {
  _FakeAuth({this.profile});

  @override
  final AppUser? profile;

  /// Numéros reçus par l'inscription et le profil.
  final phones = <String?>[];

  /// Villes reçues par le profil.
  final cities = <String?>[];

  @override
  String get displayName => 'Ramzi Ben Ali';

  @override
  String get email => 'ramzi@example.com';

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async => phones.add(phone);

  @override
  Future<void> updateProfile({
    required String displayName,
    String? phone,
    String? city,
  }) async {
    phones.add(phone);
    cities.add(city);
  }

  @override
  Future<void> saveLocale(String languageCode) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEvents implements EventsRepository {
  final saved = <Event>[];

  @override
  Future<EventsResult> fetchAll() async => EventsResult(
    events: const [],
    fromCache: false,
    syncedAt: DateTime(2030),
  );

  @override
  Stream<Event?> watch(String id) => const Stream.empty();

  @override
  Future<String> create(Event event) async {
    saved.add(event);
    return 'nouveau';
  }

  @override
  Future<void> update(Event original, Event edited) async => saved.add(edited);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Ouvre [screen] comme dans l'application, avec des services simulés.
Future<void> _open(
  WidgetTester tester,
  Widget screen, {
  String language = 'fr',
  Size size = const Size(400, 800),
  _FakeAuth? auth,
  _FakeEvents? events,
  void Function(Object? arguments)? onNavigate,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  addTearDown(() => Intl.defaultLocale = null);
  SharedPreferences.setMockInitialValues({'locale': language});
  final prefs = await SharedPreferences.getInstance();
  final repository = events ?? _FakeEvents();
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth ?? _FakeAuth()),
        ChangeNotifierProvider(create: (_) => LocaleProvider(prefs)),
        ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
        Provider<EventsRepository>.value(value: repository),
        ChangeNotifierProvider(
          create: (_) => EventsProvider(repository: repository, prefs: prefs),
        ),
      ],
      builder: (context, _) => MaterialApp(
        navigatorKey: navigator,
        // Le vrai thème télécharge ses polices : seules ses couleurs servent.
        theme: ThemeData(extensions: const [SahraColors.light]),
        locale: context.watch<LocaleProvider>().locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        onGenerateRoute: (settings) {
          onNavigate?.call(settings.arguments);
          return MaterialPageRoute<void>(builder: (_) => const Scaffold());
        },
        home: const Scaffold(),
      ),
    ),
  );
  navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen));
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

/// Touche le bouton principal après avoir fait défiler l'écran jusqu'en bas,
/// comme après avoir rempli le formulaire.
Future<void> _submitFromBottom(WidgetTester tester) async {
  // Fin du recentrage automatique sur le champ qui vient d'être rempli.
  await tester.pumpAndSettle();
  final page = find.byType(SingleChildScrollView).first;
  await tester.drag(page, const Offset(0, -5000));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}

void main() {
  for (final language in ['fr', 'ar']) {
    testWidgets('téléphone ($language) : « +216 22 123 456 » de gauche à '
        'droite, erreur sous le champ', (tester) async {
      final phone = TextEditingController();
      addTearDown(phone.dispose);
      await _open(
        tester,
        Scaffold(
          body: Form(
            autovalidateMode: AutovalidateMode.always,
            child: Builder(
              builder: (context) => PhoneFormField(
                controller: phone,
                validator: Validators.of(context).phone,
              ),
            ),
          ),
        ),
        language: language,
      );
      await tester.enterText(find.byType(PhoneFormField), '22123456');
      await tester.pumpAndSettle();

      final input = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      double caret(int offset) => input
          .localToGlobal(
            input.getLocalRectForCaret(TextPosition(offset: offset)).topLeft,
          )
          .dx;
      final code = tester.getRect(find.text('+216 '));
      expect(code.right, lessThanOrEqualTo(caret(0)));
      expect(caret(0), lessThan(caret(8)));
      final icon = tester.getCenter(find.byIcon(Icons.phone_outlined)).dx;
      expect(
        icon,
        language == 'ar' ? greaterThan(caret(8)) : lessThan(code.left),
      );
      final invalid = lookupAppLocalizations(
        Locale(language),
      ).validationPhoneInvalid;
      expect(find.text(invalid), findsNothing);

      await tester.enterText(find.byType(PhoneFormField), '123');
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text(invalid)).top, greaterThan(code.bottom));
    });
  }

  testWidgets('inscription : chiffres arabes acceptés, premier champ en '
      "erreur ramené à l'écran", (tester) async {
    final auth = _FakeAuth();
    await _open(
      tester,
      const RegisterScreen(),
      language: 'ar',
      size: const Size(400, 480),
      auth: auth,
    );
    await tester.enterText(_field(_ar.emailLabel), 'ramzi@example.com');
    await tester.enterText(find.byType(PhoneFormField), '٢٢ ١٢٣ ٤٥٦');
    await tester.enterText(_field(_ar.passwordLabel), 'Sahra2026');
    await tester.enterText(_field(_ar.confirmPasswordLabel), 'Sahra2026');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await _submitFromBottom(tester);
    expect(auth.phones, isEmpty);
    expect(find.text(_ar.validationRequired).hitTestable(), findsOneWidget);

    await tester.enterText(_field(_ar.fullNameLabel), 'رمزي بن علي');
    await _submitFromBottom(tester);
    expect(auth.phones, ['22123456']);
  });

  testWidgets('profil : numéro en chiffres arabes enregistré en chiffres '
      'latins', (tester) async {
    final auth = _FakeAuth(
      profile: const AppUser(
        uid: 'a',
        displayName: 'Ramzi Ben Ali',
        email: 'ramzi@example.com',
        city: 'Sousse',
      ),
    );
    await _open(tester, const EditProfileScreen(), language: 'ar', auth: auth);
    await tester.enterText(find.byType(PhoneFormField), '٢٢١٢٣٤٥٦');
    await _submitFromBottom(tester);
    expect(auth.phones, ['22123456']);
  });

  testWidgets('profil : ville choisie en arabe, enregistrée en français', (
    tester,
  ) async {
    final auth = _FakeAuth(
      profile: const AppUser(
        uid: 'a',
        displayName: 'Ramzi Ben Ali',
        email: 'ramzi@example.com',
        city: 'Sousse',
      ),
    );
    await _open(tester, const EditProfileScreen(), language: 'ar', auth: auth);
    await tester.tap(find.text('سوسة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صفاقس').last);
    await _submitFromBottom(tester);
    expect(auth.cities, ['Sfax']);
  });

  testWidgets("mot de passe oublié : l'erreur disparaît une fois corrigée", (
    tester,
  ) async {
    await _open(tester, const ForgotPasswordScreen());
    await tester.enterText(find.byType(TextFormField), 'ramzi');
    await _submitFromBottom(tester);
    expect(find.text(_fr.validationEmailInvalid), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'ramzi@example.com');
    await tester.pumpAndSettle();
    expect(find.text(_fr.validationEmailInvalid), findsNothing);
  });

  testWidgets('connexion : les erreurs affichées suivent la langue choisie', (
    tester,
  ) async {
    await _open(tester, const LoginScreen());
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text(_fr.validationEmailRequired), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate_rounded));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<String>, _fr.languageName('ar')),
    );
    await tester.pumpAndSettle();
    expect(find.text(_ar.validationEmailRequired), findsOneWidget);
    expect(find.text(_fr.validationEmailRequired), findsNothing);
  });

  testWidgets('réservation : téléphone oublié sur un petit écran, refusé et '
      'signalé', (tester) async {
    final sent = <CheckoutArgs>[];
    await _open(
      tester,
      BookingScreen(args: BookingArgs(event: _event())),
      size: const Size(400, 600),
      onNavigate: (arguments) => sent.add(arguments! as CheckoutArgs),
    );
    // Le champ est hors de l'écran, sous le bouton.
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(sent, isEmpty);
    expect(find.text(_fr.validationRequired).hitTestable(), findsOneWidget);

    await tester.enterText(find.byType(PhoneFormField), '٢٢ ١٢٣ ٤٥٦');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(sent.single.attendee.phone, '22123456');
  });

  testWidgets('événement : catégorie oubliée signalée sous son champ', (
    tester,
  ) async {
    final events = _FakeEvents();
    await _open(
      tester,
      const EventFormScreen(args: EventFormArgs()),
      events: events,
    );
    await tester.enterText(_field(_fr.eventFormTitleLabel).first, 'Concert');
    await tester.enterText(
      _field(_fr.eventFormDescriptionLabel).first,
      'Une soirée.',
    );
    await _submitFromBottom(tester);
    expect(tester.takeException(), isNull);
    expect(events.saved, isEmpty);
    // Sous le champ, ramené à l'écran, et dans le message du bas.
    expect(
      find.text(_fr.validationCategoryRequired).hitTestable(),
      findsNWidgets(2),
    );
  });

  testWidgets('événement : prix et places en chiffres arabes enregistrés', (
    tester,
  ) async {
    final events = _FakeEvents();
    await _open(
      tester,
      EventFormScreen(args: EventFormArgs(event: _event())),
      language: 'ar',
      events: events,
    );
    for (final (label, typed) in [
      (_ar.eventFormImageUrl, 'https://exemple.tn/fairuz.jpg'),
      (_ar.eventFormStandardPrice, '٣٥٫٥'),
      (_ar.eventFormStandardCapacity, '١٥٠'),
      (_ar.eventFormVipPrice, '٨٥'),
      (_ar.eventFormVipCapacity, '٢٠'),
    ]) {
      await tester.enterText(_field(label), typed);
    }
    await _submitFromBottom(tester);
    final tickets = events.saved.single.tickets;
    expect(tickets['standard']!.price, 35.5);
    expect(tickets['standard']!.capacity, 150);
    expect(tickets['standard']!.sold, 12);
    expect(tickets['vip']!.price, 85);
    expect(tickets['vip']!.capacity, 20);
  });

  testWidgets("événement : date et heure affichées et saisies à l'heure de "
      'Tunis', (tester) async {
    final events = _FakeEvents();
    // 23 h 30 UTC le 31 mai : 0 h 30 le 1er juin à Tunis.
    final start = DateTime.utc(2100, 5, 31, 23, 30);
    await _open(
      tester,
      EventFormScreen(
        args: EventFormArgs(event: _event(start: start)),
      ),
      events: events,
    );
    expect(find.text('mar. 1 juin'), findsOneWidget);
    expect(find.text('00:30'), findsOneWidget);
    await tester.enterText(
      _field(_fr.eventFormImageUrl),
      'https://exemple.tn/fairuz.jpg',
    );
    await _submitFromBottom(tester);
    expect(events.saved.single.startDate.isAtSameMomentAs(start), isTrue);

    await _open(
      tester,
      EventFormScreen(args: EventFormArgs(event: events.saved.single)),
      events: events,
    );
    await tester.ensureVisible(find.byIcon(Icons.schedule_rounded));
    await tester.tap(find.byIcon(Icons.schedule_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final picker = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(picker.first, '20');
    await tester.enterText(picker.last, '45');
    await tester.tap(find.text('OK'));
    await _submitFromBottom(tester);
    expect(
      events.saved.last.startDate.toUtc(),
      DateTime.utc(2100, 6, 1, 19, 45),
    );
  });

  for (final sold in [0, 3]) {
    testWidgets('événement : VIP retiré, $sold billets VIP vendus', (
      tester,
    ) async {
      final events = _FakeEvents();
      final event = _event(vipSold: sold);
      await _open(
        tester,
        EventFormScreen(args: EventFormArgs(event: event)),
        events: events,
      );
      for (final (label, typed) in [
        (_fr.eventFormImageUrl, 'https://exemple.tn/fairuz.jpg'),
        (_fr.eventFormVipPrice, ''),
        (_fr.eventFormVipCapacity, ''),
      ]) {
        await tester.enterText(_field(label), typed);
      }
      await _submitFromBottom(tester);
      // Refusé si des billets sont vendus : message sous le champ et en bas.
      expect(events.saved, hasLength(sold == 0 ? 1 : 0));
      expect(
        find.text(_fr.validationCapacityBelowSold(sold)).hitTestable(),
        sold == 0 ? findsNothing : findsNWidgets(2),
      );
    });
  }

  testWidgets("événement : une erreur dans un onglet masqué l'ouvre", (
    tester,
  ) async {
    final events = _FakeEvents();
    await _open(
      tester,
      EventFormScreen(args: EventFormArgs(event: _event())),
      events: events,
    );
    final arabic = _fr.languageName('ar');
    await tester.tap(find.text(arabic));
    await tester.pumpAndSettle();
    await tester.enterText(_field(_fr.eventFormTitleLabel), 'ا' * 81);
    await tester.tap(find.text(_fr.languageName('fr')));
    await tester.pumpAndSettle();
    await _submitFromBottom(tester);

    expect(events.saved, isEmpty);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 2);
    final error = _fr.validationMaxLength(80);
    expect(find.text(error).hitTestable(), findsOneWidget);
    expect(
      find.text(_fr.eventFormLanguageError(arabic, error)),
      findsOneWidget,
    );
  });

  for (final year in [2020, 2100]) {
    testWidgets("événement de $year : le calendrier s'ouvre", (tester) async {
      await _open(
        tester,
        EventFormScreen(
          args: EventFormArgs(event: _event(start: DateTime(year, 6, 1, 21))),
        ),
      );
      await tester.ensureVisible(find.text(_fr.eventFormDate));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_month_outlined));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  }
}
