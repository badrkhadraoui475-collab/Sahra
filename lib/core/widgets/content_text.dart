import 'package:flutter/material.dart';

import '../utils/bidi.dart';

/// Titre ou nom qui n'est pas forcément dans la langue de l'interface (voir
/// [contentDirection]) : il se lit dans son propre sens, mais reste aligné
/// comme les textes voisins.
class ContentText extends StatelessWidget {
  const ContentText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;

  /// Par défaut, le côté où commence l'interface.
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      text,
      textDirection: contentDirection(context, text),
      textAlign: textAlign ?? (rtl ? TextAlign.right : TextAlign.left),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
