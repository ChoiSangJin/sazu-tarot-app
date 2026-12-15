import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../tarot/models.dart';
import '../tarot/tarot_page.dart';
import 'daily_tarot.dart';

class DailyTarotPage extends StatefulWidget {
  const DailyTarotPage({super.key, required this.openTarot});

  final VoidCallback openTarot;

  @override
  State<DailyTarotPage> createState() => _DailyTarotPageState();
}

class _DailyTarotPageState extends State<DailyTarotPage> {
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _revealed = false;
  Timer? _midnight;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshDate);
    _refreshDate();
  }

  void _refreshDate() {
    final now = DateTime.now();
    if (!DateUtils.isSameDay(now, _date)) {
      setState(() {
        _date = DateUtils.dateOnly(now);
        _revealed = false;
      });
    }
    _midnight?.cancel();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _refreshDate);
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reading = dailyTarot(context.read<TarotDeck>(), _date);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(
          MaterialLocalizations.of(context).formatFullDate(_date),
          style: const TextStyle(color: muted),
        ),
        const SizedBox(height: 8),
        Text('오늘의 카드 한 장', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(_revealed ? '가볍게 읽는 오늘의 운세' : '카드를 뒤집어 오늘의 운세를 확인해 보세요.'),
        const SizedBox(height: 20),
        Center(
          child: SizedBox(
            width: 166,
            child: TarotDrawCard(
              drawn: reading.card,
              revealed: _revealed,
              reveal: () => setState(() => _revealed = true),
            ),
          ),
        ),
        if (_revealed) ...[
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('오늘의 운세', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: gold)),
                  Text(reading.message),
                  const SizedBox(height: 14),
                  Text('오늘 해 볼 일', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: gold)),
                  Text(reading.tip),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: widget.openTarot, child: const Text('내 질문으로 타로 보기')),
        ],
      ],
    );
  }
}
