import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sazu_tarot_app/features/history/history_store.dart';
import 'package:sazu_tarot_app/features/tarot/basic_reading.dart';
import 'package:sazu_tarot_app/features/tarot/models.dart';
import 'package:sazu_tarot_app/features/zodiac/animal_sign.dart';
import 'package:sazu_tarot_app/features/zodiac/fortune_details.dart';
import 'package:sazu_tarot_app/features/zodiac/zodiac.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('offline reading works for every topic and spread and round trips', () async {
    final deck = await TarotDeck.load();
    for (final spread in Spread.values) {
      final cards = deck.draw(spread, random: Random(7));
      expect(cards.map((card) => card.position), spread.positions);
      for (final topic in ReadingTopic.values) {
        final reading = basicReading(topic, cards);
        final restored = TarotReading.fromJson(
          jsonDecode(jsonEncode(reading.toJson())) as Map<String, dynamic>,
        );
        expect(restored.isBasic, isTrue);
        expect(restored.summary, contains(topic.label));
        expect(restored.advice, topic.advice);
        expect(restored.keywords, hasLength(3));
        expect(restored.cards.map((card) => card.direction), cards.map((card) => card.direction));
      }
    }
  });

  test('stored legacy spreads and rows remain readable', () async {
    final deck = await TarotDeck.load();
    final basic = basicReading(ReadingTopic.general, deck.draw(Spread.three));
    final oldResult = basic.toJson()..remove('is_basic');
    final row = <String, Object?>{
      'id': 1,
      'created_at': 0,
      'question': '이전 기록',
      'spread': 'three',
      'result': jsonEncode(oldResult),
    };
    final old = ReadingRecord.fromRow(row);
    expect(old.spread.positions, ['과거', '현재', '미래']);
    expect(old.reading.isBasic, isFalse);
    expect(old.favorite, isFalse);
    expect(ReadingRecord.fromRow({...row, 'favorite': 1}).favorite, isTrue);
  });

  test('each sign and animal gets no repeated text in sixty-one consecutive days', () {
    final dates = List.generate(61, (day) => DateTime(2026, 12, day + 15));
    for (final sign in Zodiac.values) {
      expect({for (final date in dates) dailyFortune(date, sign: sign)}, hasLength(61));
    }
    for (final sign in AnimalSign.values) {
      expect({for (final date in dates) dailyAnimalFortune(date, sign)}, hasLength(61));
    }
  });
  test('lucky details stay consistent within a day and items match a tip', () {
    final date = DateTime(2026, 12, 15);
    final evening = DateTime(2026, 12, 15, 23, 59);
    expect(luckyColorFor(date, 2), luckyColorFor(evening, 2));
    expect(luckyColorFor(date, 2), isNot(luckyColorFor(DateTime(2026, 12, 16), 2)));
    expect(dailyZodiacTheme(date, sign: Zodiac.leo), dailyZodiacTheme(evening, sign: Zodiac.leo));
    final withItems = extraFortuneThemes.where((theme) => theme.item != null);
    expect(withItems, isNotEmpty);
    expect(withItems.length, lessThan(extraFortuneThemes.length));
    expect(withItems.every((theme) => theme.tip != null && theme.tip!.isNotEmpty), isTrue);
  });

}
