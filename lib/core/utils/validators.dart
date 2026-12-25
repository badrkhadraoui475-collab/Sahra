import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Validateurs des `TextFormField`, avec des messages traduits.
///
/// Usage : `validator: Validators.of(context).email`.
class Validators {
  Validators(AppLocalizations l10n) : _l10n = (() => l10n);

  /// La langue est relue à chaque validation : si elle change alors que des
  /// erreurs sont affichées (menu de la connexion), les messages suivent.
  Validators.of(BuildContext context)
    : _l10n = (() => AppLocalizations.of(context));

  final AppLocalizations Function() _l10n;

  AppLocalizations get l10n => _l10n();

  static final _emailPattern = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$",
  );

  /// Numéros tunisiens : 8 chiffres commençant par 2, 3, 4, 5, 7 ou 9,
  /// avec préfixe +216 ou 00216 facultatif.
  static final _tunisianPhone = RegExp(r'^(?:\+216|00216)?[234579]\d{7}$');

  static final _easternDigit = RegExp('[\u0660-\u0669\u06F0-\u06F9]');

  /// Un chiffre, quelle que soit son écriture (0-9, ٠-٩, ۰-۹…).
  static final _anyDigit = RegExp(r'\p{Nd}', unicode: true);

  /// Séparateur de milliers arabe « ٬ » et marques de direction invisibles
  /// (un numéro copié depuis les contacts en est souvent entouré).
  static final _ignoredInNumbers = RegExp(
    '[\u066C\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]',
  );

  /// Chiffres arabes-indiens (٠-٩) ou persans (۰-۹) → chiffres ASCII, et
  /// séparateur décimal arabe « ٫ » → « . », comme les tapent les claviers
  /// arabes. À appliquer avant toute validation ou conversion d'un nombre.
  static String normalizeDigits(String value) => value
      .replaceAllMapped(_easternDigit, (match) {
        final code = match[0]!.codeUnitAt(0);
        return '${code >= 0x06F0 ? code - 0x06F0 : code - 0x0660}';
      })
      .replaceAll('\u066B', '.')
      .replaceAll(_ignoredInNumbers, '');

  /// Numéro sans espaces ni séparateurs, en chiffres ASCII : c'est la forme
  /// enregistrée et envoyée au serveur.
  static String normalizePhone(String value) =>
      normalizeDigits(value).replaceAll(RegExp(r'[\s.\-()]'), '');

  static bool _isBlank(String? value) => value == null || value.trim().isEmpty;

  String? required(String? value) =>
      _isBlank(value) ? l10n.validationRequired : null;

  String? email(String? value) {
    if (_isBlank(value)) return l10n.validationEmailRequired;
    if (!_emailPattern.hasMatch(value!.trim())) {
      return l10n.validationEmailInvalid;
    }
    return null;
  }

  /// Mot de passe à la connexion : on ne vérifie que la présence et la
  /// longueur minimale de Firebase (6).
  String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return l10n.validationPasswordRequired;
    if (value.length < 6) return l10n.validationPasswordLength(6);
    return null;
  }

  /// Mot de passe à l'inscription : 8 caractères, une majuscule, un chiffre.
  String? newPassword(String? value) {
    if (value == null || value.isEmpty) return l10n.validationPasswordRequired;
    if (value.length < 8) return l10n.validationPasswordLength(8);
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return l10n.validationPasswordUppercase;
    }
    if (!_anyDigit.hasMatch(value)) return l10n.validationPasswordDigit;
    return null;
  }

  String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) return l10n.validationRequired;
      if (value != original()) return l10n.validationPasswordMismatch;
      return null;
    };
  }

  String? fullName(String? value) {
    if (_isBlank(value)) return l10n.validationRequired;
    final trimmed = value!.trim();
    if (trimmed.length < 3) return l10n.validationNameShort;
    if (_anyDigit.hasMatch(trimmed)) return l10n.validationNameInvalid;
    if (trimmed.length > 60) return l10n.validationMaxLength(60);
    return null;
  }

  String? phone(String? value) {
    if (_isBlank(value)) return l10n.validationRequired;
    if (!_tunisianPhone.hasMatch(normalizePhone(value!))) {
      return l10n.validationPhoneInvalid;
    }
    return null;
  }

  String? optionalPhone(String? value) => _isBlank(value) ? null : phone(value);

  /// Case « conditions d'utilisation » de l'inscription.
  String? terms(bool? value) =>
      value == true ? null : l10n.validationTermsRequired;

  String? Function(String?) maxLength(int max, {bool isRequired = false}) {
    return (value) {
      if (isRequired && _isBlank(value)) return l10n.validationRequired;
      if (value != null && value.trim().length > max) {
        return l10n.validationMaxLength(max);
      }
      return null;
    };
  }

  /// Prix en dinars (ou coordonnée GPS), virgule ou point décimal, chiffres
  /// arabes acceptés. `null` si le texte n'est pas un nombre fini.
  static double? parsePrice(String? value) {
    if (value == null) return null;
    final parsed = double.tryParse(
      normalizeDigits(value).trim().replaceAll(',', '.'),
    );
    return parsed != null && parsed.isFinite ? parsed : null;
  }

  /// Entier (capacité), chiffres arabes acceptés. « 1,000 » ou « 1.000 »
  /// restent refusés : « 1,5 » ne doit pas devenir 15.
  static int? parseInt(String? value) {
    if (value == null) return null;
    return int.tryParse(normalizeDigits(value).trim());
  }

  /// Au plus deux décimales : « 1,500 » ou « 10.000 » (milliers ou
  /// millimes ?) est ambigu, il est refusé au lieu d'être deviné.
  static final _priceFormat = RegExp(r'^\d+([.,]\d{1,2})?$');

  String? price(String? value, {bool isRequired = true}) {
    if (_isBlank(value)) return isRequired ? l10n.validationRequired : null;
    final text = normalizeDigits(value!).trim();
    if (!_priceFormat.hasMatch(text)) return l10n.validationPriceInvalid;
    final parsed = parsePrice(text);
    if (parsed == null || parsed < 1 || parsed > 10000) {
      return l10n.validationPriceInvalid;
    }
    return null;
  }

  String? Function(String?) capacity({
    int minimum = 0,
    bool isRequired = true,
  }) {
    return (value) {
      if (_isBlank(value)) return isRequired ? l10n.validationRequired : null;
      final parsed = parseInt(value);
      if (parsed == null || parsed < 1 || parsed > 100000) {
        return l10n.validationIntInvalid;
      }
      if (parsed < minimum) return l10n.validationCapacityBelowSold(minimum);
      return null;
    };
  }

  String? httpsUrl(String? value) {
    if (_isBlank(value)) return l10n.validationRequired;
    final uri = Uri.tryParse(value!.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return l10n.validationUrlInvalid;
    }
    return null;
  }

  String? latitude(String? value) {
    if (_isBlank(value)) return null;
    final parsed = parsePrice(value);
    if (parsed == null || parsed < -90 || parsed > 90) {
      return l10n.validationLatitude;
    }
    return null;
  }

  String? longitude(String? value) {
    if (_isBlank(value)) return null;
    final parsed = parsePrice(value);
    if (parsed == null || parsed < -180 || parsed > 180) {
      return l10n.validationLongitude;
    }
    return null;
  }

  String? quantity(int? value, {required int max}) {
    if (value == null || value < 1 || value > max) {
      return l10n.validationQuantityRange(max);
    }
    return null;
  }

  String? futureDate(DateTime? value) {
    if (value == null) return l10n.validationDateRequired;
    if (value.isBefore(DateTime.now())) return l10n.validationDateFuture;
    return null;
  }
}

