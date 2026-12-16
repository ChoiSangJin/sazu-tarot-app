import 'fortune_details.dart';

enum AnimalSign {
  rat('쥐띠', '정보를 한곳에 모아 두면 다음 선택이 쉬워져요.'),
  ox('소띠', '지금 하고 있는 일을 한 단계만 더 진행해 보세요.'),
  tiger('호랑이띠', '먼저 움직이되, 시작하기 전에 목표를 한 문장으로 정해 보세요.'),
  rabbit('토끼띠', '조용히 쉬어 갈 시간을 일정에 넣어 보세요.'),
  dragon('용띠', '큰 아이디어에서 오늘 시도할 수 있는 부분을 골라 보세요.'),
  snake('뱀띠', '결정하기 전에 이미 아는 것과 더 확인할 것을 나눠 보세요.'),
  horse('말띠', '짧게 걸으며 다음에 할 일을 생각해 보세요.'),
  goat('양띠', '마음에 드는 공간이나 물건을 정돈해 보세요.'),
  monkey('원숭이띠', '오래 걸리는 일을 더 짧게 할 방법을 하나 시험해 보세요.'),
  rooster('닭띠', '전달하려는 내용을 먼저 한 문장으로 써 보세요.'),
  dog('개띠', '고마웠던 사람에게 짧은 메시지를 보내 보세요.'),
  pig('돼지띠', '오늘 기억하고 싶은 즐거운 일을 하나 적어 보세요.');

  const AnimalSign(this.label, this.tip);

  final String label;
  final String tip;

  static AnimalSign fromBirthYear(int year) => values[(year - 2020) % values.length];

  static AnimalSign? fromName(String? name) {
    for (final sign in values) {
      if (sign.name == name) return sign;
    }
    return null;
  }
}

const _animalFortunes = [
  '작은 약속 하나를 지키면 하루의 리듬이 잡혀요.',
  '지나치던 이야기에 뜻밖의 힌트가 있을 수 있어요.',
  '함께 할 사람에게 먼저 한마디 건네기 좋은 날이에요.',
  '익숙한 일부터 시작하면 새로운 일에도 마음의 여유가 생겨요.',
  '계획에 빈 시간을 두면 재미있는 선택을 발견할 수 있어요.',
  '말하기 전에 한 번 더 들으면 서로의 의도를 이해하기 쉬워요.',
  '결과를 서두르기보다 작은 진전을 챙겨 보세요.',
  '일에 순서를 매기면 복잡했던 하루가 가벼워져요.',
  '잠깐 자리를 옮기는 것만으로도 생각이 정리될 수 있어요.',
  '오래 눈여겨본 것에 질문 하나를 던져 보기 좋아요.',
  '미뤄 둔 사소한 일을 끝내면 마음이 한결 편해져요.',
  '새롭게 시작하는 일에 익숙한 기술을 하나 써 보세요.',
  '혼자 해결하기 어려운 일은 도움을 요청해 보세요.',
  '좋았던 순간을 짧게 남기면 오늘을 더 길게 즐길 수 있어요.',
  '예정이 달라져도 남은 시간에서 할 수 있는 일이 보여요.',
  '오늘은 기분 좋은 습관 하나를 다시 꺼내 보기 좋아요.',
  '말이 엇갈리면 상대가 생각하는 예를 물어보세요.',
  '조금 느리게 진행하면 놓치던 세부를 발견할 수 있어요.',
  '처음부터 다 하려 하기보다 끝낼 수 있는 만큼부터 시작하세요.',
  '일을 시작하기 전에 기대하는 결과를 떠올려 보세요.',
  '눈앞의 선택을 줄이면 마음이 더 또렷해져요.',
  '최근에 잘 풀린 일에서 다시 쓸 만한 방법이 보여요.',
  '마음을 급하게 만드는 일은 실행 시간을 정해 두세요.',
  '조용히 준비하던 일을 가까운 사람과 나누기 좋아요.',
  '오래 고민한 일도 작게 시험하면 부담이 줄어요.',
  '의견이 엇갈릴 때 공통으로 원하는 것을 먼저 찾으세요.',
  '시간을 많이 쓰던 일에서 생략할 수 있는 단계가 보여요.',
  '뜻밖에 빈 시간이 생기면 놓치던 휴식을 챙겨 보세요.',
  '하루를 가볍게 정리할 수 있는 작은 변화가 어울려요.',
  '이미 아는 것에서 출발하면 새로운 시도도 편해져요.',
  '주변의 좋은 습관 하나를 발견해 내 방식으로 써 보세요.',
];

String dailyAnimalFortune(DateTime date, AnimalSign sign) =>
    dailyAnimalTheme(date, sign).text;

FortuneTheme dailyAnimalTheme(DateTime date, AnimalSign sign) {
  final offset = sign.index * 3;
  final index = (fortuneDay(date) * 7 + offset) %
      (_animalFortunes.length + extraFortuneThemes.length);
  if (index < _animalFortunes.length) {
    return (text: _animalFortunes[index], tip: null, item: null);
  }
  return extraFortuneThemes[index - _animalFortunes.length];
}
