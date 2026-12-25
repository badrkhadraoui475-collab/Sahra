import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// Sens d'écriture d'un contenu dont la langue peut ne pas être celle de
/// l'interface : traduction absente, nom d'artiste, réponse de l'assistant.
/// Avec le sens de l'interface arabe, le « ? » final d'un titre français
/// passerait en tête.
///
/// Un texte qui commence dans le sens de l'interface le garde, même s'il cite
/// beaucoup de noms de l'autre écriture ; sinon, la majorité des mots décide.
TextDirection contentDirection(BuildContext context, String text) {
  final ambient = Directionality.of(context);
  final startsLikeInterface = ambient == TextDirection.rtl
      ? Bidi.startsWithRtl(text)
      : Bidi.startsWithLtr(text);
  // Ni lettre latine ni lettre arabe (« 21:30 ») : rien à décider.
  final neutral = !Bidi.hasAnyLtr(text) && !Bidi.hasAnyRtl(text);
  if (startsLikeInterface || neutral) return ambient;
  return Bidi.detectRtlDirectionality(text)
      ? TextDirection.rtl
      : TextDirection.ltr;
}

/// [text] à insérer dans une phrase ou une liste de l'interface. Écrit dans
/// l'autre sens, il est isolé (FSI … PDI) : sa ponctuation reste à sa place et
/// les nombres voisins ne sont pas déplacés (« VIP، 120 د.ت »).
String isolate(BuildContext context, String text) =>
    contentDirection(context, text) == Directionality.of(context)
    ? text
    : '\u2068$text\u2069';
