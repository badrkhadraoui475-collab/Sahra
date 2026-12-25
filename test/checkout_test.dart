import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sahra/core/routing/route_args.dart';
import 'package:sahra/core/routing/routes.dart';
import 'package:sahra/core/theme/app_theme.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/booking.dart';
import 'package:sahra/models/checkout_session.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/screens/booking/checkout_screen.dart';
import 'package:sahra/screens/booking/konnect_payment_screen.dart';
import 'package:sahra/services/api_client.dart';
import 'package:sahra/services/payment_service.dart';

const _tier = TicketTier(id: 'standard', price: 40, capacity: 100);

final _event = Event(
  id: 'concert',
  title: const {'fr': 'Concert'},
  description: const {'fr': ''},
  category: EventCategory.concert,
  city: 'Tunis',
  venue: 'Opéra',
  startDate: DateTime(2100, 6, 1, 21),
  imageUrl: '',
  tickets: const {'standard': _tier},
);

const _stripe = {'bookingId': 'b1', 'gateway': 'stripe', 'clientSecret': 'x'};
const _konnect = {
  'bookingId': 'b1',
  'gateway': 'konnect',
  'payUrl': 'https://konnect.test/b1',
};

const _offline = ApiException(ApiErrorType.network);
const _notCompleted = ApiException(
  ApiErrorType.conflict,
  statusCode: 409,
  serverCode: 'payment_not_completed',
);

/// Serveur de paiement : une réponse (ou une [ApiException]) par route.
class _FakeApi implements ApiClient {
  final answers = <String, Object>{};
  final calls = <String>[];

  int count(String route) => calls.where((call) => call == route).length;

  @override
  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final route = path.split('/').last;
    calls.add([route, ?body?['reason']].join(' '));
    final answer = answers[route]!;
    if (answer is ApiException) throw answer;
    return answer as Map<String, dynamic>;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Vrai service, sauf la PaymentSheet : [sheetPaid] dit si elle aboutit.
class _Payments extends PaymentService {
  _Payments(super.api);

  bool sheetPaid = true;

  @override
  Future<bool> payWithStripe(
    CheckoutSession session, {
    required Brightness brightness,
  }) async => sheetPaid;
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  final pay = find.textContaining('Payer');
  final verify = find.text(l10n.checkoutVerifyPayment);
  final resume = find.text(l10n.checkoutResumePayment);

  late _FakeApi api;
  late _Payments payments;
  late List<String> gatewayPages;

  setUp(() {
    api = _FakeApi();
    payments = _Payments(api)..updateUser('a');
    gatewayPages = [];
  });

