import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sazu_tarot_app/features/zodiac/animal_sign.dart';
import 'package:sazu_tarot_app/features/zodiac/detailed_fortune.dart';
import 'package:sazu_tarot_app/features/zodiac/fortune_feed.dart';
import 'package:sazu_tarot_app/features/zodiac/zodiac.dart';

void main() {
  final date = DateTime(2027, 1, 1);

  test('general, zodiac and animal readings have all four sections', () {
    final readings = [
      detailedFortune(date),
      for (final sign in Zodiac.values) detailedFortune(date, zodiac: sign),
      for (final sign in AnimalSign.values) detailedFortune(date, animal: sign),
    ];
    for (final reading in readings) {
      expect(reading.keys, orderedEquals(fortuneSections.keys));
      expect(reading.values.every((text) => text.isNotEmpty), isTrue);
    }
    expect(
      detailedFortune(DateTime(2027, 1, 2))['work'],
      isNot(detailedFortune(date)['work']),
    );
  });

  test('feed shares a request and selects only the requested date', () async {
    var requests = 0;
    final entry = {'general': detailedFortune(date)};
    final client = MockClient((_) async {
      requests++;
      return http.Response.bytes(
        utf8.encode(jsonEncode({fortuneDateKey(date): entry})),
        200,
      );
    });
    final feed = FortuneFeed(client);
    final first = feed.forDate(date);
    expect(feed.forDate(DateTime.utc(2027, 1, 1)), same(first));
    expect(await first, entry);
    expect(requests, 1);
    expect(await feed.forDate(DateTime(2027, 1, 2)), isNull);
    expect(requests, 2);
  });

  test('invalid remote JSON falls back to the local reading', () async {
    final feed = FortuneFeed(MockClient((_) async => http.Response('invalid', 200)));
    expect(await feed.forDate(date), isNull);
  });
}
