import 'package:flutter_test/flutter_test.dart';
import 'package:sahra/core/utils/localized_text.dart';

void main() {
  test('LocalizedText choisit la langue demandée puis le français', () {
    const values = {'fr': 'Bonsoir', 'en': 'Good evening'};
    expect(LocalizedText.resolve(values, 'en'), 'Good evening');
    expect(LocalizedText.resolve(values, 'ar'), 'Bonsoir');
    expect(LocalizedText.resolve(const {}, 'fr'), '');
  });

  test('LocalizedText accepte une chaîne simple', () {
    expect(LocalizedText.fromDynamic('Concert'), {'fr': 'Concert'});
    expect(LocalizedText.clean({'fr': ' A ', 'en': '  '}), {'fr': 'A'});
  });
}
