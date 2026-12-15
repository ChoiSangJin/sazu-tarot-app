import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings_store.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _key;
  late String _model;
  bool _visible = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsStore>();
    _key = TextEditingController(text: settings.apiKey);
    _model = settings.model;
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    String message;
    try {
      await context.read<SettingsStore>().save(_key.text, _model);
      message = '설정을 저장했어요.';
    } catch (_) {
      message = '설정을 저장할 수 없어요. 다시 시도해 주세요.';
    }
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text('Gemini 연결', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text('Google AI Studio에서 발급한 키를 입력하세요. 풀이를 요청할 때 질문과 뽑은 카드 정보가 Gemini로 전송됩니다.'),
      const SizedBox(height: 24),
      TextField(
        controller: _key,
        obscureText: !_visible,
        autocorrect: false,
        enableSuggestions: false,
        enabled: !_saving,
        decoration: InputDecoration(
          labelText: 'Gemini API 키',
          suffixIcon: IconButton(
            tooltip: _visible ? '키 숨기기' : '키 표시',
            icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _visible = !_visible),
          ),
        ),
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(
        initialValue: _model,
        decoration: const InputDecoration(labelText: 'Gemini 모델'),
        items: [
          for (final model in SettingsStore.models)
            DropdownMenuItem(value: model, child: Text(model)),
        ],
        onChanged: _saving ? null : (model) => setState(() => _model = model!),
      ),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? '저장 중…' : '설정 저장'),
      ),
      const SizedBox(height: 12),
      const Text('저장된 키를 삭제하려면 입력란을 비우고 저장하세요.'),
    ],
  );
}
