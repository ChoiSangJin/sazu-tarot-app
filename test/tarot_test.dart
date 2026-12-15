import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sazu_tarot_app/features/tarot/gemini_service.dart';
import 'package:sazu_tarot_app/features/tarot/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('78 unique cards and ordered spreads with both direction outcomes', () async {
    final deck = await TarotDeck.load();
    expect(deck.cards.map((card) => card.id).toSet(), hasLength(78));
    expect(deck.cards.where((card) => card.arcana == 'major'), hasLength(22));
    expect(deck.cards.where((card) => card.arcana == 'minor'), hasLength(56));
    final random = Random(45);
    final directions = <bool>{};
    for (var i = 0; i < 20; i++) {
      final draw = deck.draw(Spread.three, random: random);
      expect(draw.map((card) => card.card.id).toSet(), hasLength(3));
      expect(draw.map((card) => card.position), Spread.three.positions);
      directions.addAll(draw.map((card) => card.reversed));
    }
    expect(directions, {false, true});
    expect(deck.draw(Spread.single), hasLength(1));
  });

  test('Gemini schema request, Korean response, and local serialization', () async {
    final deck = await TarotDeck.load();
    final drawn = deck.draw(Spread.single, random: Random(45));
    final result = TarotReading('한 걸음부터', ['성찰', '용기', '균형'], [
      CardInterpretation(drawn.single.card.name, drawn.single.direction, '의미를 살펴보세요.'),
    ], '10분 동안 목표를 적어 보세요.');
    final client = MockClient((request) async {
      expect(request.url.host, 'generativelanguage.googleapis.com');
      expect(request.url.query, isEmpty);
      expect(request.headers['x-goog-api-key'], 'test-key');
      final body = jsonDecode(request.body) as Map;
      expect(body['generationConfig']['responseMimeType'], 'application/json');
      expect(body['generationConfig']['responseSchema']['properties']['keywords']['minItems'], 3);
      return http.Response.bytes(utf8.encode(jsonEncode({
        'candidates': [
          {'finishReason': 'STOP', 'content': {'parts': [{'text': jsonEncode(result.toJson())}]}}
        ],
      })), 200);
    });
    final parsed = await GeminiService(client).interpret(
      key: 'test-key', model: 'gemini-2.5-flash', question: '질문', cards: drawn,
    );
    expect(parsed.toJson(), result.toJson());
    expect(TarotReading.fromJson(parsed.toJson()).toJson(), result.toJson());
  });

  test('malformed and quota responses produce a readable Gemini error', () async {
    final drawn = (await TarotDeck.load()).draw(Spread.single, random: Random(45));
    for (final response in [http.Response('broken', 200), http.Response('', 429)]) {
      final service = GeminiService(MockClient((_) async => response));
      await expectLater(
        service.interpret(key: 'test-key', model: 'gemini-2.5-flash', question: '질문', cards: drawn),
        throwsA(isA<GeminiException>()),
      );
    }
  });
}
