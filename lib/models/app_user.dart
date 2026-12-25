import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils/dates.dart';

/// Profil utilisateur stocké dans `users/{uid}`.
class AppUser {
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phone,
    this.city,
    this.photoUrl,
    this.role = 'user',
    this.locale,
    this.createdAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final String? phone;
  final String? city;
  final String? photoUrl;

  /// `user` ou `admin` (organisateur). Le rôle ne peut être modifié que
  /// depuis la console Firebase : les règles Firestore l'interdisent au client.
  final String role;

  /// Langue choisie, utilisée par les Cloud Functions pour traduire les
  /// notifications push.
  final String? locale;
  final DateTime? createdAt;

  bool get isAdmin => role == 'admin';

  String get firstName {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return email.isEmpty ? '?' : email[0].toUpperCase();
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? const {};
    return AppUser(
      uid: doc.id,
      displayName: map['displayName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String?,
      city: map['city'] as String?,
      photoUrl: map['photoUrl'] as String?,
      role: map['role'] as String? ?? 'user',
      locale: map['locale'] as String?,
      createdAt: parseDate(map['createdAt']),
    );
  }

  AppUser copyWith({String? displayName, String? phone, String? city}) {
    return AppUser(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      photoUrl: photoUrl,
      role: role,
      locale: locale,
      createdAt: createdAt,
    );
  }
}
