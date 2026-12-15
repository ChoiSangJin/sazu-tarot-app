import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'models.dart';

class TarotCardArt extends StatelessWidget {
  const TarotCardArt({super.key, required this.card, required this.reversed});

  final TarotCard card;
  final bool reversed;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: reversed ? 2 : 0,
    child: Image.network(
      card.imageUri.toString(),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.contain,
      cacheWidth: 540,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, loadedSynchronously) =>
          loadedSynchronously || frame != null ? child : const _CardPlaceholder(),
      errorBuilder: (_, _, _) => const _CardPlaceholder(),
    ),
  );
}

class _CardPlaceholder extends StatelessWidget {
  const _CardPlaceholder();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: lavender,
    child: Center(child: Icon(Icons.auto_awesome_outlined, color: purple)),
  );
}
