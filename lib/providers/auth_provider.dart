import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/user_repository.dart';

enum AuthStatus { unknown, signedOut, signedIn }

/// Session de l'utilisateur : Firebase Auth + profil Firestore + jeton FCM.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required UserRepository users,
    required NotificationService notifications,
  }) : _service = authService,
       _users = users,
       _notifications = notifications {
    _authSubscription = _service.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _service;
  final UserRepository _users;
  final NotificationService _notifications;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<AppUser?>? _profileSubscription;
  StreamSubscription<String>? _tokenSubscription;

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  AppUser? _profile;
  bool _busy = false;
  bool _signingOut = false;
  String? _fcmToken;
  String? _bootstrappedUid;

  /// Nom et téléphone saisis à l'inscription, écrits dans le profil dès que
  /// Firebase signale le nouvel utilisateur.
  ({String name, String? phone})? _pendingProfile;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get uid => _user?.uid;
  AppUser? get profile => _profile;
  bool get isAdmin => _profile?.isAdmin ?? false;
  bool get busy => _busy;

  String get displayName {
    final fromProfile = _profile?.displayName ?? '';
    if (fromProfile.isNotEmpty) return fromProfile;
    return _user?.displayName ?? '';
  }

  String get firstName {
    final name = displayName.trim();
    return name.isEmpty ? '' : name.split(RegExp(r'\s+')).first;
  }

  String get email => _user?.email ?? _profile?.email ?? '';

  Future<void> _onAuthChanged(User? user) async {
    final previous = _user;
    _user = user;
    await _profileSubscription?.cancel();
    _profileSubscription = null;
    _profile = null;

    if (user == null) {
      _status = AuthStatus.signedOut;
      _bootstrappedUid = null;
      // Fin de session, demandée ou non (compte désactivé, session révoquée) :
      // la saisie d'une inscription inachevée et les notifications affichées
      // appartiennent au compte précédent, le suivant n'en hérite pas.
      if (previous != null) {
        _pendingProfile = null;
        unawaited(_notifications.clearSession());
      }
      notifyListeners();
      return;
    }

    _signingOut = false;
    _status = AuthStatus.signedIn;
    _profileSubscription = _users.watch(user.uid).listen((profile) {
      _profile = profile;
      notifyListeners();
    }, onError: (Object error) => debugPrint('Profil indisponible : $error'));
    notifyListeners();
    unawaited(_bootstrap(user));
  }

  /// Après chaque connexion : messagerie (écouteurs, appui sur une
  /// notification), puis profil Firestore et enregistrement du jeton FCM
  /// (utilisé par les Cloud Functions pour envoyer les notifications).
  Future<void> _bootstrap(User user) async {
    if (_bootstrappedUid == user.uid) return;
    _bootstrappedUid = user.uid;
    final pending = _pendingProfile;
    _pendingProfile = null;

    // 1. Ni réseau ni profil nécessaires : hors ligne, l'appui sur un rappel
    // ouvre le billet dès le démarrage. Pas d'attente : la réponse du système
    // ou de l'utilisateur (permission) ne doit pas retarder le profil.
    unawaited(
      _notifications.startMessaging().catchError(
        (Object error) => debugPrint('Messagerie non démarrée : $error'),
      ),
    );
    _tokenSubscription ??= _notifications.onTokenRefresh.listen((token) {
      final currentUid = _user?.uid;
      if (currentUid == null) return;
      _fcmToken = token;
      unawaited(
        _users
            .addFcmToken(currentUid, token)
            .catchError(
              (Object error) => debugPrint('Jeton FCM non enregistré : $error'),
            ),
      );
    });

    // 2. Hors ligne, une écriture Firestore n'est acquittée qu'au retour du
    // réseau : cette étape peut attendre sans rien bloquer d'autre. Le profil
    // doit exister avant l'ajout du jeton (update).
    try {
      await _users.ensureProfile(
        user,
        displayName: pending?.name,
        phone: pending?.phone,
        locale: Intl.defaultLocale,
      );
      if (_user?.uid != user.uid) return; // Déconnecté entre-temps.
      final token = await _notifications.getToken();
      if (token != null && _user?.uid == user.uid) {
        _fcmToken = token;
        await _users.addFcmToken(user.uid, token);
      }
    } catch (error) {
      debugPrint('Initialisation du compte incomplète : $error');
      // Profil absent du cache hors ligne, par exemple : nouvel essai au
      // retour du réseau (retryBootstrap) ou à la prochaine connexion.
      if (_bootstrappedUid == user.uid && _user?.uid == user.uid) {
        _bootstrappedUid = null;
        _pendingProfile ??= pending;
      }
    }
  }

  /// Retour du réseau : termine l'initialisation du compte si elle a échoué.
  void retryBootstrap() {
    final current = _user;
    if (current != null && _bootstrappedUid == null) {
      unawaited(_bootstrap(current));
    }
  }

  Future<void> signIn(String email, String password) =>
      _run(() => _service.signInWithEmail(email, password));

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) {
    _pendingProfile = (name: name.trim(), phone: phone);
    return _run(
      () => _service.register(name: name, email: email, password: password),
    );
  }

  Future<void> signInWithGoogle() => _run(_service.signInWithGoogle);

  Future<void> sendPasswordReset(String email) =>
      _run(() => _service.sendPasswordReset(email));

  Future<void> updateProfile({
    required String displayName,
    String? phone,
    String? city,
  }) {
    return _run(() async {
      final current = _user;
      if (current == null) return;
      // Appliquée tout de suite au cache local (le profil affiché suit) et
      // synchronisée au retour du réseau : hors ligne, Firestore ne
      // l'acquitte qu'à ce moment-là, on ne l'attend donc pas.
      unawaited(
        _users
            .updateProfile(
              current.uid,
              displayName: displayName,
              phone: phone,
              city: city,
            )
            .catchError(
              (Object error) => debugPrint('Profil non synchronisé : $error'),
            ),
      );
      // Nom du compte Firebase Auth : secondaire, l'application lit d'abord
      // le profil Firestore.
      await _bounded(
        current.updateDisplayName(displayName.trim()),
        'Nom Firebase Auth non mis à jour',
        limit: const Duration(seconds: 8),
      );
    });
  }

  /// Langue utilisée par le serveur pour traduire les notifications.
  Future<void> saveLocale(String languageCode) async {
    final currentUid = uid;
    if (currentUid == null) return;
    try {
      await _users.setLocale(currentUid, languageCode);
    } catch (error) {
      debugPrint('Langue non enregistrée : $error');
    }
  }

  /// Déconnexion demandée par l'utilisateur (de l'appel jusqu'à la connexion
  /// suivante) : la coquille ne l'annonce pas comme une session expirée.
  bool get signedOutByUser => _signingOut;

  /// Aboutit toujours, même hors ligne : le retrait du jeton FCM (écriture
  /// Firestore acquittée au retour du réseau seulement) et son invalidation
  /// sont bornés à quelques secondes, en parallèle. Les notifications
  /// affichées sont retirées par [_onAuthChanged].
  Future<void> signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    final currentUid = uid;
    final token = _fcmToken;
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
    _fcmToken = null;
    await Future.wait([
      // Hors ligne, l'écriture reste en file et part à la prochaine
      // connexion de ce compte. deleteToken() invalide aussi le jeton (sinon
      // nouvel essai avant le jeton du compte suivant) : le serveur le purge
      // alors au prochain envoi.
      if (currentUid != null && token != null)
        _bounded(
          _users.removeFcmToken(currentUid, token),
          'Jeton FCM non retiré du profil',
        ),
      _notifications.deleteToken(),
    ]);
    try {
      await _service.signOut();
    } catch (_) {
      _signingOut = false;
      rethrow;
    }
  }

  /// Attend [task] au plus [limit] ; un échec ou un délai dépassé est
  /// seulement journalisé.
  static Future<void> _bounded(
    Future<void> task,
    String label, {
    Duration limit = const Duration(seconds: 3),
  }) async {
    try {
      await task.timeout(limit);
    } catch (error) {
      debugPrint('$label : $error');
    }
  }

  Future<T> _run<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } catch (_) {
      _pendingProfile = null;
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    _tokenSubscription?.cancel();
    super.dispose();
  }
}
