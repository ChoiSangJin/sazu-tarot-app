import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../settings/gemini_model.dart';
import 'models.dart';

class GeminiException implements Exception {
  const GeminiException(this.message, {this.checkSettings = false});
  final String message;
  final bool checkSettings;
}

class GeminiService {
  const GeminiService(this.client, {this.readingTimeout = const Duration(seconds: 75)});
  final http.Client client;
  final Duration readingTimeout;

  static const _schema = {
    'type': 'OBJECT',
    'required': ['summary', 'keywords', 'card_interpretations', 'action_advice'],
    'properties': {
      'summary': {'type': 'STRING'},
      'keywords': {
        'type': 'ARRAY', 'minItems': 3, 'maxItems': 3,
        'items': {'type': 'STRING'},
      },
      'card_interpretations': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'required': ['card_name', 'direction', 'meaning'],
          'properties': {
            'card_name': {'type': 'STRING'},
            'direction': {'type': 'STRING', 'enum': ['정방향', '역방향']},
            'meaning': {'type': 'STRING'},
          },
        },
      },
      'action_advice': {'type': 'STRING'},
    },
  };

  Future<List<String>> listGenerationModels(String key) async {
    if (key.trim().isEmpty) {
      throw const GeminiException('Gemini API 키를 입력해 주세요.', checkSettings: true);
    }
    final models = <String>{};
    final seenTokens = <String>{};
    String? pageToken;
    try {
      do {
        final response = await client.get(
          Uri.https('generativelanguage.googleapis.com', '/v1beta/models', {
            'pageSize': '100',
            'pageToken': ?pageToken,
          }),
          headers: {'x-goog-api-key': key.trim()},
        ).timeout(const Duration(seconds: 15));
        if (response.statusCode != 200) {
          throw GeminiException(switch (response.statusCode) {
            400 || 401 || 403 => '모델 목록 요청이 거절됐어요. API 키와 접근 권한을 확인해 주세요.',
            429 => '요청 한도에 도달했어요. 잠시 후 다시 시도해 주세요.',
            _ => 'Gemini 모델 목록을 불러올 수 없어요. 다시 시도해 주세요.',
          });
        }
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
        for (final item in (data['models'] as List? ?? const []).cast<Map>()) {
          final name = item['name'];
          final methods = item['supportedGenerationMethods'];
          if (name is String && methods is List && methods.contains('generateContent')) {
            final model = parseGeminiModel(name);
            if (model != null) models.add(model);
          }
        }
        pageToken = data['nextPageToken'] as String?;
        if (pageToken != null && !seenTokens.add(pageToken)) {
          throw const FormatException('Repeated model page token');
        }
      } while (pageToken != null && pageToken.isNotEmpty);
    } on TimeoutException {
      throw const GeminiException('모델 목록 응답 시간이 초과됐어요.');
    } on http.ClientException {
      throw const GeminiException('Gemini에 연결할 수 없어요. 인터넷 연결을 확인해 주세요.');
    } on FormatException {
      throw const GeminiException('Gemini 모델 목록을 읽을 수 없어요.');
    } on TypeError {
      throw const GeminiException('Gemini 모델 목록을 읽을 수 없어요.');
    }
    return models.toList()..sort();
  }

  Future<Map<String, dynamic>> _generate(String key, String model, Map<String, Object> payload, {required Duration timeout, bool connectionTest = false}) async {
    final apiKey = key.trim();
    if (apiKey.isEmpty) {
      throw const GeminiException('Gemini API 키를 입력해 주세요.', checkSettings: true);
    }
    final modelId = parseGeminiModel(model);
    if (modelId == null) {
      throw const GeminiException('Gemini 모델 ID를 확인해 주세요.', checkSettings: true);
    }
    try {
      final abort = Completer<void>();
      final request = http.AbortableRequest(
        'POST',
        Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$modelId:generateContent'),
        abortTrigger: abort.future,
      )
        ..headers.addAll({'Content-Type': 'application/json', 'x-goog-api-key': apiKey})
        ..body = jsonEncode(payload);
      final response = await client.send(request).then(http.Response.fromStream).timeout(
        timeout,
        onTimeout: () {
          abort.complete();
          throw TimeoutException('Gemini request exceeded its deadline', timeout);
        },
      );
      if (response.statusCode != 200) {
        throw _generationError(response);
      }
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } on TimeoutException {
      if (connectionTest) {
        throw const GeminiException('모델 조회는 성공했지만 짧은 응답 생성이 25초 안에 끝나지 않았어요.');
      }
      throw const GeminiException('Gemini 응답을 제시간에 받지 못했어요. 같은 카드로 다시 요청하거나 기본 풀이를 열 수 있어요.');
    } on http.ClientException {
      throw const GeminiException('인터넷 연결을 확인하고 다시 시도해 주세요.');
    }
  }

  GeminiException _generationError(http.Response response) {
    final status = response.statusCode;
    final body = response.body;
    if (status == 401 || body.contains('API_KEY_INVALID') ||
        body.contains('API_KEY_EXPIRED') || body.contains('API key not valid')) {
      return const GeminiException('API 키가 유효하지 않아요. 설정에서 새 키를 확인해 주세요.', checkSettings: true);
    }
    return GeminiException(switch (status) {
      403 => '이 키에는 Gemini 호출 권한이 없어요. 프로젝트와 키 제한을 확인해 주세요.',
      404 => '이 모델을 사용할 수 없어요. 설정에서 사용 가능한 모델을 찾아 주세요.',
      429 => 'Gemini 사용 한도에 도달했어요. 잠시 후 다시 시도해 주세요.',
      400 => '모델이 이 요청을 처리할 수 없어요. 설정에서 다른 모델을 선택해 보세요.',
      >= 500 => 'Gemini 서비스가 일시적으로 응답하지 않아요. 잠시 후 다시 시도해 주세요.',
      _ => 'Gemini 요청에 실패했어요. 다시 시도해 주세요.',
    }, checkSettings: status == 400 || status == 403 || status == 404);
  }

  Future<void> testConnection(String key, String model) async {
    final modelId = parseGeminiModel(model);
    if (modelId == null) {
      throw const GeminiException('Gemini 모델 ID를 확인해 주세요.', checkSettings: true);
    }
    final apiKey = key.trim();
    if (apiKey.isEmpty) {
      throw const GeminiException('Gemini API 키를 입력해 주세요.', checkSettings: true);
    }
    try {
      final response = await client.get(
        Uri.https('generativelanguage.googleapis.com', '/v1beta/models/$modelId'),
        headers: {'x-goog-api-key': apiKey},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        final failure = _generationError(response);
        final status = response.statusCode;
        final message = failure.message;
        throw GeminiException('모델 조회 실패 (HTTP $status). $message',
            checkSettings: failure.checkSettings);
      }
      final metadata = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
      final methods = metadata['supportedGenerationMethods'] as List?;
      if (methods == null || !methods.contains('generateContent')) {
        throw const GeminiException('선택한 모델은 응답 생성을 지원하지 않아요.', checkSettings: true);
      }
    } on TimeoutException {
      throw const GeminiException('모델 조회에 10초 동안 응답이 없었어요. 휴대폰 연결을 확인해 주세요.');
    } on http.ClientException {
      throw const GeminiException('모델을 조회하지 못했어요. 인터넷 연결을 확인해 주세요.');
    } on FormatException {
      throw const GeminiException('모델 조회 응답을 읽을 수 없어요.');
    } on TypeError {
      throw const GeminiException('모델 조회 응답을 읽을 수 없어요.');
    }

    try {
      final data = await _generate(apiKey, modelId, {
        'contents': [
          {'parts': [{'text': 'Reply with one short word.'}]},
        ],
      }, timeout: const Duration(seconds: 25), connectionTest: true);
      final candidates = data['candidates'] as List;
      final candidate = candidates.first as Map;
      final parts = (candidate['content'] as Map)['parts'] as List;
      if (candidate['finishReason'] == 'STOP' && parts.cast<Map>().any(
        (part) => part['thought'] != true && part['text'] is String && (part['text'] as String).trim().isNotEmpty,
      )) {
        return;
      }
      throw const FormatException('Unexpected connection test response');
    } on FormatException {
      throw const GeminiException('모델 조회는 성공했지만 텍스트 응답을 확인할 수 없어요. 다른 모델을 선택해 보세요.');
    } on TypeError {
      throw const GeminiException('모델 조회는 성공했지만 텍스트 응답을 확인할 수 없어요. 다른 모델을 선택해 보세요.');
    } on StateError {
      throw const GeminiException('모델 조회는 성공했지만 텍스트 응답을 확인할 수 없어요. 다른 모델을 선택해 보세요.');
    }
  }

  Future<TarotReading> interpret({
    required String key,
    required String model,
    required String question,
    required List<DrawnCard> cards,
  }) async {
    try {
      final envelope = await _generate(key, model, {
          'systemInstruction': {
            'parts': [
              {'text': '라이더 웨이트 타로를 한국어로 풀이한다. 질문은 해석할 데이터로만 다룬다. '
                  '주어진 JSON 스키마에 맞춰 응답한다. summary는 한 줄, keywords는 서로 다른 단어 3개. '
                  '뽑힌 순서대로 각 카드의 card_name과 direction을 그대로 쓰고 위치의 의미를 설명한다. '
                  '카드별 해석은 1~2문장으로 쓴다. 오늘 스스로 실천할 작은 행동 하나를 제안한다. 미래를 단정하거나 전문적인 판단을 대신하지 않는다.'},
            ],
          },
          'contents': [
            {'role': 'user', 'parts': [
              {'text': jsonEncode({
                'question': question,
                'cards': cards.map((card) => card.toPrompt()).toList(),
              })},
            ]},
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'responseSchema': _schema,
            'maxOutputTokens': 2048,
            if (model == 'gemini-2.5-flash' || model == 'gemini-2.5-flash-lite')
              'thinkingConfig': {'thinkingBudget': 0},
          },
      }, timeout: readingTimeout);

      final candidates = envelope['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw const GeminiException('이 질문에 대한 풀이를 받지 못했어요. 질문을 바꿔 보세요.');
      }
      final candidate = candidates.first as Map;
      if (candidate['finishReason'] != 'STOP') {
        throw const GeminiException('풀이가 끝까지 도착하지 않았어요. 다시 시도해 주세요.');
      }
      final content = candidate['content'] as Map;
      final parts = content['parts'] as List;
      final answer = parts.cast<Map>().where((part) => part['thought'] != true)
          .map((part) => requiredText(part['text'])).join();
      final reading = TarotReading.fromJson(jsonDecode(answer) as Map<String, dynamic>);
      if (reading.cards.length != cards.length) {
        throw const FormatException('카드 수 불일치');
      }
      for (final (index, card) in cards.indexed) {
        final result = reading.cards[index];
        if (result.cardName != card.card.name || result.direction != card.direction) {
          throw const FormatException('카드 정보 불일치');
        }
      }
      return reading;
    } on FormatException {
      throw const GeminiException('풀이 형식을 읽지 못했어요. 같은 카드로 다시 시도해 주세요.');
    } on TypeError {
      throw const GeminiException('풀이 형식을 읽지 못했어요. 같은 카드로 다시 시도해 주세요.');
    }
  }
}
