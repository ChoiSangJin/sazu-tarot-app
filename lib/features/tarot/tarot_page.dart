import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../history/history_store.dart';
import '../settings/settings_page.dart';
import '../settings/settings_store.dart';
import 'basic_reading.dart';
import 'gemini_service.dart';
import 'models.dart';
import 'result_page.dart';
import 'tarot_card_art.dart';

class TarotPage extends StatefulWidget {
  const TarotPage({super.key});

  @override
  State<TarotPage> createState() => _TarotPageState();
}

class _TarotPageState extends State<TarotPage> {
  final _question = TextEditingController();
  final _form = GlobalKey<FormState>();
  ReadingTopic _topic = ReadingTopic.general;
  Spread _spread = Spread.single;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _draw() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final question = _question.text.trim();
    final spread = _spread;
    final cards = context.read<TarotDeck>().draw(spread);
    await Navigator.push<void>(context, MaterialPageRoute(
      builder: (_) => _DrawPage(question: question, spread: spread, cards: cards, topic: _topic),
    ));
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Container(
          height: 142,
          decoration: BoxDecoration(
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(24),
            gradient: const RadialGradient(
              radius: 1.25, colors: [lavender, background],
            ),
          ),
          child: const Center(child: _CardEmblem(size: 100)),
        ),
        const SizedBox(height: 24),
        Text('어떤 고민이 있나요?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 6, children: [
          for (final topic in ReadingTopic.values)
            ChoiceChip(
              label: Text(topic.label),
              selected: _topic == topic,
              onSelected: (_) {
                setState(() => _topic = topic);
                if (_question.text.trim().isEmpty ||
                    ReadingTopic.values.any((item) => item.question == _question.text)) {
                  _question.text = topic.question;
                }
              },
            ),
        ]),
        const SizedBox(height: 12),
        TextFormField(
          controller: _question, minLines: 3, maxLines: 5, maxLength: 500,
          keyboardType: TextInputType.multiline,
          decoration: const InputDecoration(
            labelText: '타로에 묻고 싶은 질문',
            alignLabelWithHint: true,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? '질문을 입력해 주세요.' : null,
        ),
        const SizedBox(height: 16),
        Text('스프레드', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final spread in Spread.values)
            ChoiceChip(
              label: Text(spread.label), selected: _spread == spread,
              onSelected: (_) => setState(() => _spread = spread),
            ),
        ]),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _draw, icon: const Icon(Icons.auto_awesome),
          label: const Text('카드 뽑기'),
        ),
      ],
    ),
  );
}

class _DrawPage extends StatefulWidget {
  const _DrawPage({required this.question, required this.spread, required this.cards, required this.topic});
  final String question;
  final Spread spread;
  final List<DrawnCard> cards;
  final ReadingTopic topic;

