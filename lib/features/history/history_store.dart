import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../tarot/models.dart';

class ReadingRecord {
  const ReadingRecord(this.id, this.createdAt, this.question, this.spread, this.reading, this.favorite);

  factory ReadingRecord.fromRow(Map<String, Object?> row) => ReadingRecord(
        row['id'] as int,
        DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
        row['question'] as String,
        Spread.values.byName(row['spread'] as String),
        TarotReading.fromJson(jsonDecode(row['result'] as String) as Map<String, dynamic>),
        row['favorite'] == 1,
      );

  final int id;
  final DateTime createdAt;
  final String question;
  final Spread spread;
  final TarotReading reading;
  final bool favorite;
}

class HistoryStore extends ChangeNotifier {
  Future<Database>? _database;

  Future<Database> _open() async {
    final filename = path.join(await getDatabasesPath(), 'sazu_tarot.db');
    return openDatabase(
      filename,
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE readings ADD COLUMN favorite INTEGER NOT NULL DEFAULT 0');
        }
      },
      onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE readings (
          id INTEGER PRIMARY KEY,
          created_at INTEGER NOT NULL,
          question TEXT NOT NULL,
          spread TEXT NOT NULL,
          result TEXT NOT NULL,
          favorite INTEGER NOT NULL DEFAULT 0
        )
      ''');
      },
    );
  }

  Future<Database> get database async {
    try {
      return await (_database ??= _open());
    } catch (_) {
      _database = null;
      rethrow;
    }
  }

  Future<List<ReadingRecord>> list() async {
    final rows = await (await database).query(
      'readings', orderBy: 'created_at DESC, id DESC');
    return rows.map(ReadingRecord.fromRow).toList();
  }

  Future<void> save(String question, Spread spread, TarotReading reading) async {
    await (await database).insert('readings', {
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'question': question,
      'spread': spread.name,
      'result': jsonEncode(reading.toJson()),
    });
    notifyListeners();
  }

  Future<void> setFavorite(int id, bool favorite) async {
    await (await database).update(
      'readings',
      {'favorite': favorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    notifyListeners();
  }

  Future<void> delete(int id) async {
    await (await database).delete('readings', where: 'id = ?', whereArgs: [id]);
    notifyListeners();
  }
}
