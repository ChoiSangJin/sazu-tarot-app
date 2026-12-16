import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import 'models.dart';
import 'tarot_card_art.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({
    super.key, required this.question, required this.spread, required this.reading, this.onGemini,
  });

  final String question;
  final Spread spread;
  final TarotReading reading;
  final VoidCallback? onGemini;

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

  @override
  Widget build(BuildContext context) {
    final deck = context.read<TarotDeck>();
    final byName = {for (final card in deck.cards) card.name: card};
    return Scaffold(
      appBar: AppBar(title: Text(reading.isBasic ? '기본 풀이' : 'Gemini 풀이')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          Text(question, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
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
            _section(context, '${spread.positions[i]} · ${card.cardName}', [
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
          if (onGemini != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onGemini, child: const Text('Gemini로 자세히 보기')),
          ],
        ],
      ),
    );
  }
}