  @override
  State<_DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<_DrawPage> {
  final _revealed = <int>{};
  bool _busy = false;
  String? _error;
  bool _geminiError = false;
  bool _waitingForGemini = false;
  bool _showGeminiSettings = false;
  TarotReading? _reading;
  TarotReading? _savedBasic;

  Future<void> _editSettings() => Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Gemini 설정')),
      body: const SafeArea(child: SettingsPage()),
    )),
  );

  Future<void> _interpret({required bool useGemini}) async {
    final settings = context.read<SettingsStore>();
    if (useGemini && settings.apiKey.isEmpty) {
      await _editSettings();
      return;
    }
    final service = context.read<GeminiService>();
    final history = context.read<HistoryStore>();
    setState(() {
      _error = null;
      _geminiError = false;
      _showGeminiSettings = false;
      _waitingForGemini = useGemini;
      _busy = true;
    });
    try {
      final pending = _reading;
      final reading = !useGemini && _savedBasic != null
          ? _savedBasic!
          : pending != null && pending.isBasic != useGemini
          ? pending
          : useGemini
              ? await service.interpret(
                  key: settings.apiKey, model: settings.model,
                  question: widget.question, cards: widget.cards,
                )
              : basicReading(widget.topic, widget.cards);
      _reading = reading;
      if (!identical(reading, _savedBasic)) {
        await history.save(widget.question, widget.spread, reading);
        if (reading.isBasic) _savedBasic = reading;
      }
      if (!mounted) return;
      if (reading.isBasic) {
        final upgrade = await Navigator.push<bool>(context, MaterialPageRoute(
          builder: (context) => ResultPage(
            question: widget.question,
            spread: widget.spread,
            reading: reading,
            onGemini: () => Navigator.pop(context, true),
          ),
        ));
        if (mounted && upgrade == true) {
          setState(() => _busy = false);
          await _interpret(useGemini: true);
        }
        return;
      }
      Navigator.pushReplacement<void, void>(context, MaterialPageRoute(
        builder: (_) => ResultPage(
          question: widget.question, spread: widget.spread, reading: reading,
        ),
      ));
    } on GeminiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _geminiError = true;
          _showGeminiSettings = error.checkSettings;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = '풀이를 기기에 저장할 수 없어요. 다시 저장해 주세요.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('카드 펼치기'), automaticallyImplyLeading: !_busy),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(widget.question, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(_revealed.length == widget.cards.length
              ? '카드를 모두 확인했어요.' : '카드를 탭해 한 장씩 뒤집으세요.'),
          const SizedBox(height: 24),
          LayoutBuilder(builder: (context, constraints) => Wrap(
            alignment: WrapAlignment.center, spacing: 12, runSpacing: 16,
            children: [
              for (final (index, drawn) in widget.cards.indexed)
                SizedBox(
                  width: math.min(
                    160.0,
                    widget.cards.length == 1
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 24) / 3,
                  ),
                  child: TarotDrawCard(
                    drawn: drawn, revealed: _revealed.contains(index),
                    reveal: () => setState(() => _revealed.add(index)),
                  ),
                ),
            ],
          )),
          const SizedBox(height: 24),
          if (_error case final error?) ...[
            Semantics(liveRegion: true, child: Text(error)),
            if (_showGeminiSettings)
              TextButton(
                onPressed: _busy ? null : _editSettings,
                child: const Text('Gemini 설정 수정'),
              ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _busy || _revealed.length != widget.cards.length
                ? null : () => _interpret(useGemini: false),
            child: const Text('기본 풀이'),
          ),
          OutlinedButton(
            onPressed: _busy || _revealed.length != widget.cards.length
                ? null : () => _interpret(useGemini: true),
            child: Text(_geminiError ? '같은 카드로 Gemini 재시도' : 'Gemini로 자세히 보기'),
          ),
          if (_busy) ...[
            const LinearProgressIndicator(),
            if (_waitingForGemini) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: const Text('Gemini가 풀이를 작성하고 있어요. 최대 75초까지 걸릴 수 있어요.'),
              ),
            ],
          ],
        ],
      ),
    ),
  );
}

class TarotDrawCard extends StatelessWidget {
  const TarotDrawCard({super.key, required this.drawn, required this.revealed, required this.reveal, this.offline = false});
  final DrawnCard drawn;
  final bool revealed;
  final VoidCallback reveal;
  final bool offline;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(drawn.position, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Material(
        color: surface,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: gold), borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: !revealed,
          label: revealed ? null : '${drawn.position} 카드 뒤집기',
          child: InkWell(
            onTap: revealed ? null : reveal,
            child: AspectRatio(
              aspectRatio: 0.62,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: revealed
                    ? TarotCardArt(
                        key: const ValueKey('front'),
                        card: drawn.card,
                        reversed: drawn.reversed,
                        offline: offline,
                      )
                    : const ColoredBox(
                        key: ValueKey('back'),
                        color: lavender,
                        child: SizedBox.expand(
                          child: Center(child: _CardEmblem(size: 68)),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
      if (revealed) ...[
        const SizedBox(height: 8),
        Text(drawn.card.name, textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall),
        Text(drawn.direction, style: const TextStyle(color: muted)),
      ],
    ],
  );
}

class _CardEmblem extends StatelessWidget {
  const _CardEmblem({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size), painter: _EmblemPainter(),
  );
}

class _EmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final paint = Paint()..color = gold..style = PaintingStyle.stroke..strokeWidth = 1.2;
    canvas.drawCircle(const Offset(50, 50), 45, paint);
    canvas.drawCircle(const Offset(50, 50), 40, paint..color = gold.withValues(alpha: .35));
    paint.color = gold;
    canvas.drawPath(
      Path()..moveTo(47, 24)
        ..cubicTo(12, 38, 29, 79, 57, 74)
        ..cubicTo(65, 72, 71, 66, 75, 59)
        ..cubicTo(55, 69, 36, 49, 47, 24)..close(),
      paint,
    );
    canvas.drawPath(
      Path()..moveTo(63, 24)
        ..quadraticBezierTo(64, 34, 74, 35)
        ..quadraticBezierTo(64, 36, 63, 46)
        ..quadraticBezierTo(62, 36, 52, 35)
        ..quadraticBezierTo(62, 34, 63, 24)..close(),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _EmblemPainter oldDelegate) => false;
}
