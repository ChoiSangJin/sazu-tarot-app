import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sazu_tarot_app/features/zodiac/animal_sign.dart';
import 'package:sazu_tarot_app/features/zodiac/zodiac.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('birth years follow the twelve-year cycle', () {
    expect(AnimalSign.fromBirthYear(1996), AnimalSign.rat);
    expect(AnimalSign.fromBirthYear(2024), AnimalSign.dragon);
    expect(AnimalSign.fromBirthYear(2025), AnimalSign.snake);
    expect(AnimalSign.fromBirthYear(2026), AnimalSign.horse);
    expect(AnimalSign.fromBirthYear(2019), AnimalSign.pig);
    expect({for (var year = 2020; year < 2032; year++) AnimalSign.fromBirthYear(year)}, hasLength(12));
  });

  test('animal fortunes are stable by local day and vary across the signs', () {
    final date = DateTime(2026, 12, 15);
    final fortune = dailyAnimalFortune(date, AnimalSign.tiger);
    expect(dailyAnimalFortune(DateTime(2026, 12, 15, 23, 59), AnimalSign.tiger), fortune);
    expect(dailyAnimalFortune(DateTime(2026, 12, 16), AnimalSign.tiger), isNot(fortune));
    expect({for (final sign in AnimalSign.values) dailyAnimalFortune(date, sign)}, hasLength(12));
  });

  test('all 24 fortune icons are bundled as local SVGs', () async {
    for (final path in [
      for (final sign in Zodiac.values) 'western/${sign.name}',
      for (final sign in AnimalSign.values) 'animals/${sign.name}',
    ]) {
      expect(await rootBundle.loadString('assets/fortune/$path.svg'), contains('<svg'));
    }
  });
}
