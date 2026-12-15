import 'package:flutter_test/flutter_test.dart';
import 'package:sazu_tarot_app/features/daily/daily_tarot.dart';
import 'package:sazu_tarot_app/features/tarot/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('daily reading changes at the day boundary and uses all 22 major cards', () async {
    final deck = await TarotDeck.load();
    final morning = dailyTarot(deck, DateTime(2026, 12, 15));
    final evening = dailyTarot(deck, DateTime(2026, 12, 15, 23, 59));
    expect(morning.card.card.id, evening.card.card.id);
    expect(morning.message, evening.message);
    expect(morning.tip, evening.tip);
    final ids = {
      for (var day = 1; day <= 22; day++)
        dailyTarot(deck, DateTime(2026, 12, day)).card.card.id,
    };
    expect(ids, hasLength(22));
  });
}
