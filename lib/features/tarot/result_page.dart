import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../history/history_store.dart';
import '../settings/settings_page.dart';
import '../settings/settings_store.dart';
import 'gemini_service.dart';
import 'models.dart';
import 'tarot_card_art.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({
    super.key, required this.question, required this.spread, required this.reading, this.drawnCards,
  });

  final String question;
  final Spread spread;
  final TarotReading reading;
  final List<DrawnCard>? drawnCards;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  TarotReading? _customReading;
  final _failedSaves = <TarotReading>{};
  bool _loading = false;
  bool _showSettings = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.drawnCards != null) {
      _save(widget.reading, context.read<HistoryStore>());
    }
  }

  Future<void> _save(TarotReading reading, HistoryStore history) async {
    if (mounted && _failedSaves.contains(reading)) {
      setState(() => _failedSaves.remove(reading));
    }
    try {
      await history.save(widget.question, widget.spread, reading);
    } catch (_) {
      if (mounted) setState(() => _failedSaves.add(reading));
    }
  }

  Future<void> _editSettings() => Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Gemini 설정')),
      body: const SafeArea(child: SettingsPage()),
    )),
  );

  Future<void> _requestCustomReading() async {
    final cards = widget.drawnCards;
    if (cards == null || _loading || _customReading != null) return;
    final settings = context.read<SettingsStore>();
    if (settings.apiKey.isEmpty) {
      await _editSettings();
      return;
    }
    final service = context.read<GeminiService>();
    final history = context.read<HistoryStore>();
    setState(() {
      _loading = true;
      _error = null;
      _showSettings = false;
    });
    try {
      final reading = await service.interpret(
        key: settings.apiKey,
        model: settings.model,
        question: widget.question,
        cards: cards,
      );
      if (mounted) setState(() => _customReading = reading);
      await _save(reading, history);
    } on GeminiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _showSettings = error.checkSettings;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = '맞춤 풀이를 불러오지 못했어요. 다시 시도해 주세요.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _section(BuildContext context, String title, List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: gold)),
        const SizedBox(height: 8),
        ...children,
      ]),
    ),
  );

  Future<void> _showCardMeaning(BuildContext context, TarotCard card) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(card.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('정방향 · ${card.upright.join(' · ')}'),
              const SizedBox(height: 12),
              Text('역방향 · ${card.reversed.join(' · ')}'),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('닫기')),
          ],
        ),
      );

  List<Widget> _readingSections(BuildContext context, TarotReading reading) {
    final deck = context.read<TarotDeck>();
    final byName = {for (final card in deck.cards) card.name: card};
    return [
      _section(context, '핵심 요약', [
        Text(reading.summary, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 6, children: [
          for (final keyword in reading.keywords)
            Chip(label: Text(keyword), backgroundColor: lavender),
        ]),
      ]),
      for (final (i, card) in reading.cards.indexed) ...[
        const SizedBox(height: 12),
        _section(context, '${widget.spread.positions[i]} · ${card.cardName}', [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (byName[card.cardName] case final artwork?) ...[
                SizedBox(
                  width: 68,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: AspectRatio(
                      aspectRatio: 0.62,
                      child: Semantics(
                        button: true,
                        label: '${artwork.name} 카드 의미',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _showCardMeaning(context, artwork),
                          child: TarotCardArt(
                            card: artwork, reversed: card.direction == '역방향',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(card.direction, style: const TextStyle(color: muted)),
                const SizedBox(height: 6),
                Text(card.meaning),
                if (byName[card.cardName] case final artwork?)
                  TextButton(
                    onPressed: () => _showCardMeaning(context, artwork),
                    child: const Text('카드 의미 보기'),
                  ),
              ])),
            ],
          ),
        ]),
      ],
      const SizedBox(height: 12),
      _section(context, '오늘의 행동', [Text(reading.advice)]),
      if (_failedSaves.contains(reading)) ...[
        const SizedBox(height: 8),
        const Text('이 풀이를 기기에 저장하지 못했어요.'),
        TextButton(
          onPressed: () {
            if (_failedSaves.contains(reading)) {
              _save(reading, context.read<HistoryStore>());
            }
          },
          child: const Text('다시 저장'),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.reading.isBasic ? '기본 풀이' : 'Gemini 풀이')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      children: [
        Text(widget.question, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        ..._readingSections(context, widget.reading),
        if (widget.drawnCards != null) ...[
          const SizedBox(height: 20),
          if (_customReading case final reading?) ...[
            Semantics(
              header: true,
              liveRegion: true,
              child: Text('Gemini 맞춤 풀이', style: Theme.of(context).textTheme.titleLarge),
            ),
            const SizedBox(height: 12),
            ..._readingSections(context, reading),
          ] else if (_loading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: const Text('Gemini가 맞춤 풀이를 준비하고 있어요.'),
            ),
          ] else ...[
            if (_error case final error?)
              Semantics(liveRegion: true, child: Text(error)),
            if (_showSettings)
              TextButton(
                onPressed: _editSettings,
                child: const Text('Gemini 설정 수정'),
              ),
            OutlinedButton(
              onPressed: _requestCustomReading,
              child: Text(_error == null ? '내 질문으로 더 자세히 보기' : '같은 카드로 Gemini 재시도'),
            ),
          ],
        ],
      ],
    ),
  );
}
