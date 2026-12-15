import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../settings/settings_store.dart';
import 'zodiac.dart';

class ZodiacPage extends StatefulWidget {
  const ZodiacPage({super.key, required this.date});

  final DateTime date;

  @override
  State<ZodiacPage> createState() => _ZodiacPageState();
}

class _ZodiacPageState extends State<ZodiacPage> {
  bool _saving = false;

  Future<void> _select(Zodiac sign) async {
    setState(() => _saving = true);
    try {
      await context.read<SettingsStore>().saveZodiac(sign);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('별자리를 저장할 수 없어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sign = context.select((SettingsStore settings) => settings.zodiac);
    final theme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(MaterialLocalizations.of(context).formatFullDate(widget.date),
            style: const TextStyle(color: muted)),
        const SizedBox(height: 8),
        if (sign == null)
          Text('내 별자리를 선택해 보세요', style: theme.headlineSmall)
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${sign.symbol} ${sign.label}', style: theme.headlineSmall?.copyWith(color: gold)),
                  const SizedBox(height: 8),
                  Text(dailyFortune(widget.date, sign: sign), style: theme.bodyLarge),
                  const SizedBox(height: 14),
                  Text('오늘 해 볼 일', style: theme.titleMedium?.copyWith(color: gold)),
                  Text(sign.tip),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text(sign == null ? '별자리' : '별자리 바꾸기', style: theme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in Zodiac.values)
              ChoiceChip(
                label: Text('${option.symbol} ${option.label}\n${option.dates}'),
                selected: sign == option,
                onSelected: _saving ? null : (selected) {
                  if (selected) _select(option);
                },
              ),
          ],
        ),
      ],
    );
  }
}
