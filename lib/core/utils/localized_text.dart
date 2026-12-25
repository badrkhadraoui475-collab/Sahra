/// Textes saisis en plusieurs langues (titre et description d'un événement).
///
/// Stockés dans Firestore sous la forme `{"fr": "...", "en": "...", "ar": "..."}`.
abstract final class LocalizedText {
  static const supported = ['fr', 'en', 'ar'];

  /// Renvoie le texte dans [languageCode], sinon la première traduction
  /// disponible (français, anglais puis arabe).
  static String resolve(Map<String, String> values, String languageCode) {
    final direct = values[languageCode];
    if (direct != null && direct.trim().isNotEmpty) return direct;
    for (final code in supported) {
      final value = values[code];
      if (value != null && value.trim().isNotEmpty) return value;
    }
    for (final value in values.values) {
      if (value.trim().isNotEmpty) return value;
    }
    return '';
  }

  /// Accepte une chaîne simple (considérée comme du français) ou une map.
  static Map<String, String> fromDynamic(Object? raw) {
    if (raw is String) return {'fr': raw};
    if (raw is Map) {
      return {
        for (final entry in raw.entries)
          if (entry.value is String)
            entry.key.toString(): entry.value as String,
      };
    }
    return const {};
  }

  /// Supprime les traductions vides avant l'enregistrement.
  static Map<String, String> clean(Map<String, String> values) => {
    for (final entry in values.entries)
      if (entry.value.trim().isNotEmpty) entry.key: entry.value.trim(),
  };
}
