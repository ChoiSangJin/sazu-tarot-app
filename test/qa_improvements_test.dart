import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sazu_tarot_app/features/tarot/gemini_service.dart';
import 'package:sazu_tarot_app/features/tarot/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every possible daily card has bundled JPEG artwork', () async {
    final deck = await TarotDeck.load();
    final major = deck.cards.where((card) => card.arcana == 'major');
    expect(major, hasLength(22));
    for (final card in major) {
      final bytes = await rootBundle.load('assets/tarot/daily/${card.imageFile}');
      expect(bytes.getUint16(0), 0xffd8);
    }
  });

  test('connection test checks model access before requesting a short reply', () async {
    final requests = <String>[];
    final service = GeminiService(MockClient((request) async {
      requests.add(request.method);
      expect(request.headers['x-goog-api-key'], 'key');
      if (request.method == 'GET') {
        expect(request.url.path, '/v1beta/models/gemini-flash');
        return http.Response('{"supportedGenerationMethods":["generateContent"]}', 200);
      }
      expect(request.url.path, '/v1beta/models/gemini-flash:generateContent');
      expect(request.headers['x-goog-api-key'], 'key');
      expect(request.body, isNot(contains('responseSchema')));
      return http.Response(jsonEncode({
        'candidates': [
          {'finishReason': 'STOP', 'content': {'parts': [{'text': '"OK"'}]}},
        ],
      }), 200);
    }));
    await service.testConnection(' key ', 'gemini-flash');
    expect(requests, ['GET', 'POST']);
  });

  test('connection test distinguishes key, model, quota, and network failures', () async {
    for (final (code, body, message) in [
      (400, '{"reason":"API_KEY_INVALID"}', 'API 키'),
      (404, '', '모델'),
      (429, '', '사용 한도'),
    ]) {
      final service = GeminiService(MockClient((_) async => http.Response(body, code)));
      await expectLater(
        service.testConnection('key', 'gemini-flash'),
        throwsA(isA<GeminiException>().having((error) => error.message, 'message', contains(message))),
      );
    }
    final offline = GeminiService(MockClient((_) async => throw http.ClientException('offline')));
    await expectLater(
      offline.testConnection('key', 'gemini-flash'),
      throwsA(isA<GeminiException>().having((error) => error.message, 'message', contains('인터넷 연결'))),
    );
  });
}
