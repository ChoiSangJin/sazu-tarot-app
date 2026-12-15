const defaultGeminiModel = 'gemini-4-hydrogen';

const geminiModelPresets = [
  defaultGeminiModel,
  'gemini-3.8-flash',
  'gemini-3.5-flash-lite',
];

String? parseGeminiModel(String input) {
  final model = input.trim().replaceFirst(RegExp(r'^models/'), '');
  return RegExp(r'^gemini-[a-zA-Z0-9][a-zA-Z0-9._-]*$').hasMatch(model)
      ? model
      : null;
}
