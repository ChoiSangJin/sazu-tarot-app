import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/theme.dart';
import 'features/daily/daily_tarot_page.dart';
import 'features/history/history_page.dart';
import 'features/history/history_store.dart';
import 'features/settings/settings_page.dart';
import 'features/settings/settings_store.dart';
import 'features/tarot/gemini_service.dart';
import 'features/tarot/models.dart';
import 'features/tarot/tarot_page.dart';

void main() => runApp(const TarotApp());

class TarotApp extends StatefulWidget {
  const TarotApp({super.key});

  @override
  State<TarotApp> createState() => _TarotAppState();
}

class _TarotAppState extends State<TarotApp> {
  final _settings = SettingsStore(SharedPreferencesAsync());
  late Future<TarotDeck> _boot = _initialize();

  Future<TarotDeck> _initialize() async {
    await _settings.load();
    return TarotDeck.load();
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  Widget _app(Widget home) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: '사주 타로',
    locale: const Locale('ko'),
    supportedLocales: const [Locale('ko')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: appTheme(),
    home: home,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<TarotDeck>(
    future: _boot,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _app(Scaffold(body: Center(child: TextButton(
          onPressed: () => setState(() => _boot = _initialize()),
          child: const Text('앱 다시 불러오기'),
        ))));
      }
      if (!snapshot.hasData) {
        return _app(const Scaffold(body: Center(child: CircularProgressIndicator())));
      }
      return MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: _settings),
          ChangeNotifierProvider(create: (_) => HistoryStore()),
          Provider.value(value: snapshot.requireData),
          Provider(create: (_) => http.Client(), dispose: (_, client) => client.close()),
          Provider(create: (context) => GeminiService(context.read<http.Client>())),
        ],
        child: _app(const _Home()),
      );
    },
  );
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(const ['오늘의 타로', '맞춤형 타로', '타로 기록', '설정'][_index])),
    body: SafeArea(
      child: IndexedStack(index: _index, children: [
        DailyTarotPage(openTarot: () => setState(() => _index = 1)),
        TarotPage(openSettings: () => setState(() => _index = 3)),
        const HistoryPage(),
        const SettingsPage(),
      ]),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.wb_twilight), label: '오늘'),
        NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: '타로'),
        NavigationDestination(icon: Icon(Icons.history), label: '기록'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), label: '설정'),
      ],
    ),
  );
}
