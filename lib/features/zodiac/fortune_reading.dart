import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'animal_sign.dart';
import 'detailed_fortune.dart';
import 'fortune_feed.dart';
import 'zodiac.dart';

class FortuneReading extends StatelessWidget {
  const FortuneReading({super.key, required this.date, this.zodiac, this.animal});

  final DateTime date;
  final Zodiac? zodiac;
  final AnimalSign? animal;

  @override
  Widget build(BuildContext context) {
    final fallback = detailedFortune(date, zodiac: zodiac, animal: animal);
    final sign = fortuneSignKey(zodiac: zodiac, animal: animal);
    final feed = context.read<FortuneFeed>();
    final theme = Theme.of(context).textTheme;
    return FutureBuilder<Map<String, dynamic>?>(
      key: ValueKey(fortuneDateKey(date)),
      future: feed.forDate(date),
      builder: (context, snapshot) {
        final entry = snapshot.data?[sign];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final section in fortuneSections.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section.value, style: theme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      _sectionText(entry, section.key) ?? fallback[section.key]!,
                      style: theme.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  String? _sectionText(Object? entry, String section) {
    final text = entry is Map<String, dynamic> ? entry[section] : null;
    return text is String && text.trim().isNotEmpty && text.length <= 1200 ? text : null;
  }
}
