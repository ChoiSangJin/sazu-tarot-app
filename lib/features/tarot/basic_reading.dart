import 'models.dart';

enum ReadingTopic {
  general('일상', '', '오늘 바꿀 수 있는 행동 하나를 적고 10분만 실천해 보세요.'),
  love('연애', '지금 내 연애에서 가장 살펴봐야 할 점은 무엇인가요?',
      '상대에게 바라는 것 한 가지를 적고 내 감정을 주어로 말해 보세요.'),
  career('직장/이직', '지금 내 커리어에서 어떤 방향을 고려해 볼까요?',
      '고민 중인 선택지마다 가장 중요한 조건을 하나씩 적어 비교해 보세요.'),
  money('금전', '지금 내 소비와 저축 습관에서 무엇을 돌아봐야 할까요?',
      '최근 소비 하나를 돌아보고 다음에 지킬 기준을 한 문장으로 적어 보세요.'),
  relationships('인간관계', '이 관계를 더 잘 이해하기 위해 무엇을 살펴봐야 할까요?',
      '최근 대화에서 사실과 내 추측을 한 줄씩 나눠 적어 보세요.');

  const ReadingTopic(this.label, this.question, this.advice);
  final String label;
  final String question;
  final String advice;
}

TarotReading basicReading(ReadingTopic topic, List<DrawnCard> cards) {
  final keywords = cards.expand((card) => card.keywords).toSet().take(3).toList();
  for (final fallback in ['관찰', '성찰', '실천']) {
    if (keywords.length == 3) break;
    if (!keywords.contains(fallback)) keywords.add(fallback);
  }
  final focus = cards.length == 1 ? cards.first : cards[1];
  return TarotReading(
    '${topic.label} 고민에서 ${focus.keywords.first}에 주목해 보세요.',
    keywords,
    [
      for (final card in cards)
        CardInterpretation(card.card.name, card.direction, _meaning(card)),
    ],
    topic.advice,
    isBasic: true,
  );
}

String _meaning(DrawnCard card) {
  final themes = card.keywords.join(' · ');
  return switch (card.position) {
    '과거' => '지금까지 이어진 경험에서 ‘$themes’와 연결되는 순간을 떠올려 보세요.',
    '현재' || '상황' => '현재 상황에 ‘$themes’가 어떻게 드러나는지 살펴보세요.',
    '미래' => '앞으로 선택할 수 있는 방향을 ‘$themes’를 단서로 생각해 보세요.',
    '주의점' => '‘$themes’ 때문에 놓치기 쉬운 부분이 있는지 점검해 보세요.',
    '다음 행동' => '‘$themes’를 힌트 삼아 지금 할 수 있는 가장 작은 행동을 골라 보세요.',
    _ => '‘$themes’를 단서로 고민을 다시 바라보고, 내가 바꿀 수 있는 부분을 찾아보세요.',
  };
}
