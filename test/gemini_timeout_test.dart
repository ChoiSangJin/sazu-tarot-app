import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sazu_tarot_app/features/tarot/gemini_service.dart';

class _SlowClient extends http.BaseClient {
  final aborted = Completer<void>();
  int requests = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    requests++;
    final result = Completer<http.StreamedResponse>();
    final abortable = request as http.AbortableRequest;
    abortable.abortTrigger!.then((_) {
      aborted.complete();
      result.completeError(http.ClientException('request aborted'));
    });
    return result.future;
  }
}

void main() {
  test('slow Gemini request is aborted and offers retry without settings', () async {
    final client = _SlowClient();
    final service = GeminiService(client, readingTimeout: const Duration(milliseconds: 10));
    await expectLater(
      service.interpret(key: 'key', model: 'gemini-2.5-flash', question: '질문', cards: []),
      throwsA(isA<GeminiException>()
          .having((error) => error.message, 'message', contains('제시간에'))
          .having((error) => error.checkSettings, 'checkSettings', isFalse)),
    );
    await client.aborted.future.timeout(const Duration(seconds: 1));
    expect(client.requests, 1);
  });
}
