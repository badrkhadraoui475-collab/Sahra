import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/core/theme/app_theme.dart';
import 'package:sahra/core/utils/bidi.dart';
import 'package:sahra/core/utils/formatters.dart';
import 'package:sahra/core/widgets/content_text.dart';
import 'package:sahra/core/widgets/event_widgets.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/booking.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/screens/booking/booking_widgets.dart';
import 'package:sahra/screens/tickets/ticket_widgets.dart';

final _ar = lookupAppLocalizations(const Locale('ar'));

/// 23 h 30 UTC le vendredi 10 juillet : 0 h 30 le samedi 11 à Tunis.
final _start = DateTime.utc(2026, 7, 10, 23, 30);

/// Titre sans traduction arabe : le titre français le remplace.
const _title = 'Prêts à danser ?';

final _event = Event(
  id: 'soiree',
  title: const {'fr': _title},
  description: const {},
  category: EventCategory.concert,
  city: 'Gabès',
  venue: 'Théâtre municipal',
  startDate: _start,
  imageUrl: '',
  tickets: const {
    'vip': TicketTier(id: 'vip', price: 120, capacity: 10, sold: 0),
  },
);

final _booking = Booking.fromMap('ab12cd34', {
  'status': 'confirmed',
  'eventTitle': {'fr': _title},
  'eventDate': _start.millisecondsSinceEpoch,
  'venue': 'Théâtre municipal',
  'city': 'Gabès',
  'tierId': 'vip',
  'quantity': 2,
  'total': 240,
});

Future<void> _show(WidgetTester tester, String language, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      // Le vrai thème télécharge ses polices : seules ses couleurs servent.
      theme: ThemeData(extensions: const [SahraColors.light]),
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

/// Place à l'écran de la première occurrence de [part] dans le texte [text].
Rect _place(WidgetTester tester, String text, String part) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final start = text.indexOf(part);
  return paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: start, extentOffset: start + part.length),
      )
      .single
      .toRect();
}

