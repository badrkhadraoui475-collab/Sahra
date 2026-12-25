import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/core/utils/validators.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/event.dart';

void main() {
  final fr = Validators(lookupAppLocalizations(const Locale('fr')));
  final en = Validators(lookupAppLocalizations(const Locale('en')));
  final ar = Validators(lookupAppLocalizations(const Locale('ar')));

  group('e-mail', () {
    test('accepte une adresse valide', () {
      expect(fr.email('ramzi@example.com'), isNull);
    });
    test('refuse une adresse vide ou mal formée', () {
      expect(fr.email(''), 'Saisissez votre adresse e-mail.');
      expect(fr.email('ramzi@'), contains('invalide'));
      expect(ar.email('ramzi'), contains('غير صالح'));
    });
  });

  group('mot de passe', () {
    test('inscription : 8 caractères, une majuscule, un chiffre', () {
      expect(fr.newPassword('court'), 'Au moins 8 caractères.');
      expect(fr.newPassword('sansmajuscule1'), contains('majuscule'));
      expect(fr.newPassword('SansChiffre'), contains('chiffre'));
      expect(fr.newPassword('Sahra2026'), isNull);
      // Clavier arabe : « ٢٠٢٦ » compte comme des chiffres.
      expect(ar.newPassword('Sahra٢٠٢٦'), isNull);
    });
    test('confirmation identique', () {
      final confirm = fr.confirmPassword(() => 'Sahra2026');
      expect(confirm('Sahra2027'), 'Les mots de passe ne correspondent pas.');
      expect(confirm('Sahra2026'), isNull);
    });
    test('robustesse croissante', () {
      expect(passwordStrength(''), 0);
      expect(passwordStrength('abc'), 1);
      expect(passwordStrength('Sahra2026!xyz'), 3);
    });
  });

  group('téléphone tunisien', () {
    test('formats acceptés', () {
      expect(fr.phone('22 123 456'), isNull);
      expect(fr.phone('+216 98 765 432'), isNull);
      expect(fr.phone('0021654111222'), isNull);
    });
    test('formats refusés', () {
      expect(fr.phone('12345678'), isNotNull);
      expect(fr.phone('2212345'), isNotNull);
      expect(fr.optionalPhone(''), isNull);
    });
    test('chiffres arabes acceptés, envoyés en chiffres latins', () {
      for (final typed in [
        '٢٢ ١٢٣ ٤٥٦',
        '۲۲۱۲۳۴۵۶',
        '22-123-456',
        // Copié depuis les contacts : entouré de marques invisibles.
        '\u202A22 123 456\u202C',
      ]) {
        expect(ar.phone(typed), isNull, reason: typed);
        expect(Validators.normalizePhone(typed), '22123456', reason: typed);
      }
      expect(Validators.normalizePhone('+٢١٦ ٩٨ ٧٦٥ ٤٣٢'), '+21698765432');
      expect(ar.phone('١٢٣٤٥٦٧٨'), ar.l10n.validationPhoneInvalid);
    });
  });

  test('nom complet', () {
    expect(fr.fullName('Al'), contains('3 caractères'));
    expect(fr.fullName('R2D2 Robot'), contains('chiffres'));
    expect(fr.fullName('Ramzi Ben Ali'), isNull);
    expect(ar.fullName('رمزي بن علي'), isNull);
    expect(ar.fullName('رمزي ٣'), ar.l10n.validationNameInvalid);
  });

  test('chiffres et séparateurs arabes normalisés', () {
    expect(Validators.normalizeDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(Validators.normalizeDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    expect(Validators.normalizeDigits('١٬٥٠٠٫٥'), '1500.5');
    expect(Validators.normalizeDigits('Salle 3, 1er'), 'Salle 3, 1er');
  });

  test('prix : bornes, décimales et séparateur de milliers ambigu', () {
    for (final (typed, value) in [
      ('1', 1.0),
      ('35,5', 35.5),
      ('35.50', 35.5),
      (' 40 ', 40.0),
      ('10000', 10000.0),
      ('٣٥٫٥', 35.5),
      ('١٬٥٠٠', 1500.0),
    ]) {
      expect(fr.price(typed), isNull, reason: typed);
      expect(Validators.parsePrice(typed), value, reason: typed);
    }
    for (final typed in [
      // « 1,500 » : 1,5 DT ou 1500 DT ? Refusé plutôt que deviné.
      ...['1,500', '10,000', '1.500', '1 500', '٣٥٫٥٠٠'],
      ...['0', '0,99', '10000,01', '10001', '-5', '1e3', '35,', 'abc'],
    ]) {
      expect(en.price(typed), en.l10n.validationPriceInvalid, reason: typed);
    }
    expect(fr.price(''), fr.l10n.validationRequired);
    expect(fr.price('', isRequired: false), isNull);
    for (final typed in [null, '', 'NaN', 'Infinity']) {
      expect(Validators.parsePrice(typed), isNull, reason: typed);
    }
  });

  test('capacité : bornes, entier strict et billets déjà vendus', () {
    for (final (typed, value) in [
      ('1', 1),
      ('100000', 100000),
      ('١٠٠', 100),
      ('١٬٠٠٠', 1000),
    ]) {
      expect(fr.capacity()(typed), isNull, reason: typed);
      expect(Validators.parseInt(typed), value, reason: typed);
    }
    for (final typed in ['0', '100001', '1,000', '1 000', '1,5', '-5', 'abc']) {
      expect(fr.capacity()(typed), fr.l10n.validationIntInvalid, reason: typed);
    }
    expect(fr.capacity(minimum: 120)('100'), contains('120'));
    expect(fr.capacity(minimum: 120)('120'), isNull);
  });

  test('messages accordés au nombre (pluriels ICU)', () {
    expect(fr.quantity(2, max: 1), "Vous ne pouvez choisir qu'un billet.");
    expect(fr.quantity(3, max: 2), 'Choisissez entre 1 et 2 billets.');
    expect(en.quantity(2, max: 1), 'You can only choose 1 ticket.');
    expect(ar.quantity(2, max: 1), 'يمكنك اختيار تذكرة واحدة فقط.');
    expect(ar.quantity(3, max: 2), 'اختر تذكرة واحدة أو تذكرتين.');
    expect(ar.quantity(6, max: 5), contains('5 تذاكر'));
    // 3 à 10 : pluriel ; 11 à 99 : singulier ; centaines : singulier.
    expect(ar.capacity(minimum: 2)('1'), contains('تذكرتين'));
    expect(ar.capacity(minimum: 9)('5'), contains('9 تذاكر'));
    expect(ar.capacity(minimum: 97)('5'), contains('97 تذكرة'));
    expect(ar.maxLength(80)('ا' * 81), '80 حرفًا كحد أقصى.');
    expect(ar.maxLength(500)('ا' * 501), '500 حرف كحد أقصى.');
    expect(ar.maxLength(1500)('ا' * 1501), '1500 حرف كحد أقصى.');
  });

  test('lien https et coordonnées', () {
    expect(fr.httpsUrl('http://exemple.tn/a.jpg'), contains('https'));
    expect(fr.httpsUrl('https://exemple.tn/a.jpg'), isNull);
    expect(fr.latitude('36.8'), isNull);
    expect(fr.latitude('120'), isNotNull);
    expect(fr.longitude('-200'), isNotNull);
    expect(ar.latitude('٣٥٫٨٣٤'), isNull);
    expect(Validators.parsePrice('٣٥٫٨٣٤'), 35.834);
    for (final (typed, valid) in [
      ('', true),
      ('-90', true),
      ('90', true),
      ('90,1', false),
      ('nord', false),
    ]) {
      expect(fr.latitude(typed) == null, valid, reason: typed);
    }
  });

  test('événements de démonstration : modifiables sans rien corriger', () {
    final json = File('assets/data/demo_events.json').readAsStringSync();
    final events = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
    expect(events, isNotEmpty);
    for (final map in events) {
      final event = Event.fromMap(map['id'] as String, map);
      final errors = [
        for (final text in event.title.values) fr.maxLength(80)(text),
        for (final text in event.description.values) fr.maxLength(1500)(text),
        fr.maxLength(80, isRequired: true)(event.title['fr']),
        fr.maxLength(1500, isRequired: true)(event.description['fr']),
        fr.maxLength(80, isRequired: true)(event.venue),
        fr.maxLength(40, isRequired: true)(event.city),
        fr.maxLength(60, isRequired: true)(event.organizer),
        fr.maxLength(60)(event.artist),
        fr.httpsUrl(event.imageUrl),
        fr.latitude('${event.latitude}'),
        fr.longitude('${event.longitude}'),
        for (final tier in event.tiers) ...[
          fr.price('${tier.price}'),
          fr.capacity(minimum: tier.sold)('${tier.capacity}'),
        ],
      ];
      expect(errors.nonNulls, isEmpty, reason: event.id);
    }
  });

  test('quantité de billets', () {
    expect(fr.quantity(0, max: 10), isNotNull);
    expect(fr.quantity(11, max: 10), isNotNull);
    expect(fr.quantity(3, max: 10), isNull);
  });
}
