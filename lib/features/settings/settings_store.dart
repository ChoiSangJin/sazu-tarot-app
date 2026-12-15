import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../zodiac/animal_sign.dart';
import '../zodiac/zodiac.dart';
import 'gemini_model.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this.preferences);

  final SharedPreferencesAsync preferences;

  static const _animalKey = 'animal_sign';
  static const _zodiacKey = 'zodiac_sign';

  Zodiac? zodiac;
  AnimalSign? animalSign;
  String apiKey = '';
  String model = defaultGeminiModel;

  Future<void> load() async {
    animalSign = AnimalSign.fromName(await preferences.getString(_animalKey));
    zodiac = Zodiac.fromName(await preferences.getString(_zodiacKey));
    apiKey = await preferences.getString('gemini_api_key') ?? '';
    final savedModel = await preferences.getString('gemini_model');
    final selectionSaved = await preferences.getBool('gemini_model_selection_saved');
    model = savedModel == null ||
            (savedModel == 'gemini-2.5-flash' && selectionSaved != true)
        ? defaultGeminiModel
        : parseGeminiModel(savedModel) ?? defaultGeminiModel;
    notifyListeners();
  }

  Future<void> saveAnimalSign(AnimalSign sign) async {
    await preferences.setString(_animalKey, sign.name);
    animalSign = sign;
    notifyListeners();
  }

  Future<void> saveZodiac(Zodiac sign) async {
    await preferences.setString(_zodiacKey, sign.name);
    zodiac = sign;
    notifyListeners();
  }

  Future<void> save(String key, String selectedModel) async {
    final trimmed = key.trim();
    final canonicalModel = parseGeminiModel(selectedModel);
    if (canonicalModel == null) throw const FormatException('Invalid model ID');
    await preferences.setBool('gemini_model_selection_saved', true);
    await preferences.setString('gemini_model', canonicalModel);
    if (trimmed.isEmpty) {
      await preferences.remove('gemini_api_key');
    } else {
      await preferences.setString('gemini_api_key', trimmed);
    }
    apiKey = trimmed;
    model = canonicalModel;
    notifyListeners();
  }
}