void main() {
  testWidgets(
    "titre sans traduction : lu dans son sens, aligné comme l'écran",
    (tester) async {
      await _show(
        tester,
        'ar',
        const SizedBox(width: 400, child: ContentText(_title)),
      );
      final question = _place(tester, _title, '?');
      expect(question.left, greaterThan(_place(tester, _title, 'Prêts').left));
      expect(question.right, closeTo(400, 1));

      const arabic = 'مستعدون للرقص؟';
      await _show(
        tester,
        'fr',
        const SizedBox(width: 400, child: ContentText(arabic)),
      );
      final mark = _place(tester, arabic, '؟');
      expect(mark.right, lessThan(_place(tester, arabic, 'مستعدون').right));
      expect(mark.left, closeTo(0, 1));
    },
  );

  testWidgets("sens d'un contenu : début du texte, puis majorité des mots", (
    tester,
  ) async {
    for (final (language, text, expected) in [
      ('ar', _title, TextDirection.ltr),
      ('ar', 'دربي Espérance - Club Africain', TextDirection.rtl),
      ('ar', '- VIP: مقعد في الصف الأول', TextDirection.rtl),
      ('ar', '21:30', TextDirection.rtl),
      ('fr', _title, TextDirection.ltr),
      ('fr', 'Soirée « تحية إلى فيروز »', TextDirection.ltr),
      ('fr', 'تحية إلى فيروز', TextDirection.rtl),
      ('fr', '21:30', TextDirection.ltr),
    ]) {
      late TextDirection direction;
      await _show(
        tester,
        language,
        Builder(
          builder: (context) {
            direction = contentDirection(context, text);
            return const SizedBox();
          },
        ),
      );
      expect(direction, expected, reason: '$language : $text');
    }
  });

  testWidgets('arabe : éléments, signe moins et adresse à leur place', (
    tester,
  ) async {
    late String line;
    await _show(
      tester,
      'ar',
      Builder(
        builder: (context) {
          line = Formatters.list(context, [
            _ar.ticketCount(2),
            _ar.tierVip,
            '',
            Formatters.price(context, 120),
          ]);
          return Text(line);
        },
      ),
    );
    expect(line, 'تذكرتان، \u2068VIP\u2069، 120 د.ت');
    final vip = _place(tester, line, 'VIP');
    expect(vip.right, lessThan(_place(tester, line, 'تذكرتان').left));
    expect(vip.left, greaterThan(_place(tester, line, '120').right));

    for (final (text, left, right) in [
      (_ar.validationLatitude, '-', '90'),
      (_ar.validationLongitude, '-', '180'),
      (_ar.validationUrlInvalid, 'https', '://'),
    ]) {
      await _show(tester, 'ar', Text(text));
      expect(
        _place(tester, text, left).right,
        lessThanOrEqualTo(_place(tester, text, right).left),
        reason: text,
      );
    }
  });

  testWidgets('événement et billets : heure de Tunis, ville et virgules de la '
      'langue', (tester) async {
    for (final (language, day, city, comma) in [
      ('fr', 'sam. 11 juil.', 'Gabès', ', '),
      ('en', 'Sat, Jul 11', 'Gabes', ', '),
      ('ar', 'السبت، 11 يوليو', 'قابس', '، '),
    ]) {
      final l10n = lookupAppLocalizations(Locale(language));
      final venue = language == 'ar'
          ? '\u2068${_event.venue}\u2069'
          : _event.venue;
      final tickets = [
        l10n.ticketCount(2),
        if (language == 'ar') '\u2068VIP\u2069' else 'VIP',
      ].join(comma);
      final cards = <(Widget, List<String>)>[
        (
          CompactEventCard(event: _event, heroTag: 'a', onTap: () {}),
          ['$day$comma$city'],
        ),
        (BookingEventSummary(event: _event), ['$venue$comma$city']),
        (
          TicketListCard(booking: _booking, heroTag: 'a', onTap: () {}),
          ['$day${comma}00:30', city, tickets],
        ),
        (TicketCard(booking: _booking), [day, '00:30', '$venue$comma$city']),
      ];
      for (final (card, lines) in cards) {
        await _show(tester, language, card);
        for (final line in [_title, ...lines]) {
          expect(find.text(line), findsOne, reason: '$language : $card');
        }
        final texts = tester
            .widgetList<RichText>(find.byType(RichText))
            .map((widget) => widget.text.toPlainText());
        if (language == 'ar') expect(texts.join(), isNot(contains(',')));
      }
      // Récapitulatif de la réservation : date complète, puis heure.
      await _show(tester, language, BookingEventSummary(event: _event));
      expect(find.textContaining('${comma}00:30'), findsOne);
    }
  });

  test('aucune place, aucun album, aucun billet : ni « 0 » ni singulier', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final plural in [
        l10n.seatsLeft,
        l10n.artistAlbums,
        l10n.ticketCount,
      ]) {
        expect(plural(0), isNot(matches(RegExp(r'\d'))), reason: '$locale');
        expect(plural(0), isNot(plural(1)), reason: '$locale');
        expect(plural(5), contains('5'), reason: '$locale');
      }
    }
    final fr = lookupAppLocalizations(const Locale('fr'));
    expect(
      [
        for (final count in [0, 1, 2]) fr.artistAlbums(count),
      ],
      ['aucun album', '1 album', '2 albums'],
    );
  });

  test('textes arabes : ponctuation arabe, isolats fermés', () {
    final arb =
        jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync())
            as Map<String, dynamic>;
    for (final MapEntry(:key, value: text as String) in arb.entries) {
      // « {count, plural, … » : syntaxe ICU, pas du texte.
      final visible = text.replaceAll(RegExp(r'\{\w+, plural,'), '');
      expect(visible, isNot(matches(RegExp('[,;?]'))), reason: key);
      expect(
        RegExp('[\u2066-\u2068]').allMatches(text).length,
        '\u2069'.allMatches(text).length,
        reason: key,
      );
    }
  });
}
