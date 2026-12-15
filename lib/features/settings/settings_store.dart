import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  SettingsStore(this.preferences);

  static const models = ['gemini-2.5-flash', 'gemini-2.5-flash-lite', 'gemini-2.5-pro'];
  final SharedPreferencesAsync preferences;

  String apiKey = '';
  String model = models.first;

  Future<void> load() async {
    apiKey = await preferences.getString('gemini_api_key') ?? '';
    final savedModel = await preferences.getString('gemini_model');
    model = models.contains(savedModel) ? savedModel! : models.first;
    notifyListeners();
  }

  Future<void> save(String key, String selectedModel) async {
    final trimmed = key.trim();
    await preferences.setString('gemini_model', selectedModel);
    if (trimmed.isEmpty) {
      await preferences.remove('gemini_api_key');
    } else {
      await preferences.setString('gemini_api_key', trimmed);
    }
    apiKey = trimmed;
    model = selectedModel;
    notifyListeners();
  }
}
