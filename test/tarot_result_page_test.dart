import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sazu_tarot_app/features/history/history_store.dart';
import 'package:sazu_tarot_app/features/settings/settings_store.dart';
import 'package:sazu_tarot_app/features/tarot/gemini_service.dart';
import 'package:sazu_tarot_app/features/tarot/models.dart';
import 'package:sazu_tarot_app/features/tarot/result_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Preferences extends Fake implements SharedPreferencesAsync {}

class _History extends HistoryStore {
  final readings = <TarotReading>[];

  @override
  Future<void> save(String question, Spread spread, TarotReading reading) async {
    readings.add(reading);
  }
}

class _Gemini extends GeminiService {
  _Gemini() : super(MockClient((_) => throw StateError('Unexpected HTTP call')));

  final requests = <Completer<TarotReading>>[];
  List<DrawnCard>? requestedCards;

  @override
  Future<TarotReading> interpret({
    required String key,
    required String model,
    required String question,
    required List<DrawnCard> cards,
  }) {
    requestedCards = cards;
    final request = Completer<TarotReading>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  testWidgets('basic reading remains visible while Gemini fails, retries and succeeds', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const card = TarotCard('fool', '바보', 'The Fool', 'major', ['시작'], ['망설임'], 'fool.jpg');
    const drawn = [DrawnCard(card, '핵심', false)];
    const basic = TarotReading(
      '기본 요약', ['시작'], [CardInterpretation('바보', '정방향', '기본 해석')],
      '기본 조언', isBasic: true,
    );
    const custom = TarotReading(
      '맞춤 요약', ['탐색'], [CardInterpretation('바보', '정방향', '맞춤 해석')], '맞춤 조언',
    );
    final history = _History();
    final gemini = _Gemini();
    final settings = SettingsStore(_Preferences())..apiKey = 'test-key';
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider.value(value: const TarotDeck([])),
        ChangeNotifierProvider<HistoryStore>.value(value: history),
        Provider<GeminiService>.value(value: gemini),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const MaterialApp(
        home: ResultPage(question: '뭘 먼저 해 볼까요?', spread: Spread.single, reading: basic, drawnCards: drawn),
      ),
    ));

    expect(find.text('기본 요약'), findsOneWidget);
    expect(gemini.requests, isEmpty);
    expect(history.readings, [basic]);

    await tester.tap(find.text('내 질문으로 더 자세히 보기'));
    await tester.pump();
    expect(find.text('기본 요약'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(gemini.requestedCards, same(drawn));

    gemini.requests.single.completeError(const GeminiException('시간 초과'));
    await tester.pump();
    expect(find.text('시간 초과'), findsOneWidget);
    expect(find.text('기본 요약'), findsOneWidget);
    expect(history.readings, [basic]);

    await tester.tap(find.text('같은 카드로 Gemini 재시도'));
    await tester.pump();
    gemini.requests.last.complete(custom);
    await tester.pumpAndSettle();
    expect(find.text('기본 요약'), findsOneWidget);
    expect(find.text('맞춤 요약'), findsOneWidget);
    expect(history.readings, [basic, custom]);
  });
}
