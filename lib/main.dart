import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'features/zodiac/fortune_feed.dart';
import 'features/zodiac/zodiac_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Tabler Icons (MIT)'],
      await rootBundle.loadString('assets/fortune/TABLER-LICENSE.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      const ['Twemoji by Twitter, Inc. and other contributors (CC BY 4.0)'],
      'https://github.com/jdecked/twemoji\n'
      'Graphics unchanged.\n\n${await rootBundle.loadString('assets/fortune/TWEMOJI-LICENSE.txt')}',
    );
  });
  runApp(const TarotApp());
}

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
    title: '별빛 타로',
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
          Provider(create: (context) => FortuneFeed(context.read<http.Client>())),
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
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  Timer? _midnight;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshDate);
    _refreshDate();
  }

  void _refreshDate() {
    final now = DateTime.now();
    if (!DateUtils.isSameDay(now, _date)) {
      setState(() => _date = DateUtils.dateOnly(now));
    }
    _midnight?.cancel();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _refreshDate);
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(const ['별빛 타로', '맞춤형 타로', '운세', '설정'][_index]),
      actions: [
        if (_index == 1)
          IconButton(
            tooltip: '타로 기록',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('타로 기록')),
                body: const SafeArea(child: HistoryPage()),
              )),
            ),
          ),
      ],
    ),
    body: SafeArea(
      child: IndexedStack(index: _index, children: [
        DailyTarotPage(
          key: ValueKey(_date),
          date: _date,
          openTarot: () => setState(() => _index = 1),
        ),
        const TarotPage(),
        ZodiacPage(date: _date),
        const SettingsPage(),
      ]),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.wb_twilight), label: '오늘'),
        NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: '타로'),
        NavigationDestination(icon: Icon(Icons.stars_outlined), label: '운세'),
        NavigationDestination(icon: Icon(Icons.settings_outlined), label: '설정'),
      ],
    ),
  );
}
