import 'package:flutter_test/flutter_test.dart';
import 'package:sazu_tarot_app/features/zodiac/zodiac.dart';

void main() {
  test('all twelve signs have distinct stored IDs', () {
    expect(Zodiac.values, hasLength(12));
    for (final sign in Zodiac.values) {
      expect(Zodiac.fromName(sign.name), sign);
    }
    expect(Zodiac.fromName('obsolete'), isNull);
    expect(Zodiac.fromName(null), isNull);
  });

  test('daily fortune is stable within a day and differs by sign and date', () {
    final morning = DateTime(2026, 12, 15);
    final evening = DateTime(2026, 12, 15, 23, 59);
    final tomorrow = DateTime(2026, 12, 16);
    final general = dailyFortune(morning);
    final leo = dailyFortune(morning, sign: Zodiac.leo);
    expect(dailyFortune(evening), general);
    expect(dailyFortune(evening, sign: Zodiac.leo), leo);
    expect(dailyFortune(tomorrow, sign: Zodiac.leo), isNot(leo));
    expect(leo, isNot(general));
    expect({
      for (final sign in Zodiac.values) dailyFortune(morning, sign: sign),
    }, hasLength(12));
  });
}
