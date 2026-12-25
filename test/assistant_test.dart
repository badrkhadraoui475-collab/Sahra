import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:sahra/core/utils/error_messages.dart';
import 'package:sahra/l10n/app_localizations.dart';
import 'package:sahra/models/chat_message.dart';
import 'package:sahra/models/event.dart';
import 'package:sahra/providers/assistant_provider.dart';
import 'package:sahra/providers/connectivity_provider.dart';
import 'package:sahra/providers/events_provider.dart';
import 'package:sahra/providers/favorites_provider.dart';
import 'package:sahra/providers/tickets_provider.dart';
import 'package:sahra/screens/assistant/assistant_screen.dart';
import 'package:sahra/services/ai_service.dart';
import 'package:sahra/services/api_client.dart';

/// Remplace le serveur : garde les requêtes, répond ce que dit [answer].
class _FakeAi implements AiService {
  final histories = <List<String>>[];
  final favorites = <List<String>>[];
  Stream<String> Function() answer = () => Stream.value("D'accord.");

  @override
  Stream<String> reply({
    required String message,
    required List<ChatTurn> history,
    required String languageCode,
    required List<String> favoriteCategories,
  }) {
    favorites.add(favoriteCategories);
    histories.add([
      for (final turn in history) '${turn.role.name} : ${turn.text}',
    ]);
    return answer();
  }
}

class _FakeAuth implements FirebaseAuth {
  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Réponse HTTP [status] dont le corps arrive en [chunks], puis [failure].
class _FakeHttp implements HttpClientAdapter {
  _FakeHttp(this.chunks, {this.status = 200, this.failure});

  final List<List<int>> chunks;
  final int status;
  final Object? failure;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    Stream<Uint8List> body() async* {
      for (final chunk in chunks) {
        yield Uint8List.fromList(chunk);
      }
      if (failure case final Object error) throw error;
    }

    return ResponseBody(body(), status);
  }

  @override
  void close({bool force = false}) {}
}

class _FakeEvents extends ChangeNotifier implements EventsProvider {
  @override
  List<Event> get upcoming => const [];

