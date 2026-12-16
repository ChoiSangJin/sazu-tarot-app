import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';

class FortuneShareButton extends StatefulWidget {
  const FortuneShareButton({
    super.key, required this.date, required this.title, required this.fortune,
  });

  final DateTime date;
  final String title;
  final String fortune;

  @override
  State<FortuneShareButton> createState() => _FortuneShareButtonState();
}

class _FortuneShareButtonState extends State<FortuneShareButton> {
  bool _sharing = false;

  Future<void> _share() async {
    final date = MaterialLocalizations.of(context).formatFullDate(widget.date);
    final title = widget.title;
    final fortune = widget.fortune;
    final box = context.findRenderObject() as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    setState(() => _sharing = true);
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawColor(background, BlendMode.src);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(36, 36, 648, 648), const Radius.circular(36)),
        Paint()..color = lavender,
      );
      const lines = [
        (height: 84.0, size: 30.0, color: purple),
        (height: 183.0, size: 25.0, color: muted),
        (height: 255.0, size: 52.0, color: foreground),
        (height: 377.0, size: 32.0, color: foreground),
      ];
      for (final (index, text) in ['별빛 타로', date, title, fortune].indexed) {
        final line = lines[index];
        final painter = TextPainter(
          text: TextSpan(text: text, style: TextStyle(
            color: line.color, fontSize: line.size, fontFamily: 'Pretendard',
            fontWeight: index == 2 ? FontWeight.w700 : FontWeight.w500,
            height: 1.4,
          )),
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.center,
        )..layout(minWidth: 528, maxWidth: 528);
        painter.paint(canvas, Offset(96, line.height));
        painter.dispose();
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(720, 720);
      picture.dispose();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('PNG encoding failed');
      if (!mounted) return;
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            mimeType: 'image/png')],
        fileNameOverrides: const ['starlight-fortune.png'],
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('운세 카드를 공유할 수 없어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _sharing ? null : _share,
    icon: const Icon(Icons.share_outlined),
    label: Text(_sharing ? '공유 준비 중…' : '운세 카드 공유'),
  );
}
