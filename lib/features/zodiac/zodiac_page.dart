import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../settings/settings_store.dart';
import '../share/fortune_share_button.dart';
import 'animal_sign.dart';
import 'fortune_details.dart';
import 'fortune_reading.dart';
import 'zodiac.dart';

class ZodiacPage extends StatefulWidget {
  const ZodiacPage({super.key, required this.date});

  final DateTime date;

  @override
  State<ZodiacPage> createState() => _ZodiacPageState();
}

typedef _Sign = ({String label, String asset, String? dates, String tip});

class _ZodiacPageState extends State<ZodiacPage> {
  bool _animal = false;
  bool _saving = false;
  bool _showPicker = false;

  Future<void> _save(Future<void> Function() save) async {
    setState(() => _saving = true);
    try {
      await save();
      if (mounted) setState(() => _showPicker = false);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('선택을 저장할 수 없어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _chooseBirthYear() async {
    final form = GlobalKey<FormState>();
    var year = 0;
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('출생연도로 띠 찾기'),
        content: Form(
          key: form,
          child: TextFormField(
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '출생연도',
              hintText: '예: 1996',
              helperText: '양력 1월 1일 기준으로 계산해요.',
            ),
            validator: (value) {
              final input = int.tryParse(value?.trim() ?? '');
              return input == null || input < 1900 || input > widget.date.year
                  ? '1900년부터 올해까지 입력하세요.'
                  : null;
            },
            onSaved: (value) => year = int.parse(value!.trim()),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              form.currentState!.save();
              Navigator.pop(context, year);
            },
            child: const Text('계산하기'),
          ),
        ],
      ),
    );
    if (!mounted || result == null) return;
    final sign = AnimalSign.fromBirthYear(result);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$result년생은 ${sign.label}예요'),
        content: const Text('양력 1월 1일 기준의 간편 계산입니다. 다른 띠를 원하면 목록에서 직접 선택할 수 있어요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('${sign.label} 저장'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final settings = context.read<SettingsStore>();
    await _save(() => settings.saveAnimalSign(sign));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsStore>();
    final zodiac = settings.zodiac;
    final animal = settings.animalSign;
    final selected = _animal ? animal?.index : zodiac?.index;
    final kind = _animal ? '띠' : '별자리';
    final signs = <_Sign>[
      if (_animal)
        for (final sign in AnimalSign.values)
          (label: sign.label, asset: 'assets/fortune/animals/${sign.name}.svg', dates: null, tip: sign.tip)
      else
        for (final sign in Zodiac.values)
          (label: sign.label, asset: 'assets/fortune/western/${sign.name}.svg', dates: sign.dates, tip: sign.tip),
    ];
    final fortune = _animal && animal != null
        ? dailyAnimalTheme(widget.date, animal)
        : dailyZodiacTheme(widget.date, sign: zodiac);
    final showPicker = selected == null || _showPicker;
    final theme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('별자리 운세')),
            ButtonSegment(value: true, label: Text('띠별 운세')),
          ],
          selected: {_animal},
          onSelectionChanged: _saving ? null : (selection) {
            setState(() {
              _animal = selection.single;
              _showPicker = false;
            });
          },
        ),
        const SizedBox(height: 18),
        Text(MaterialLocalizations.of(context).formatFullDate(widget.date),
            style: theme.labelLarge?.copyWith(color: muted)),
        const SizedBox(height: 14),
        if (selected == null)
          Text('내 $kind 선택', style: theme.headlineSmall)
        else ...[
          _FortuneCard(
            sign: signs[selected],
            fortune: fortune,
            reading: FortuneReading(
              date: widget.date,
              zodiac: _animal ? null : zodiac,
              animal: _animal ? animal : null,
            ),
            tip: fortune.tip ?? dailyFortuneTip(widget.date, selected, signs[selected].tip),
            luckyColor: luckyColorFor(widget.date, selected + (_animal ? Zodiac.values.length : 0)),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FortuneShareButton(date: widget.date, title: signs[selected].label, fortune: fortune.text),
              TextButton(
                onPressed: _saving ? null : () => setState(() => _showPicker = !_showPicker),
                child: Text(_showPicker ? '선택 목록 닫기' : '$kind 바꾸기'),
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        if (_animal && showPicker) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _saving ? null : _chooseBirthYear,
              child: const Text('출생연도로 띠 찾기'),
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (showPicker)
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
                for (final (index, option) in signs.indexed)
                  SizedBox(
                    width: width,
                    child: _SignTile(
                      sign: option,
                      selected: selected == index,
                      onTap: _saving || selected == index ? null : () => _save(
                        () => _animal
                            ? settings.saveAnimalSign(AnimalSign.values[index])
                            : settings.saveZodiac(Zodiac.values[index]),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => showLicensePage(context: context, applicationName: '별빛 타로'),
            child: const Text('아이콘 출처 및 라이선스'),
          ),
        ),
      ],
    );
  }
}

class _FortuneCard extends StatelessWidget {
  const _FortuneCard({
    required this.sign,
    required this.fortune,
    required this.reading,
    required this.tip,
    required this.luckyColor,
  });

  final _Sign sign;
  final FortuneTheme fortune;
  final Widget reading;
  final LuckyColor luckyColor;
  final String tip;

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
                    if (sign.dates case final dates?)
                      Text(dates, style: theme.labelMedium?.copyWith(color: muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          reading,
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 6),
          Text('오늘 해 볼 일', style: theme.labelLarge?.copyWith(color: purple)),
          const SizedBox(height: 4),
          Text(tip),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(
                avatar: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(luckyColor.argb),
                    shape: BoxShape.circle,
                    border: Border.all(color: border),
                  ),
                  child: const SizedBox.square(dimension: 14),
                ),
                label: Text('행운의 색 · ${luckyColor.name}'),
              ),
              if (fortune.item case final item?)
                Chip(
                  avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                  label: Text('행운의 물건 · $item'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SignTile extends StatelessWidget {
  const _SignTile({required this.sign, required this.selected, required this.onTap});

  final _Sign sign;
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
                if (sign.dates case final dates?)
                  Text(dates, textAlign: TextAlign.center,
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

  final _Sign sign;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.asset(
      sign.asset,
      width: size,
      height: size,
      colorFilter: sign.dates == null ? null : const ColorFilter.mode(purple, BlendMode.srcIn),
    ),
  );
}