  @override
  List<Event> get viewedEvents => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFavorites extends ChangeNotifier implements FavoritesProvider {
  @override
  List<Event> get favorites => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTickets extends ChangeNotifier implements TicketsProvider {
  @override
  Set<String> get bookedEventIds => const {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeNetwork extends ChangeNotifier implements ConnectivityProvider {
  bool _online = true;

  @override
  bool get isOnline => _online;

  set online(bool value) {
    _online = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeAi ai;
  late AssistantProvider assistant;

  Future<void> send(String text, {String language = 'fr'}) => assistant.send(
    text,
    languageCode: language,
    favoriteCategories: const ['concert'],
  );

  setUpAll(initializeDateFormatting);
  setUp(() {
    ai = _FakeAi();
    assistant = AssistantProvider(ai);
  });

  test('chaque question part avec les échanges précédents', () async {
    ai.answer = () => Stream.fromIterable(['Rien ', 'pour ce soir.']);
    await send('Un concert ?');
    expect(ai.histories.last, isEmpty);
    expect(ai.favorites.last, ['concert']);
    await send('Et demain ?');
    expect(ai.histories.last, [
      'user : Un concert ?',
      'assistant : Rien pour ce soir.',
    ]);

    // Réponse vide : l'échange ne part pas avec la question suivante.
    ai.answer = () => Stream.value(' ');
    await send('Et lundi ?');
    await send('Et mardi ?');
    expect(ai.histories.last, hasLength(4));

    // Autre langue ou nouvelle conversation : historique vide.
    await send('Any concert?', language: 'en');
    expect(ai.histories.last, isEmpty);
    assistant.reset();
    await send('Any concert?', language: 'en');
    expect(ai.histories.last, isEmpty);
  });

  group('réponse en flux du serveur', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    late _FakeHttp http;

    Future<List<String>> ask(_FakeHttp adapter) {
      http = adapter;
      final dio = Dio(BaseOptions(baseUrl: 'https://exemple.test'))
        ..httpClientAdapter = adapter;
      return AiService(ApiClient(auth: _FakeAuth(), dio: dio))
          .reply(
            message: 'Et demain ?',
            history: const [
              (role: ChatRole.user, text: 'Un concert ?'),
              (role: ChatRole.assistant, text: 'Le jazz [[event:jazz]].'),
            ],
            languageCode: 'ar',
            favoriteCategories: const ['sport'],
          )
          .toList();
    }

    /// Octets coupés un par un, donc au milieu des lettres arabes.
    List<List<int>> split(String text) => [
      for (final byte in utf8.encode(text)) [byte],
    ];

    test('morceaux dans l\'ordre, question complète', () async {
      final texts = await ask(
        _FakeHttp(
          split(
            'data: {"text":"سهرة "}\n\ndata: {"text":"جاز"}\n\n'
            'data: {"done":true}\n\n',
          ),
        ),
      );
      expect(texts, ['سهرة ', 'جاز']);
      expect(http.request!.data, {
        'message': 'Et demain ?',
        'history': [
          {'role': 'user', 'text': 'Un concert ?'},
          {'role': 'assistant', 'text': 'Le jazz [[event:jazz]].'},
        ],
        'language': 'ar',
        'favoriteCategories': ['sport'],
      });
    });

    Future<String> messageOf(_FakeHttp adapter) async {
      try {
        await ask(adapter);
      } catch (error) {
        return describeAssistantError(l10n, error);
      }
      return 'aucune erreur';
    }

    test('refus du serveur : le message dit pourquoi', () async {
      for (final (status, code, message) in [
        (429, 'assistant_quota', l10n.assistantErrorQuota),
        (503, 'assistant_not_configured', l10n.assistantErrorNotEnabled),
        (502, 'assistant_unavailable', l10n.assistantError),
      ]) {
        final body = split('{"error":"$code"}');
        expect(await messageOf(_FakeHttp(body, status: status)), message);
      }
      // Fonction pas encore déployée : page HTML de Google, sans code.
      final html = split('<html>404</html>');
      expect(
        await messageOf(_FakeHttp(html, status: 404)),
        l10n.assistantErrorNotEnabled,
      );
    });

    test('réponse coupée : jamais prise pour une réponse complète', () async {
      final start = split('data: {"text":"Essayez "}\n\n');
      expect(await messageOf(_FakeHttp(start)), l10n.errorNetwork);
      expect(
        await messageOf(
          _FakeHttp(start, failure: const SocketException('coupé')),
        ),
        l10n.errorNetwork,
      );
      expect(
        await messageOf(
          _FakeHttp([
            ...start,
            ...split('data: {"error":"assistant_blocked"}\n\n'),
          ]),
        ),
        l10n.assistantError,
      );
    });
  });

  test('« Réessayer » ne perd pas la question', () async {
    await send('Un concert ?');
    ai.answer = () => Stream.error(TimeoutException('réseau'));
    await send('Et demain ?');
    final failed = assistant.messages.last;
    expect(failed.isError, isTrue);
    expect(assistant.errorOf(failed.id), isA<TimeoutException>());

    // Pendant une autre réponse, la question en erreur reste affichée.
    final reply = StreamController<String>();
    ai.answer = () => reply.stream;
    final sending = send('Et samedi ?');
    expect(assistant.takeFailedPrompt(failed.id), isNull);
    expect(assistant.messages, hasLength(6));
    reply.add('Oui.');
    await reply.close();
    await sending;

    // Ensuite, elle est retirée pour être renvoyée.
    expect(assistant.takeFailedPrompt(failed.id), 'Et demain ?');
    expect(assistant.errorOf(failed.id), isNull);
    expect(
      [for (final message in assistant.messages) message.text],
      ['Un concert ?', "D'accord.", 'Et samedi ?', 'Oui.'],
    );
    // Une réponse réussie ne peut pas être retirée ainsi.
    expect(assistant.takeFailedPrompt(assistant.messages.last.id), isNull);

    // L'échange en erreur n'est pas dans l'historique, les autres y restent.
    ai.answer = () => Stream.value('Voici.');
    await send('Et demain ?');
    expect(ai.histories.last, [
      'user : Un concert ?',
      "assistant : D'accord.",
      'user : Et samedi ?',
      'assistant : Oui.',
    ]);
  });

  testWidgets('bouton « Réessayer » inactif pendant un envoi et hors ligne', (
    tester,
  ) async {
    final network = _FakeNetwork();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<EventsProvider>(create: (_) => _FakeEvents()),
          ChangeNotifierProvider<FavoritesProvider>(
            create: (_) => _FakeFavorites(),
          ),
          ChangeNotifierProvider<TicketsProvider>(
            create: (_) => _FakeTickets(),
          ),
          ChangeNotifierProvider<ConnectivityProvider>.value(value: network),
          ChangeNotifierProvider.value(value: assistant),
        ],
        child: const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AssistantScreen(),
        ),
      ),
    );
    // Pas de pumpAndSettle : l'animation « réfléchit » tourne sans fin.
    Future<void> settle() async {
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> ask(String text) async {
      await tester.enterText(find.byType(TextFormField), text);
      await tester.tap(find.byTooltip('Envoyer'));
      await settle();
    }

    bool retryEnabled() => tester
        .widget<TextButton>(
          find.ancestor(
            of: find.text('Réessayer'),
            matching: find.bySubtype<TextButton>(),
          ),
        )
        .enabled;

    ai.answer = () => Stream.error(TimeoutException('réseau'));
    await ask('Et demain ?');
    expect(retryEnabled(), isTrue);

    final reply = StreamController<String>();
    ai.answer = () => reply.stream;
    await ask('Et samedi ?');
    expect(retryEnabled(), isFalse);
    reply.add('Oui.');
    unawaited(reply.close());
    await settle();
    expect(retryEnabled(), isTrue);

    network.online = false;
    await settle();
    expect(retryEnabled(), isFalse);
    network.online = true;
    await settle();

    // Renvoyée en bas de la conversation, sans l'erreur.
    ai.answer = () => Stream.value('Voici.');
    await tester.tap(find.text('Réessayer'));
    await settle();
    expect(find.text('Réessayer'), findsNothing);
    expect(
      [for (final message in assistant.messages) message.text],
      ['Et samedi ?', 'Oui.', 'Et demain ?', 'Voici.'],
    );
  });

  test('conversation effacée pendant une réponse : rien ne reste', () async {
    final reply = StreamController<String>();
    ai.answer = () => reply.stream;
    final sending = send('Mon secret');
    // Déconnexion pendant la réponse, puis autre compte.
    assistant.reset();
    reply.add('Entendu.');
    await reply.close();
    await sending;
    expect(assistant.messages, isEmpty);

    ai.answer = () => Stream.value('Bonsoir.');
    await send('Bonsoir');
    expect(ai.histories.last, isEmpty);
  });
}
