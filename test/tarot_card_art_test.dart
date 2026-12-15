import 'package:flutter_test/flutter_test.dart';
import 'package:sazu_tarot_app/features/tarot/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 78 cards have distinct HTTPS Rider-Waite-Smith images', () async {
    final cards = (await TarotDeck.load()).cards;
    expect(cards.map((card) => card.imageUri).toSet(), hasLength(78));
    for (final card in cards) {
      expect(card.imageUri.scheme, 'https');
      expect(card.imageUri.host, 'raw.githubusercontent.com');
      expect(card.imageUri.path, endsWith('/720px/${card.imageFile}'));
    }
    expect(cards.first.imageFile, '00_Fool.jpg');
    expect(cards.singleWhere((card) => card.id == 'pentacles-king').imageFile, 'Pents14.jpg');
  });
}
