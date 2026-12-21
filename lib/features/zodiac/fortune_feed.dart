import 'dart:convert';

import 'package:http/http.dart' as http;

import 'detailed_fortune.dart';

class FortuneFeed {
  FortuneFeed(this._client);

  static final _url = Uri.https(
    'raw.githubusercontent.com',
    '/ChoiSangJin/sazu-tarot-app/daily-fortune-data/daily-v1.json',
  );

  final http.Client _client;
  String? _requestedDay;
  Future<Map<String, dynamic>?>? _request;

  Future<Map<String, dynamic>?> forDate(DateTime date) {
    final day = fortuneDateKey(date);
    if (_requestedDay != day) {
      _requestedDay = day;
      _request = _load(day);
    }
    return _request!;
  }

  Future<Map<String, dynamic>?> _load(String day) async {
    try {
      final response = await _client.get(_url).timeout(const Duration(seconds: 3));
      if (response.statusCode != 200) return null;
      final feed = jsonDecode(utf8.decode(response.bodyBytes));
      final entry = feed is Map<String, dynamic> ? feed[day] : null;
      return entry is Map<String, dynamic> ? entry : null;
    } on Exception {
      return null;
    }
  }
}
