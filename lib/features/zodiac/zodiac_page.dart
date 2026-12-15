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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(MaterialLocalizations.of(context).formatFullDate(widget.date),
            style: theme.labelLarge?.copyWith(color: muted)),
        const SizedBox(height: 14),
        if (sign == null)
          Text('내 별자리를 선택해 보세요', style: theme.headlineSmall)
        else
          _FortuneCard(sign: sign, date: widget.date),
        const SizedBox(height: 26),
        if (sign != null) ...[
          Text('별자리 바꾸기', style: theme.titleMedium),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final columns = constraints.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(13) > 19
                ? 2
                : 3;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final option in Zodiac.values)
                  SizedBox(
                    width: width,
                    child: _SignTile(
                      sign: option,
                      selected: sign == option,
                      onTap: _saving || sign == option ? null : () => _select(option),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FortuneCard extends StatelessWidget {
  const _FortuneCard({required this.sign, required this.date});

  final Zodiac sign;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lavender, surface],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: surface, shape: BoxShape.circle),
                child: _SignMark(sign: sign, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sign.label, style: theme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(sign.dates, style: theme.labelMedium?.copyWith(color: muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(dailyFortune(date, sign: sign), style: theme.titleLarge?.copyWith(height: 1.4)),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 6),
          Text('오늘 해 볼 일', style: theme.labelLarge?.copyWith(color: purple)),
          const SizedBox(height: 4),
          Text(sign.tip),
        ],
      ),
    );
  }
}

class _SignTile extends StatelessWidget {
  const _SignTile({required this.sign, required this.selected, required this.onTap});

  final Zodiac sign;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? lavender : surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? purple : border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            child: Column(
              children: [
                _SignMark(sign: sign, size: 22),
                Text(sign.label, textAlign: TextAlign.center,
                    style: theme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text(sign.dates, textAlign: TextAlign.center,
                    style: theme.labelSmall?.copyWith(color: muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignMark extends StatelessWidget {
  const _SignMark({required this.sign, required this.size});

  final Zodiac sign;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      '${sign.symbol}\uFE0E',
      style: TextStyle(fontFamily: 'sans-serif', color: purple, fontSize: size, height: 1.15),
    ),
  );
}
