import 'animal_sign.dart';
import 'fortune_details.dart';
import 'zodiac.dart';

const fortuneSections = <String, String>{
  'overview': '오늘의 총운',
  'work': '일·학업',
  'money': '재물',
  'relationships': '관계',
};

const _work = [
  '할 일이 한꺼번에 들어오면 마감이 가까운 것부터 분리해 보세요. 최소한 어디까지 마칠지 정해 두면 중간에 새 요청이 들어와도 우선순위를 설명하기 쉬워요.',
  '혼자 붙잡고 있던 과제는 중간 결과를 먼저 보여주기 좋은 날이에요. 완성본을 기다리기보다 막힌 부분을 짚어 질문하면 수정 범위가 줄어들 수 있어요.',
  '반복 작업에서 시간을 줄일 방법이 보일 수 있어요. 지난번에 썼던 자료를 다시 열어 보고, 다음에도 쓸 부분을 따로 남겨 보세요.',
  '새 업무로 넘어가기 전에 진행 중인 일을 한 번 정리해 보세요. 다음 행동과 확인할 사람을 기록해 두면 잠깐 자리를 비워도 흐름을 이어가기 좋아요.',
  '배울 것이 많아 보일 때는 바로 써 볼 수 있는 것부터 골라 보세요. 짧은 실습을 한 번 해보면 어디서 막히는지 분명해져요.',
  '회의나 수업 전 궁금한 점을 두 가지로 줄여 보세요. 다룰 범위가 선명해지면 끝난 뒤에 바로 이어서 할 일도 쉽게 정할 수 있어요.',
  '결과를 제출하기 전에 읽는 사람의 입장에서 첫 문단을 확인해 보세요. 목적과 필요한 다음 행동이 먼저 보이면 설명을 반복하는 일이 줄어들 수 있어요.',
];

const _money = [
  '평소 자주 결제하는 항목을 한 번 살펴보기 좋아요. 최근 한 달 동안 실제로 쓴 횟수를 보면 그대로 둘 것과 줄일 것이 구분돼요.',
  '여러 물건을 한꺼번에 사려 했다면 오늘 필요한 것과 다음 주에도 괜찮은 것을 나눠 보세요. 장바구니를 나눠 두면 구매 이유가 선명해져요.',
  '할인율보다 배송비와 이용 조건까지 합친 금액을 확인해 보세요. 자주 쓰지 않는 물건이라면 빌리거나 이미 있는 물건을 활용하는 방법도 있어요.',
  '예정에 없던 지출이 있다면 이번 주 남은 일정까지 함께 살펴보세요. 지출 시점을 옮겨도 되는지 확인하면 당장 결정해야 할 일이 줄어들어요.',
  '함께 쓰는 비용은 금액과 정산 날짜를 미리 맞춰 두기 좋아요. 짧게 기록해 두면 누가 무엇을 냈는지 다시 확인하기 편해요.',
  '작은 결제가 여러 번 겹치기 쉬운 날이에요. 하루가 끝날 때 합계를 한 번 정리하면 남은 예산을 쓰기 편해져요.',
  '전에 마음에 두었던 물건이 다시 눈에 띌 수 있어요. 지금도 쓸 장면이 구체적으로 그려지는지 살펴보고 결정해 보세요.',
];

const _relationships = [
  '대화가 엇갈릴 때는 상대가 말한 내용을 한 번 정리해서 확인해 보세요. 서로 다른 상황을 떠올리고 있었다면 말이 길어지기 전에 방향을 맞출 수 있어요.',
  '연락이 뜸했던 사람에게 짧게 안부를 전하기 좋아요. 오랜만에 본 장소나 함께 했던 작은 일을 이야기하면 답장을 재촉하지 않고도 대화를 열 수 있어요.',
  '약속을 정할 때 가능하다는 말과 확정했다는 말을 구분해 주세요. 답할 수 있는 시간을 알려두면 상대도 자기 일정을 정리하기 쉬워요.',
  '도움을 받았다면 무엇이 도움이 됐는지 구체적으로 전해 보세요. 짧아도 실제로 고마웠던 장면을 이야기하면 마음이 잘 전달돼요.',
  '가까운 사이일수록 상대가 내 사정을 짐작하고 있다고 생각하기 쉬워요. 부탁할 일이 있다면 필요한 시점과 어느 정도의 도움인지 먼저 말해 보세요.',
  '혼자 쉴 시간이 필요하면 다음에 대화할 수 있는 시간을 함께 알려주세요. 지금 답을 미루는 이유를 짧게 전하면 서로 편하게 기다릴 수 있어요.',
  '함께할 일을 고를 때 각자 꼭 원하는 것 하나씩만 먼저 이야기해 보세요. 작은 공통점을 찾으면 나머지 선택은 가볍게 정할 수 있어요.',
];

String fortuneDateKey(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).toIso8601String().split('T').first;

String fortuneSignKey({Zodiac? zodiac, AnimalSign? animal}) => switch ((zodiac, animal)) {
  (_, final sign?) => 'animal-${sign.name}',
  (final sign?, _) => 'zodiac-${sign.name}',
  _ => 'general',
};

Map<String, String> detailedFortune(DateTime date, {Zodiac? zodiac, AnimalSign? animal}) {
  final offset = animal != null ? Zodiac.values.length + animal.index + 1 : (zodiac?.index ?? -1) + 1;
  final day = fortuneDay(date);
  final theme = animal == null ? dailyZodiacTheme(date, sign: zodiac) : dailyAnimalTheme(date, animal);
  return {
    'overview': theme.text,
    'work': _work[(day + offset * 3) % _work.length],
    'money': _money[(day * 2 + offset) % _money.length],
    'relationships': _relationships[(day * 3 + offset * 2) % _relationships.length],
  };
}
