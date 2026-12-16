import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'models.dart';

class TarotCardArt extends StatefulWidget {
  const TarotCardArt({super.key, required this.card, required this.reversed, this.offline = false});

  final TarotCard card;
  final bool reversed;
  final bool offline;

  @override
  State<TarotCardArt> createState() => _TarotCardArtState();
}

class _TarotCardArtState extends State<TarotCardArt> {
  int _attempt = 0;

  Widget _orient(Widget image) => RotatedBox(
    quarterTurns: widget.reversed ? 2 : 0,
    child: image,
  );

  @override
  Widget build(BuildContext context) {
    if (widget.offline) {
      return _orient(Image.asset(
        'assets/tarot/daily/${widget.card.imageFile}',
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ));
    }
    final url = widget.card.imageUri.toString();
    return CachedNetworkImage(
      key: ValueKey((url, _attempt)),
      imageUrl: url,
      memCacheWidth: 540,
      imageBuilder: (_, provider) => _orient(Image(
        image: provider, fit: BoxFit.contain, excludeFromSemantics: true,
      )),
      placeholder: (_, _) => const Center(
        child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (_, _, _) => ColoredBox(
        color: lavender,
        child: Center(
          child: IconButton(
            tooltip: '카드 그림 다시 불러오기',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _attempt++),
          ),
        ),
      ),
    );
  }
}
