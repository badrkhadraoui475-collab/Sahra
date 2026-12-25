import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/core/utils/dates.dart';
import 'package:sahra/models/booking.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/models/payment_transaction.dart';
import 'package:sahra/models/weather.dart';
import 'package:sahra/services/ai_service.dart';
import 'package:sahra/services/user_repository.dart';
import 'package:sahra/services/weather_api.dart';

void main() {
  test('Event : aller-retour JSON pour le cache SQLite', () {
    final event = Event.fromMap('derby', {
      'title': {'fr': 'Derby', 'ar': 'دربي'},
      'description': 'Match',
      'category': 'sport',
      'city': 'Radès',
      'venue': 'Stade',
      'startDate': DateTime(2030, 5, 4, 18).millisecondsSinceEpoch,
      'imageUrl': 'https://exemple.tn/a.jpg',
      'tickets': {
        'standard': {'price': 15, 'capacity': 100, 'sold': 40},
        'vip': {'price': 60, 'capacity': 10, 'sold': 10},
      },
    });
    final copy = Event.fromJson(event.toJson());
    expect(copy.titleIn('ar'), 'دربي');
    expect(copy.descriptionIn('en'), 'Match');
    expect(copy.category, EventCategory.sport);
    expect(copy.minPrice, 15);
    expect(copy.available, 60);
    expect(copy.tickets['vip']!.isSoldOut, isTrue);
    expect(copy.tiers.first.id, 'standard');
  });

  test('Booking : onglets à venir, passés et annulés', () {
    Booking booking(String status, Duration offset) => Booking.fromMap('b', {
      'status': status,
      'eventDate': DateTime.now().add(offset).millisecondsSinceEpoch,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'eventTitle': {'fr': 'Concert'},
    });
    expect(booking('confirmed', const Duration(days: 2)).isUpcoming, isTrue);
    expect(booking('confirmed', const Duration(days: 2)).canCancel, isTrue);
    expect(booking('confirmed', const Duration(hours: 5)).canCancel, isFalse);
    expect(booking('confirmed', const Duration(days: -2)).isPast, isTrue);
    expect(booking('failed', const Duration(days: 2)).isInactive, isTrue);
    expect(
      Booking.fromJson(booking('pending', Duration.zero).toJson()).status,
      BookingStatus.pending,
    );
  });

  test('dates : heure de Tunis, quel que soit le fuseau du téléphone', () {
    // Vendredi 22 h 30 UTC et 23 h 30 à Tunis.
    final start = DateTime.utc(2026, 7, 10, 22, 30);
    expect(toTunisTime(start.toLocal()), DateTime.utc(2026, 7, 10, 23, 30));
    expect(fromTunisTime(2026, 7, 10, 23, 30), start);
    // Pas d'heure d'été : même décalage en janvier.
    expect(fromTunisTime(2026, 1, 1), DateTime.utc(2025, 12, 31, 23));
    for (final value in [
      '2026-07-10T23:30:00',
      '2026-07-10 23:30',
      '2026-07-10T22:30:00Z',
      '2026-07-11T00:30:00+02:00',
      start.millisecondsSinceEpoch,
    ]) {
      expect(parseDate(value)?.toUtc(), start, reason: '$value');
    }
    expect(parseDate('bientôt'), isNull);
  });

  test('week-end : vendredi 18 h à dimanche minuit, à Tunis', () {
    bool isWeekend(DateTime start) => Event.fromMap('a', {
      'startDate': start.millisecondsSinceEpoch,
    }).isWeekend;
    expect(isWeekend(fromTunisTime(2026, 7, 10, 17, 59)), isFalse);
    expect(isWeekend(fromTunisTime(2026, 7, 10, 18)), isTrue);
    expect(isWeekend(fromTunisTime(2026, 7, 12, 23, 59)), isTrue);
    expect(isWeekend(fromTunisTime(2026, 7, 13)), isFalse);
  });

  test("météo : prévision du jour de l'événement à Tunis", () async {
    String iso(DateTime day) => day.toIso8601String().substring(0, 10);
    final today = toTunisTime(DateTime.now());
    final days = [
      for (var i = 0; i < 16; i++)
        DateTime.utc(today.year, today.month, today.day + i),
    ];
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              data: <String, dynamic>{
                'daily': {
                  'time': [for (final day in days) iso(day)],
                  // La température donne le rang du jour.
                  'temperature_2m_max': [for (var i = 0; i < 16; i++) i],
                },
              },
            ),
          ),
        ),
      );
    Future<double> forecast(int day, int hour, int minute) async {
      final event = Event.fromMap('a', {
        'startDate': fromTunisTime(
          today.year,
          today.month,
          today.day + day,
          hour,
          minute,
        ).millisecondsSinceEpoch,
        'latitude': 36.8,
        'longitude': 10.2,
      });
      return (await WeatherApi(dio: dio).forecastFor(event)).maxTemperature;
    }

    expect(await forecast(0, 23, 59), 0);
    expect(await forecast(2, 0, 30), 2);
    expect(await forecast(15, 23, 30), 15);
    await expectLater(forecast(16, 0, 30), throwsA(isA<ForecastOutOfRange>()));
  });

  test('codes météo WMO', () {
    expect(weatherKindFromCode(0), WeatherKind.clear);
    expect(weatherKindFromCode(2), WeatherKind.partlyCloudy);
    expect(weatherKindFromCode(61), WeatherKind.rain);
    expect(weatherKindFromCode(81), WeatherKind.rain);
    expect(weatherKindFromCode(95), WeatherKind.storm);
  });

  test("assistant IA : balises d'événements retirées du texte", () {
    final reply = AiService.parseReply(
      'Essayez **le derby** [[event:derby-capitale]] ou le jazz [[event:jazz]]. [[event:der',
    );
    expect(reply.eventIds, ['derby-capitale', 'jazz']);
    expect(reply.text, 'Essayez le derby ou le jazz .'.replaceAll(' .', '.'));
    expect(reply.text, isNot(contains('[[')));
  });

  test("PaymentTransaction : titre dans la langue de l'app", () {
    final tx = PaymentTransaction.fromMap('t', {
      'eventTitle': 'Hommage à Fairuz',
      'eventTitles': {'fr': 'Hommage à Fairuz', 'ar': 'تحية إلى فيروز'},
      'status': 'refund_pending',
    });
    expect(tx.titleIn('ar'), 'تحية إلى فيروز');
    expect(tx.titleIn('en'), 'Hommage à Fairuz');
    expect(tx.status, TransactionStatus.refundPending);
    // Ancien document : seul le titre de la langue du paiement existe.
    final old = PaymentTransaction.fromMap('t', {'eventTitle': 'Derby'});
    expect(old.titleIn('ar'), 'Derby');
    expect(PaymentTransaction.fromMap('t', const {}).titleIn('fr'), isEmpty);
  });

  test('jetons FCM : 10 au plus, le plus récent en dernier', () {
    expect(UserRepository.withFcmToken(null, 'a'), ['a']);
    expect(UserRepository.withFcmToken(['a', 'b', 3, ''], 'a'), ['b', 'a']);
    final full = [for (var i = 0; i < 12; i++) 't$i'];
    final kept = UserRepository.withFcmToken(full, 'new');
    expect(kept, hasLength(UserRepository.maxFcmTokens));
    expect(kept.first, 't3');
    expect(kept.last, 'new');
  });
}
