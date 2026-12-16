import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../share/fortune_share_button.dart';
import '../tarot/models.dart';
import '../tarot/tarot_page.dart';
import '../zodiac/zodiac.dart';
import 'daily_tarot.dart';

class DailyTarotPage extends StatefulWidget {
  const DailyTarotPage({super.key, required this.openTarot, required this.date});

  final VoidCallback openTarot;
  final DateTime date;

  @override
  State<DailyTarotPage> createState() => _DailyTarotPageState();
}

class _DailyTarotPageState extends State<DailyTarotPage> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final reading = dailyTarot(context.read<TarotDeck>(), widget.date);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(
          MaterialLocalizations.of(context).formatFullDate(widget.date),
          style: const TextStyle(color: muted),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('오늘의 한 줄 운세',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(color: gold)),
                const SizedBox(height: 6),
                Text(dailyFortune(widget.date)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 96,
              child: TarotDrawCard(
                drawn: reading.card,
                revealed: _revealed,
                reveal: () => setState(() => _revealed = true),
                offline: true,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('오늘의 카드 한 장', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (_revealed)
                    Text(reading.message)
                  else
                    FilledButton(
                      onPressed: () => setState(() => _revealed = true),
                      child: const Text('카드 뒤집기'),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_revealed) ...[
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('오늘 해 볼 일', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: gold)),
                  Text(reading.tip),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FortuneShareButton(
            date: widget.date,
            title: reading.card.card.name,
            fortune: reading.message,
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: widget.openTarot, child: const Text('내 질문으로 타로 보기')),
        ],
      ],
    );
  }
}
