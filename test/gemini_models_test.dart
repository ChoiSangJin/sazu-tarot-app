import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sazu_tarot_app/features/settings/gemini_model.dart';
import 'package:sazu_tarot_app/features/tarot/gemini_service.dart';

void main() {
  test('presets and custom IDs normalize without allowing path injection', () {
    expect(geminiModelPresets.first, 'gemini-4-hydrogen');
    expect(parseGeminiModel(' models/gemini-4-hydrogen '), defaultGeminiModel);
    expect(parseGeminiModel('gemini-3.8-flash-preview_01'), 'gemini-3.8-flash-preview_01');
    expect(parseGeminiModel('gemini-4/other'), isNull);
    expect(parseGeminiModel(''), isNull);
  });

  test('model discovery uses the API key, filters and paginates', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.host, 'generativelanguage.googleapis.com');
      expect(request.url.path, '/v1beta/models');
      expect(request.headers['x-goog-api-key'], 'key');
      final token = request.url.queryParameters['pageToken'];
      expect(token, anyOf(isNull, 'second'));
      return http.Response(jsonEncode({
        'models': [
          if (token == null) ...[
            {'name': 'models/gemini-embedding', 'supportedGenerationMethods': ['embedContent']},
            {'name': 'models/gemini-active', 'supportedGenerationMethods': ['generateContent']},
          ] else ...[
            {'name': 'models/gemini-active', 'supportedGenerationMethods': ['generateContent']},
            {'name': 'models/gemini-flash', 'supportedGenerationMethods': ['generateContent']},
          ],
        ],
        if (token == null) 'nextPageToken': 'second',
      }), 200);
    });
    expect(await GeminiService(client).listGenerationModels(' key '), [
      'gemini-active', 'gemini-flash',
    ]);
  });

  test('rejected key reports a model discovery error', () async {
    final client = MockClient((_) async => http.Response('', 403));
    await expectLater(
      GeminiService(client).listGenerationModels('key'),
      throwsA(isA<GeminiException>()),
    );
  });
}
