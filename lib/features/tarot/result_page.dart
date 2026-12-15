import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'models.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({
    super.key, required this.question, required this.spread, required this.reading,
  });

  final String question;
  final Spread spread;
  final TarotReading reading;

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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('타로 풀이')),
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
              Chip(label: Text(keyword), backgroundColor: const Color(0xFF2B2350)),
          ]),
        ]),
        for (final (i, card) in reading.cards.indexed) ...[
          const SizedBox(height: 12),
          _section(context, '${spread.positions[i]} · ${card.cardName}', [
            Text(card.direction, style: const TextStyle(color: muted)),
            const SizedBox(height: 6),
            Text(card.meaning),
          ]),
        ],
        const SizedBox(height: 12),
        _section(context, '오늘의 행동', [Text(reading.advice)]),
      ],
    ),
  );
}
