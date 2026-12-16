import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../tarot/gemini_service.dart';
import 'gemini_model.dart';
import 'settings_store.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const _links = MethodChannel('sazu_tarot/links');

  late final TextEditingController _key;
  static const _custom = 'custom';
  late final TextEditingController _customModel;
  late String _model;
  String? _modelError;
  bool _loadingModels = false;
  bool _visible = false;
  bool _saving = false;
  bool _testing = false;
  String? _testResult;
  bool get _busy => _saving || _loadingModels || _testing;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsStore>();
    _key = TextEditingController(text: settings.apiKey);
    final isPreset = geminiModelPresets.contains(settings.model);
    _model = isPreset ? settings.model : _custom;
    _customModel = TextEditingController(text: isPreset ? '' : settings.model);
  }

  @override
  void dispose() {
    _key.dispose();
    _customModel.dispose();
    super.dispose();
  }

  Future<void> _openApiKeyPage() async {
    try {
      if (await _links.invokeMethod<bool>('openGeminiApiKey') == true) {
        return;
      }
    } on PlatformException {
      // Show the same fallback when Android cannot open a browser.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('브라우저에서 aistudio.google.com/apikey를 열어 주세요.')),
    );
  }

  Future<void> _save() async {
    final model = parseGeminiModel(_model == _custom ? _customModel.text : _model);
    if (model == null) {
      setState(() => _modelError = 'gemini-로 시작하는 모델 ID를 입력하세요.');
      return;
    }
    setState(() {
      _modelError = null;
      _saving = true;
    });
    String message;
    try {
      await context.read<SettingsStore>().save(_key.text, model);
      message = '설정을 저장했어요.';
    } catch (_) {
      message = '설정을 저장할 수 없어요. 다시 시도해 주세요.';
    }
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _testConnection() async {
    final service = context.read<GeminiService>();
    final model = _model == _custom ? _customModel.text : _model;
    setState(() {
      _testing = true;
      _testResult = null;
    });
    var result = '연결 성공. 선택한 모델에서 응답을 받았어요.';
    try {
      await service.testConnection(_key.text, model);
    } on GeminiException catch (error) {
      result = error.message;
    } finally {
      if (mounted) {
        setState(() {
          _testing = false;
          _testResult = result;
        });
      }
    }
  }

  Future<void> _findModels() async {
    setState(() => _loadingModels = true);
    try {
      final models = await context.read<GeminiService>().listGenerationModels(_key.text);
      if (!mounted) return;
      final selected = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('내 키로 사용 가능한 모델'),
          children: [
            if (models.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('이 키에 표시되는 Gemini 생성 모델이 없어요.'),
              ),
            for (final model in models)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, model),
                child: Text(model),
              ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기'),
            ),
          ],
        ),
      );
      if (!mounted || selected == null) return;
      setState(() {
        _model = geminiModelPresets.contains(selected) ? selected : _custom;
        if (_model == _custom) _customModel.text = selected;
        _modelError = null;
        _testResult = null;
      });
    } on GeminiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text('Gemini 연결', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      const Text('Google AI Studio에서 발급한 키를 입력하세요. 풀이를 요청할 때 질문과 뽑은 카드 정보가 Gemini로 전송됩니다.'),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _openApiKeyPage,
        icon: const Icon(Icons.open_in_new),
        label: const Text('Gemini API 키 발급'),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _key,
        obscureText: !_visible,
        autocorrect: false,
        enableSuggestions: false,
        enabled: !_busy,
        onChanged: (_) {
          if (_testResult != null) setState(() => _testResult = null);
        },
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
        key: ValueKey(_model),
        isExpanded: true,
        initialValue: _model,
        decoration: const InputDecoration(labelText: 'Gemini 모델'),
        items: [
          for (final model in geminiModelPresets)
            DropdownMenuItem(
              value: model,
              child: Text(model == defaultGeminiModel ? '$model (기본값)' : model),
            ),
          const DropdownMenuItem(value: _custom, child: Text('직접 입력')),
        ],
        onChanged: _busy ? null : (value) {
          if (value == null) return;
          setState(() {
            _model = value;
            _modelError = null;
            _testResult = null;
          });
        },
      ),
      if (_model == _custom) ...[
        const SizedBox(height: 12),
        TextField(
          controller: _customModel,
          enabled: !_busy,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: 'Gemini 모델 ID',
            errorText: _modelError,
          ),
          onChanged: (_) {
            setState(() {
              _modelError = null;
              _testResult = null;
            });
          },
        ),
      ],
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy ? null : _findModels,
        child: Text(_loadingModels ? '모델 찾는 중…' : '내 키로 사용 가능한 모델 찾기'),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _busy ? null : _testConnection,
        child: Text(_testing ? '연결 확인 중…' : '연결 테스트'),
      ),
      if (_testResult case final result?)
        Semantics(liveRegion: true, child: Text(result)),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(_saving ? '저장 중…' : '설정 저장'),
      ),
      const SizedBox(height: 12),
      const Text('저장된 키를 삭제하려면 입력란을 비우고 저장하세요.'),
    ],
  );
}
