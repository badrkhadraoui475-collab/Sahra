/// Lettres ramenées à une forme simple avant de comparer deux textes. En
/// Tunisie, « ڨ » note le « g » (« ڨابس » pour « قابس ») et « ڤ » le « v ».
final Map<int, String> _plainLetters = {
  for (final MapEntry(key: plain, value: variants) in const {
    'a': 'àáâãäå',
    'ae': 'æ',
    'c': 'ç',
    'e': 'èéêë',
    'i': 'ìíîï',
    'n': 'ñ',
    'o': 'òóôõöø',
    'oe': 'œ',
    'u': 'ùúûü',
    'y': 'ýÿ',
    'ا': 'أإآٱ',
    'ه': 'ة',
    'و': 'ؤ',
    'ي': 'ىئ',
    'ق': 'ڨ',
    'ف': 'ڤ',
    '': 'ء',
  }.entries)
    for (final rune in variants.runes) rune: plain,
  for (var digit = 0; digit < 10; digit++) ...{
    0x0660 + digit: '$digit',
    0x06F0 + digit: '$digit',
  },
};

/// Accents combinés, voyelles brèves et chadda arabes, tatweel et marques
/// invisibles : retirés sans couper le mot.
final _ignored = RegExp(r'[\p{M}\p{Cf}\u0640]', unicode: true);

/// Espaces, ponctuation, apostrophes et tirets : entre deux mots.
final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// Petits mots qui ne précisent rien : « concert à Tunis », « حفلة في تونس ».
final _stopWords =
    'a au aux d de des du en et l la le les and at for in of the في من و'
        .split(' ')
        .toSet();

/// Forme comparable d'un texte, pour une recherche où ni les majuscules, ni
/// les accents, ni les variantes d'écriture de l'arabe ne comptent :
/// « theatre » vaut « Théâtre », « جربه » vaut « جربة ».
String normalizeSearch(String text) {
  final plain = StringBuffer();
  for (final rune in text.toLowerCase().replaceAll(_ignored, '').runes) {
    plain.write(_plainLetters[rune] ?? String.fromCharCode(rune));
  }
  return plain.toString().replaceAll(_separators, ' ').trim();
}

/// Mots à chercher dans la saisie de l'utilisateur ; vide s'il n'y en a aucun.
List<String> searchTerms(String query) {
  final words = normalizeSearch(query).split(' ')
    ..removeWhere((word) => word.isEmpty);
  final useful = [
    for (final word in words)
      if (!_stopWords.contains(word)) word,
  ];
  return useful.isEmpty ? words : useful;
}

/// Vrai si chaque mot de [terms] figure dans [index], un texte déjà passé par
/// [normalizeSearch]. L'article arabe est facultatif : « الحفلات » trouve
/// « حفلات ».
bool matchesSearch(String index, List<String> terms) => terms.every(
  (term) =>
      index.contains(term) ||
      (term.length > 4 &&
          term.startsWith('ال') &&
          index.contains(term.substring(2))),
);
