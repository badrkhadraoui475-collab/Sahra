import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Champ de téléphone tunisien (inscription, réservation, profil).
///
/// Un numéro se lit toujours de gauche à droite, même en arabe :
/// « +216 22 123 456 ». La saisie et l'exemple sont donc en LTR, et
/// l'indicatif reste à gauche du numéro. En RTL, le `prefix` de
/// l'InputDecorator se placerait à droite (« 22 123 456 +216 ») : il passe
/// en `suffix`, qui est alors à gauche. Le libellé, l'icône et le message
/// d'erreur gardent le sens de la langue.
class PhoneFormField extends StatelessWidget {
  const PhoneFormField({
    super.key,
    required this.controller,
    required this.validator,
    this.textInputAction,
    this.autofillHints,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const countryCode = Text('+216 ', textDirection: TextDirection.ltr);
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      textDirection: TextDirection.ltr,
      decoration: InputDecoration(
        labelText: l10n.phoneLabel,
        hintText: l10n.phoneHint,
        hintTextDirection: TextDirection.ltr,
        prefixIcon: const Icon(Icons.phone_outlined),
        prefix: rtl ? null : countryCode,
        suffix: rtl ? countryCode : null,
      ),
      validator: validator,
    );
  }
}
