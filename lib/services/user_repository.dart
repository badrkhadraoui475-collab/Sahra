import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Profils utilisateurs dans Cloud Firestore (`users/{uid}`).
class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  Stream<AppUser?> watch(String uid) => _doc(uid).snapshots().map(
    (snapshot) => snapshot.exists ? AppUser.fromFirestore(snapshot) : null,
  );

  /// Crée le profil à la première connexion (e-mail ou Google).
  /// Le rôle est toujours `user` : les règles Firestore refusent tout autre
  /// valeur écrite par le client.
  Future<void> ensureProfile(
    User user, {
    String? displayName,
    String? phone,
    String? locale,
  }) async {
    final ref = _doc(user.uid);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      await ref.set({
        'displayName': displayName ?? user.displayName ?? '',
        'email': user.email ?? '',
        'phone': phone,
        'city': null,
        'photoUrl': user.photoURL,
        'role': 'user',
        'locale': locale,
        'fcmTokens': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
      return;
    }
    final updates = <String, Object?>{
      'lastLoginAt': FieldValue.serverTimestamp(),
    };
    if (snapshot.data()?['photoUrl'] == null && user.photoURL != null) {
      updates['photoUrl'] = user.photoURL;
    }
    if (locale != null) updates['locale'] = locale;
    await ref.update(updates);
  }

  Future<void> updateProfile(
    String uid, {
    required String displayName,
    String? phone,
    String? city,
  }) {
    return _doc(uid).update({
      'displayName': displayName.trim(),
      'phone': (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
      'city': city,
    });
  }

  Future<void> setLocale(String uid, String locale) =>
      _doc(uid).update({'locale': locale});

  /// Nombre maximal de jetons FCM par compte (limite des règles Firestore).
  static const maxFcmTokens = 10;

  /// Enregistre le jeton FCM de cet appareil. Si la liste est pleine
  /// (anciens appareils, réinstallations), les règles refusent l'ajout : on
  /// réécrit alors la liste en ne gardant que les jetons les plus récents.
  Future<void> addFcmToken(String uid, String token) async {
    try {
      await _doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      final current = (await _doc(uid).get()).data()?['fcmTokens'];
      await _doc(uid).update({'fcmTokens': withFcmToken(current, token)});
    }
  }

  /// Liste [current] avec [token] en dernier (le plus récent), sans doublon
  /// et limitée à [maxFcmTokens] : les plus anciens sont retirés.
  static List<String> withFcmToken(Object? current, String token) {
    final others = [
      if (current is List)
        for (final value in current)
          if (value is String && value.isNotEmpty && value != token) value,
    ];
    final kept = others.length < maxFcmTokens
        ? others
        : others.sublist(others.length - (maxFcmTokens - 1));
    return [...kept, token];
  }

  Future<void> removeFcmToken(String uid, String token) => _doc(uid).update({
    'fcmTokens': FieldValue.arrayRemove([token]),
  });
}
