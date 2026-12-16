import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../tarot/result_page.dart';
import 'history_store.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late HistoryStore _store;
  late Future<List<ReadingRecord>> _records;
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _store = context.read<HistoryStore>();
    _records = _store.list();
    _store.addListener(_refresh);
  }

  @override
  void dispose() {
    _store.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() => _records = _store.list());

  Future<void> _delete(ReadingRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('기록을 삭제할까요?'),
        content: const Text('삭제한 타로 기록은 복구할 수 없어요.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('취소')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('삭제')),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await _store.delete(record.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('기록을 삭제할 수 없어요.')),
      );
    }
  }

  Future<void> _toggleFavorite(ReadingRecord record) async {
    try {
      await _store.setFavorite(record.id, !record.favorite);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('즐겨찾기를 저장할 수 없어요.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<ReadingRecord>>(
    future: _records,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(child: TextButton(onPressed: _refresh, child: const Text('기록 다시 불러오기')));
      }
      final records = _favoritesOnly
          ? snapshot.requireData.where((record) => record.favorite).toList()
          : snapshot.requireData;
      final localizations = MaterialLocalizations.of(context);
      return ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: records.isEmpty ? 2 : records.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                label: const Text('즐겨찾기만 보기'),
                selected: _favoritesOnly,
                onSelected: (selected) => setState(() => _favoritesOnly = selected),
              ),
            );
          }
          if (records.isEmpty) {
            return Text(_favoritesOnly ? '즐겨찾기한 풀이가 없어요.' : '저장된 풀이가 없어요.');
          }
          final record = records[index - 1];
          final date = localizations.formatFullDate(record.createdAt);
          final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(record.createdAt));
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              title: Text(record.question, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text('$date $time\n${record.reading.summary}',
                  maxLines: 3, overflow: TextOverflow.ellipsis),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: record.favorite ? '즐겨찾기 해제' : '즐겨찾기 추가',
                    icon: Icon(record.favorite ? Icons.star : Icons.star_border),
                    onPressed: () => _toggleFavorite(record),
                  ),
                  IconButton(
                    tooltip: '기록 삭제',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(record),
                  ),
                ],
              ),
              onTap: () => Navigator.push<void>(context, MaterialPageRoute(
                builder: (_) => ResultPage(
                  question: record.question, spread: record.spread, reading: record.reading,
                ),
              )),
            ),
          );
        },
      );
    },
  );
}
