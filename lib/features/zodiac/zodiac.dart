import 'fortune_details.dart';

enum Zodiac {
  aries('양자리', '3/21–4/19', '떠오른 생각을 작은 행동으로 옮겨 보세요.'),
  taurus('황소자리', '4/20–5/20', '익숙한 공간을 조금 손보면 기분도 달라져요.'),
  gemini('쌍둥이자리', '5/21–6/21', '궁금했던 것을 하나만 골라 끝까지 살펴보세요.'),
  cancer('게자리', '6/22–7/22', '편한 사람과 일상의 작은 소식을 나눠 보세요.'),
  leo('사자자리', '7/23–8/22', '잘해 낸 일 하나를 스스로 인정해 주세요.'),
  virgo('처녀자리', '8/23–9/22', '정리할 일을 하나만 고르면 마음이 가벼워져요.'),
  libra('천칭자리', '9/23–10/22', '다른 사람의 의견을 들은 뒤 내 기준도 확인하세요.'),
  scorpio('전갈자리', '10/23–11/21', '마음에 남은 일을 천천히 들여다볼 시간을 내세요.'),
  sagittarius('사수자리', '11/22–12/21', '평소와 다른 길이나 새로운 주제를 가볍게 탐색해 보세요.'),
  capricorn('염소자리', '12/22–1/19', '먼 목표를 지금 끝낼 수 있는 일 하나로 나눠 보세요.'),
  aquarius('물병자리', '1/20–2/18', '익숙한 문제에 평소와 다른 방법을 시도해 보세요.'),
  pisces('물고기자리', '2/19–3/20', '잠깐 고요한 시간을 두고 지금 기분을 살펴보세요.');

  const Zodiac(this.label, this.dates, this.tip);

  final String label;
  final String dates;
  final String tip;

  static Zodiac? fromName(String? name) {
    for (final sign in values) {
      if (sign.name == name) return sign;
    }
    return null;
  }
}

const _fortunes = [
  '오늘은 작은 시작이 흐름을 바꿔요.',
  '가볍게 건넨 말 한마디가 대화의 시작이 될 수 있어요.',
  '계획에 여백을 두면 더 좋은 선택이 보여요.',
  '서두르지 않고 확인하면 뜻밖의 힌트를 발견할 수 있어요.',
  '완벽한 타이밍을 기다리던 일에 손을 대 보기 좋아요.',
  '오늘은 익숙한 일에서 새로운 재미를 찾기 좋아요.',
  '잠깐 멈추고 우선순위를 살피면 하루가 한결 가벼워져요.',
  '작은 변화에 열린 마음을 두면 선택지가 넓어져요.',
  '혼자 고민하던 일은 다른 관점을 들어 보면 풀릴 수 있어요.',
  '필요한 일에 힘을 모으면 기대보다 수월하게 끝낼 수 있어요.',
  '쌓아 온 습관이 작은 성과로 보이는 날이에요.',
  '오늘은 약속에 여유를 두고 내 속도를 지켜 보세요.',
  '평소 지나치던 것에서 기분 좋은 단서를 찾아보세요.',
  '어렵게 느껴지는 일은 순서를 바꿔 시작해 보세요.',
  '마음에 드는 아이디어를 만나면 바로 메모해 두세요.',
  '도움을 주고받는 일이 하루에 활기를 더해요.',
  '일이 꼬이면 가장 간단한 것부터 하나씩 풀어 보세요.',
  '지금 가진 것 중 하나를 새롭게 써 볼 기회가 있어요.',
  '결론을 서두르기보다 사소한 변화를 지켜보세요.',
  '한 번 더 물어보는 일이 오해를 줄여 줄 수 있어요.',
  '평소와 다른 방식으로 쉬어 가면 기분이 달라져요.',
  '짧은 대화에서 생각을 정리할 실마리를 얻을 수 있어요.',
  '오늘 끝낼 일과 내일로 미룰 일을 나눠 보세요.',
  '정리되지 않은 생각은 말로 풀어 보면 방향이 보여요.',
  '놓치고 있던 사람의 강점을 알아보기 좋은 날이에요.',
  '가까운 목표 하나를 끝내면 다음 일이 한결 쉬워져요.',
  '예전에는 망설였던 선택을 지금 기준으로 살펴보세요.',
  '내가 원하는 바를 짧고 분명하게 말하기 좋아요.',
  '작은 불편을 해결하면 하루가 생각보다 편해질 수 있어요.',
  '결과보다 과정에서 무엇을 배웠는지 돌아보세요.',
  '오늘은 새 일을 늘리기보다 이미 시작한 일을 이어 가기 좋아요.',
];

String dailyFortune(DateTime date, {Zodiac? sign}) =>
    dailyZodiacTheme(date, sign: sign).text;

FortuneTheme dailyZodiacTheme(DateTime date, {Zodiac? sign}) {
  final offset = sign == null ? 0 : (sign.index + 1) * 7;
  final index = (fortuneDay(date) * 5 + offset) %
      (_fortunes.length + extraFortuneThemes.length);
  if (index < _fortunes.length) {
    return (text: _fortunes[index], tip: null, item: null);
  }
  return extraFortuneThemes[index - _fortunes.length];
}

String dailyFortuneTip(DateTime date, int signIndex, String signTip) {
  final actions = [
    signTip,
    '오늘 가장 궁금한 일에 관해 확인할 질문을 하나 적어 보세요.',
    '10분 동안 가장 중요한 일 하나만 진행해 보세요.',
    '잘하고 있는 일 하나를 떠올리고 내일도 이어 갈 방법을 적으세요.',
    '잠시 자리를 벗어나 좋아하는 음악 한 곡을 들어 보세요.',
    '연락을 미뤄 온 사람에게 가벼운 안부를 건네 보세요.',
    '해야 할 일 가운데 꼭 오늘 할 것만 한 가지로 좁혀 보세요.',
    '오늘 새로 알게 된 것을 자기 전에 한 줄로 남겨 보세요.',
  ];
  return actions[(fortuneDay(date) + signIndex) % actions.length];
}
