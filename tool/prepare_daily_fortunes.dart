// The publisher runs on standalone Dart without a Flutter package config.
// ignore_for_file: avoid_relative_lib_imports

import 'dart:convert';
import 'dart:io';

import '../lib/features/zodiac/animal_sign.dart';
import '../lib/features/zodiac/detailed_fortune.dart';
import '../lib/features/zodiac/zodiac.dart';

void main() {
  final koreaNow = DateTime.now().toUtc().add(const Duration(hours: 9));
  final today = DateTime.utc(koreaNow.year, koreaNow.month, koreaNow.day);
  final days = <String, Map<String, Map<String, String>>>{};
  for (var offset = -1; offset <= 4; offset++) {
    final date = today.add(Duration(days: offset));
    days[fortuneDateKey(date)] = {
      fortuneSignKey(): detailedFortune(date),
      for (final sign in Zodiac.values)
        fortuneSignKey(zodiac: sign): detailedFortune(date, zodiac: sign),
      for (final sign in AnimalSign.values)
        fortuneSignKey(animal: sign): detailedFortune(date, animal: sign),
    };
  }
  stdout.writeln(jsonEncode(days));
}