/// Valide tous les champs de [form] et amène le premier en erreur à l'écran :
/// hors de la partie visible, son message passerait inaperçu et le bouton
/// semblerait sans effet.
///
/// Seuls les champs montés sont validés : un formulaire se place dans un
/// `SingleChildScrollView`, jamais dans un `ListView`, qui démonte ceux qui
/// sont loin de l'écran.
bool validateForm(GlobalKey<FormState> form) {
  final invalid = form.currentState?.validateGranularly();
  if (invalid == null) return false;
  if (invalid.isEmpty) return true;
  // Les champs sont inscrits dans l'ordre du formulaire : le premier est le
  // plus haut.
  revealField(invalid.first);
  return false;
}

/// Fait défiler la page pour placer [field] au milieu de l'écran.
void revealField(FormFieldState<Object?> field) {
  Scrollable.ensureVisible(
    field.context,
    alignment: 0.5,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );
}

/// Robustesse d'un mot de passe, de 0 (vide) à 3 (fort).
int passwordStrength(String value) {
  if (value.isEmpty) return 0;
  var score = 0;
  if (value.length >= 8) score++;
  if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) {
    score++;
  }
  if (Validators._anyDigit.hasMatch(value)) score++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(value) && value.length >= 10) score++;
  return score.clamp(1, 3);
}
