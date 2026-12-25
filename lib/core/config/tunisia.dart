import '../utils/search.dart';

/// Les 24 gouvernorats tunisiens (listes déroulantes de ville).
const tunisianGovernorates = [
  'Tunis',
  'Ariana',
  'Ben Arous',
  'Manouba',
  'Nabeul',
  'Zaghouan',
  'Bizerte',
  'Béja',
  'Jendouba',
  'Le Kef',
  'Siliana',
  'Sousse',
  'Monastir',
  'Mahdia',
  'Sfax',
  'Kairouan',
  'Kasserine',
  'Sidi Bouzid',
  'Gabès',
  'Médenine',
  'Tataouine',
  'Gafsa',
  'Tozeur',
  'Kébili',
];

/// Nom arabe des gouvernorats et des principales villes. La clé est le nom
/// français : c'est lui qui est enregistré (événements, réservations, profils),
/// les autres ne servent qu'à l'affichage et à la recherche.
const _arabicNames = {
  'Tunis': 'تونس',
  'Ariana': 'أريانة',
  'Ben Arous': 'بن عروس',
  'Manouba': 'منوبة',
  'Nabeul': 'نابل',
  'Zaghouan': 'زغوان',
  'Bizerte': 'بنزرت',
  'Béja': 'باجة',
  'Jendouba': 'جندوبة',
  'Le Kef': 'الكاف',
  'Siliana': 'سليانة',
  'Sousse': 'سوسة',
  'Monastir': 'المنستير',
  'Mahdia': 'المهدية',
  'Sfax': 'صفاقس',
  'Kairouan': 'القيروان',
  'Kasserine': 'القصرين',
  'Sidi Bouzid': 'سيدي بوزيد',
  'Gabès': 'قابس',
  'Médenine': 'مدنين',
  'Tataouine': 'تطاوين',
  'Gafsa': 'قفصة',
  'Tozeur': 'توزر',
  'Kébili': 'قبلي',
  // Autres villes.
  'Aïn Draham': 'عين دراهم',
  'Ben Gardane': 'بن قردان',
  'Carthage': 'قرطاج',
  'Djerba': 'جربة',
  'Dougga': 'دقة',
  'Douz': 'دوز',
  'El Haouaria': 'الهوارية',
  'El Jem': 'الجم',
  'El Mourouj': 'المروج',
  'Ezzahra': 'الزهراء',
  'Gammarth': 'قمرت',
  'Ghar El Melh': 'غار الملح',
  'Grombalia': 'قرمبالية',
  'Hammam Lif': 'حمام الأنف',
  'Hammam Sousse': 'حمام سوسة',
  'Hammamet': 'الحمامات',
  'Houmt Souk': 'حومة السوق',
  'Kélibia': 'قليبية',
  'Kerkennah': 'قرقنة',
  'Korba': 'قربة',
  'Ksar Hellal': 'قصر هلال',
  'La Goulette': 'حلق الوادي',
  'La Marsa': 'المرسى',
  'La Soukra': 'سكرة',
  'Le Bardo': 'باردو',
  'Matmata': 'مطماطة',
  'Mégrine': 'مقرين',
  'Menzel Bourguiba': 'منزل بورقيبة',
  'Menzel Temime': 'منزل تميم',
  'Midoun': 'ميدون',
  'Moknine': 'المكنين',
  'Msaken': 'مساكن',
  'Nefta': 'نفطة',
  'Radès': 'رادس',
  'Sbeitla': 'سبيطلة',
  'Sidi Bou Saïd': 'سيدي بوسعيد',
  'Tabarka': 'طبرقة',
  'Testour': 'تستور',
  'Zarzis': 'جرجيس',
};

/// Nom anglais, quand il n'est pas le même qu'en français.
const _englishNames = {
  'Aïn Draham': 'Ain Draham',
  'Béja': 'Beja',
  'Gabès': 'Gabes',
  'Kébili': 'Kebili',
  'Kélibia': 'Kelibia',
  'Le Kef': 'El Kef',
  'Médenine': 'Medenine',
  'Mégrine': 'Megrine',
  'Radès': 'Rades',
  'Sidi Bou Saïd': 'Sidi Bou Said',
};

/// Nom français d'une ville écrite dans l'une des trois langues, avec ou sans
/// accents.
final Map<String, String> _frenchNames = {
  for (final MapEntry(key: french, value: arabic) in _arabicNames.entries)
    for (final name in [french, ?_englishNames[french], arabic])
      normalizeSearch(name): french,
};

/// Nom de la ville dans la langue [languageCode]. Une ville absente de la
/// table garde le nom saisi par l'organisateur.
String cityName(String city, String languageCode) {
  final french = _frenchNames[normalizeSearch(city)];
  if (french == null) return city;
  return switch (languageCode) {
    'ar' => _arabicNames[french]!,
    'en' => _englishNames[french] ?? french,
    _ => french,
  };
}