  Future<void> settle(WidgetTester tester) async {
    // Au-delà des nouveaux essais de /confirm (2 s puis 4 s).
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  /// Récapitulatif ouvert depuis l'écran de réservation (« Continuer »).
  Future<void> pumpBooking(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 1600);
    addTearDown(tester.view.reset);
    Widget page(RouteSettings settings) => switch (settings.name) {
      Routes.checkout => CheckoutScreen(
        args: CheckoutArgs(
          event: _event,
          tier: _tier,
          quantity: 1,
          attendee: const Attendee(
            name: 'Test Un',
            email: 'test@example.com',
            phone: '22123456',
          ),
        ),
      ),
      // La page Konnect rend la main après « J'ai payé ».
      Routes.konnectPayment => Builder(
        builder: (context) {
          final args = settings.arguments! as KonnectPaymentArgs;
          return TextButton(
            onPressed: () {
              gatewayPages.add(args.session.payUrl!);
              Navigator.of(context).pop(true);
            },
            child: const Text('Page Konnect'),
          );
        },
      ),
      Routes.bookingConfirmation => Scaffold(
        body: Text(
          'Billet ${(settings.arguments! as BookingConfirmationArgs).bookingId}',
        ),
      ),
      _ => Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).pushNamed(Routes.checkout),
          child: const Text('Continuer'),
        ),
      ),
    };
    await tester.pumpWidget(
      Provider<PaymentService>.value(
        value: payments,
        child: MaterialApp(
          theme: ThemeData(extensions: const [SahraColors.light]),
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          onGenerateRoute: (settings) => MaterialPageRoute<dynamic>(
            settings: settings,
            builder: (_) => Material(child: page(settings)),
          ),
        ),
      ),
    );
    await tap(tester, find.text('Continuer'));
  }

  testWidgets(
    'feuille Stripe fermée et /abandon sans réponse : on vérifie, sans repayer',
    (tester) async {
      payments.sheetPaid = false;
      api.answers.addAll({'checkout': _stripe, 'abandon': _offline});
      await pumpBooking(tester);
      await tap(tester, pay);
      expect(verify, findsOneWidget);
      expect(pay, findsNothing);
      expect(resume, findsNothing, reason: 'propre à la page Konnect');

      // Le serveur répond : rien n'a été débité, la réservation est libérée.
      api.answers.addAll({
        'confirm': _notCompleted,
        'abandon': {'status': 'failed'},
      });
      await tap(tester, verify);
      expect(api.count('checkout'), 1);
      expect(api.calls.last, 'abandon not_completed');
      expect(pay, findsOneWidget);
    },
  );

  testWidgets('paiement à vérifier : gardé après la fermeture de l’écran', (
    tester,
  ) async {
    api.answers.addAll({'checkout': _stripe, 'confirm': _offline});
    await pumpBooking(tester);
    await tap(tester, pay);
    expect(verify, findsOneWidget);

    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Continuer'));
    expect(verify, findsOneWidget);
    expect(pay, findsNothing);

    api.answers['confirm'] = {'status': 'confirmed'};
    await tap(tester, verify);
    expect(find.text('Billet b1'), findsOneWidget);
    expect(api.count('checkout'), 1);
    expect(payments.unverifiedFor(_event.id), isNull);
  });

  testWidgets('Konnect pas encore payé : la même page est rouverte', (
    tester,
  ) async {
    api.answers.addAll({
      'checkout': _konnect,
      'confirm': _notCompleted,
      'abandon': {'status': 'pending'},
    });
    await pumpBooking(tester);
    await tap(tester, pay);
    await tap(tester, find.text('Page Konnect'));
    expect(find.text(l10n.checkoutKonnectPending), findsWidgets);
    expect(verify, findsOneWidget);
    expect(pay, findsNothing);

    api.answers['confirm'] = {'status': 'confirmed'};
    await tap(tester, resume);
    await tap(tester, find.text('Page Konnect'));
    expect(gatewayPages, [
      'https://konnect.test/b1',
      'https://konnect.test/b1',
    ]);
    expect(find.text('Billet b1'), findsOneWidget);
    expect(api.count('checkout'), 1);
  });

  testWidgets('paiement précédent retrouvé par le serveur', (tester) async {
    api.answers['checkout'] = const ApiException(
      ApiErrorType.conflict,
      statusCode: 409,
      serverCode: 'booking_payment_pending',
      data: _konnect,
    );
    await pumpBooking(tester);
    await tap(tester, pay);
    expect(verify, findsOneWidget);
    expect(resume, findsOneWidget);

    // Autre compte : ce paiement ne lui est pas proposé.
    payments.updateUser('b');
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('Continuer'));
    api.answers['checkout'] = const ApiException(
      ApiErrorType.conflict,
      statusCode: 409,
      serverCode: 'booking_already_paid',
      data: _stripe,
    );
    await tester.tap(pay);
    await tester.pumpAndSettle();
    expect(find.text('Billet b1'), findsOneWidget);
    expect(find.text(l10n.checkoutAlreadyPaid), findsOneWidget);
  });

  test('adresses de la page Konnect : payé, refusé ou en cours', () {
    const gateway = 'https://gateway.sandbox.konnect.network';
    expect(
      konnectOutcome(
        'https://region-projet.cloudfunctions.net/api/payments/konnect/webhook'
        '?payment_ref=abc',
      ),
      isTrue,
    );
    expect(konnectOutcome('$gateway/payment-success?ref=abc'), isTrue);
    expect(konnectOutcome('$gateway/payment-failure?ref=abc'), isFalse);
    expect(konnectOutcome('$gateway/pay?next=payment-success'), isNull);
    expect(konnectOutcome('::pas une adresse::'), isNull);
  });
}
