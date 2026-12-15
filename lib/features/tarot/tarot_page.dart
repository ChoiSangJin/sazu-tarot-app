import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../history/history_store.dart';
import '../settings/settings_store.dart';
import 'gemini_service.dart';
import 'models.dart';
import 'result_page.dart';

class TarotPage extends StatefulWidget {
  const TarotPage({super.key, required this.openSettings});

  final VoidCallback openSettings;

  @override
  State<TarotPage> createState() => _TarotPageState();
}

class _TarotPageState extends State<TarotPage> {
  final _question = TextEditingController();
  final _form = GlobalKey<FormState>();
  static const _presets = {
    '연애': '지금 내 연애에서 가장 살펴봐야 할 점은 무엇인가요?',
    '직장/이직': '지금 내 커리어에서 어떤 방향을 고려해 볼까요?',
    '금전': '지금 내 소비와 저축 습관에서 무엇을 돌아봐야 할까요?',
    '인간관계': '이 관계를 더 잘 이해하기 위해 무엇을 살펴봐야 할까요?',
  };
  Spread _spread = Spread.single;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _draw() async {
    if (!_form.currentState!.validate()) return;
    if (context.read<SettingsStore>().apiKey.isEmpty) {
      final open = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Gemini API 키가 필요해요'),
          content: const Text('카드 풀이를 받으려면 설정에서 Google AI Studio API 키를 저장하세요.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('닫기')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('설정 열기')),
          ],
        ),
      );
      if (mounted && open == true) widget.openSettings();
      return;
    }
    FocusScope.of(context).unfocus();
    final question = _question.text.trim();
    final spread = _spread;
    final cards = context.read<TarotDeck>().draw(spread);
    await Navigator.push<void>(context, MaterialPageRoute(
      builder: (_) => _DrawPage(question: question, spread: spread, cards: cards),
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
              radius: 1.25, colors: [Color(0xFF2B2350), background],
            ),
          ),
          child: const Center(child: _CardEmblem(size: 100)),
        ),
        const SizedBox(height: 24),
        Text('어떤 고민이 있나요?', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 6, children: [
          for (final preset in _presets.entries)
            ActionChip(label: Text(preset.key), onPressed: () {
              _question.text = preset.value;
              _question.selection = TextSelection.collapsed(offset: _question.text.length);
            }),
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
  const _DrawPage({required this.question, required this.spread, required this.cards});
  final String question;
  final Spread spread;
  final List<DrawnCard> cards;

  @override
  State<_DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<_DrawPage> {
  final _revealed = <int>{};
  bool _busy = false;
  String? _error;
  TarotReading? _reading;

  Future<void> _interpret() async {
    final settings = context.read<SettingsStore>();
    final service = context.read<GeminiService>();
    final history = context.read<HistoryStore>();
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final reading = _reading ??= await service.interpret(
        key: settings.apiKey, model: settings.model,
        question: widget.question, cards: widget.cards,
      );
      await history.save(widget.question, widget.spread, reading);
      if (!mounted) return;
      Navigator.pushReplacement<void, void>(context, MaterialPageRoute(
        builder: (_) => ResultPage(
          question: widget.question, spread: widget.spread, reading: reading,
        ),
      ));
    } on GeminiException catch (error) {
      if (mounted) setState(() => _error = error.message);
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
                  width: math.min(160.0, (constraints.maxWidth - 12) / 2),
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
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _busy || _revealed.length != widget.cards.length ? null : _interpret,
            child: Text(_busy ? '풀이 확인 중…' : _reading != null ? '다시 저장' : '풀이 받기'),
          ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    ),
  );
}

class TarotDrawCard extends StatelessWidget {
  const TarotDrawCard({super.key, required this.drawn, required this.revealed, required this.reveal});
  final DrawnCard drawn;
  final bool revealed;
  final VoidCallback reveal;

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
            child: SizedBox(
              height: 186,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    alignment: Alignment.center, scale: animation, child: child,
                  ),
                  child: revealed
                    ? Padding(
                        key: const ValueKey('front'),
                        padding: const EdgeInsets.all(10),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Transform.rotate(angle: drawn.reversed ? math.pi : 0,
                              child: const Icon(Icons.auto_awesome, color: gold)),
                          const SizedBox(height: 7),
                          Text(drawn.card.name, textAlign: TextAlign.center, maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall),
                          const SizedBox(height: 7),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B2350),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              child: Text(drawn.direction, style: Theme.of(context).textTheme.labelSmall),
                            ),
                          ),
                        ]),
                      )
                    : const _CardEmblem(key: ValueKey('back'), size: 68),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _CardEmblem extends StatelessWidget {
  const _CardEmblem({super.key, required this.size});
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
