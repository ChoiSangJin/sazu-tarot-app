import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

enum Spread {
  single('1장 · 핵심 답변', ['핵심']),
  three('3장 · 과거·현재·미래', ['과거', '현재', '미래']),
  action('3장 · 상황·주의점·다음 행동', ['상황', '주의점', '다음 행동']);

  const Spread(this.label, this.positions);
  final String label;
  final List<String> positions;
}

class TarotCard {
  const TarotCard(this.id, this.name, this.englishName, this.arcana,
      this.upright, this.reversed, this.imageFile);

  factory TarotCard.fromJson(Map<String, dynamic> json) => TarotCard(
        json['id'] as String,
        json['name_ko'] as String,
        json['name_en'] as String,
        json['arcana'] as String,
        List<String>.from(json['upright_keywords'] as List),
        List<String>.from(json['reversed_keywords'] as List),
        json['image_file'] as String,
      );

  final String id;
  final String name;
  final String englishName;
  final String arcana;
  final List<String> upright;
  final List<String> reversed;
  final String imageFile;

  Uri get imageUri => Uri.https(
        'raw.githubusercontent.com',
        '/mixvlad/TarotCards/840b84d012c6b74dc1634fa2d00d1b21f5b28093/'
            'tarot/rider-waite/720px/$imageFile',
      );
}

class DrawnCard {
  const DrawnCard(this.card, this.position, this.reversed);
  final TarotCard card;
  final String position;
  final bool reversed;

  List<String> get keywords => reversed ? card.reversed : card.upright;

  String get direction => reversed ? '역방향' : '정방향';

  Map<String, Object> toPrompt() => {
        'card_name': card.name,
        'direction': direction,
        'position': position,
        'traditional_keywords': keywords,
      };
}

class TarotDeck {
  const TarotDeck(this.cards);
  final List<TarotCard> cards;

  static Future<TarotDeck> load() async {
    final source = await rootBundle.loadString('assets/data/tarot_cards.json');
    final rows = jsonDecode(source) as List;
    return TarotDeck(
      rows.map((row) => TarotCard.fromJson(row as Map<String, dynamic>)).toList(),
    );
  }

  List<DrawnCard> draw(Spread spread, {Random? random}) {
    final rng = random ?? Random();
    final shuffled = [...cards]..shuffle(rng);
    return [
      for (final (index, position) in spread.positions.indexed)
        DrawnCard(shuffled[index], position, rng.nextBool()),
    ];
  }
}

String requiredText(Object? value) {
  if (value is! String || value.trim().isEmpty) {
    throw const FormatException('필수 텍스트가 비어 있습니다.');
  }
  return value.trim();
}

class CardInterpretation {
  const CardInterpretation(this.cardName, this.direction, this.meaning);

  factory CardInterpretation.fromJson(Map<String, dynamic> json) {
    final direction = requiredText(json['direction']);
    if (direction != '정방향' && direction != '역방향') {
      throw const FormatException('카드 방향이 올바르지 않습니다.');
    }
    return CardInterpretation(requiredText(json['card_name']), direction,
        requiredText(json['meaning']));
  }

  final String cardName;
  final String direction;
  final String meaning;

  Map<String, String> toJson() => {
        'card_name': cardName,
        'direction': direction,
        'meaning': meaning,
      };
}

class TarotReading {
  const TarotReading(this.summary, this.keywords, this.cards, this.advice, {this.isBasic = false});

  factory TarotReading.fromJson(Map<String, dynamic> json) {
    final keywords = json['keywords'];
    final cards = json['card_interpretations'];
    if (keywords is! List || keywords.length != 3 ||
        cards is! List || (cards.length != 1 && cards.length != 3)) {
      throw const FormatException('키워드 또는 카드 개수가 올바르지 않습니다.');
    }
    return TarotReading(
      requiredText(json['summary']),
      keywords.map(requiredText).toList(),
      cards.map((card) {
        if (card is! Map<String, dynamic>) {
          throw const FormatException('카드 해석 형식이 올바르지 않습니다.');
        }
        return CardInterpretation.fromJson(card);
      }).toList(),
      requiredText(json['action_advice']),
      isBasic: json['is_basic'] == true,
    );
  }

  final String summary;
  final List<String> keywords;
  final List<CardInterpretation> cards;
  final String advice;
  final bool isBasic;

  Map<String, Object> toJson() => {
        'summary': summary,
        'keywords': keywords,
        'card_interpretations': cards.map((card) => card.toJson()).toList(),
        'action_advice': advice,
        if (isBasic) 'is_basic': true,
      };
}
