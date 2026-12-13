import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'schedule_store.dart';

enum _ResultType { note, checklist, task, schedule }

class _SearchResult {
  final _ResultType type;
  final String title;
  final String description;

  const _SearchResult(this.type, this.title, this.description);

  String get category {
    switch (type) {
      case _ResultType.note:
        return 'Catatan';
      case _ResultType.checklist:
        return 'Checklist';
      case _ResultType.task:
        return 'Tugas';
      case _ResultType.schedule:
        return 'Jadwal';
    }
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  final List<_SearchResult> _allItems = [];
  bool _loading = true;

  List<_SearchResult> get _results {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return [];
    return _allItems.where((item) =>
      item.title.toLowerCase().contains(query) ||
      item.description.toLowerCase().contains(query) ||
      item.category.toLowerCase().contains(query)
    ).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() => _loading = true);
    await _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final items = <_SearchResult>[];

    for (final raw in prefs.getStringList('notes') ?? <String>[]) {
      try {
        final value = jsonDecode(raw);
        if (value is Map) {
          final title = (value['judul'] ?? '').toString();
          final body = (value['deskripsi'] ?? '').toString();
          if (title.isNotEmpty || body.isNotEmpty) {
            items.add(_SearchResult(_ResultType.note, title, body));
          }
        }
      } catch (_) {
        // Ignore malformed legacy note entries.
      }
    }

    final checklistTitles = prefs.getStringList('checklistItems') ?? <String>[];
    final checked = prefs.getStringList('checklistChecked') ?? <String>[];
    for (var index = 0; index < checklistTitles.length; index++) {
      final status = index < checked.length && checked[index] == '1'
          ? 'Selesai'
          : 'Belum selesai';
      items.add(_SearchResult(
        _ResultType.checklist,
        checklistTitles[index],
        status,
      ));
    }

    for (final raw in prefs.getStringList('tasks') ?? <String>[]) {
      try {
        final value = jsonDecode(raw);
        if (value is Map) {
          items.add(_SearchResult(
            _ResultType.task,
            (value['title'] ?? '').toString(),
            (value['content'] ?? '').toString(),
          ));
        } else {
          items.add(_SearchResult(_ResultType.task, raw, ''));
        }
      } catch (_) {
        items.add(_SearchResult(_ResultType.task, raw, ''));
      }
    }

    final schedules = await ScheduleStore.load();
    for (final item in schedules) {
      items.add(_SearchResult(
        _ResultType.schedule,
        item.title,
        [item.day, item.time].where((part) => part.isNotEmpty).join(' • '),
      ));
    }

    if (!mounted) return;
    setState(() {
      _allItems
        ..clear()
        ..addAll(items);
      _loading = false;
    });
  }

  void _openResult(_SearchResult item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _SearchDetailPage(result: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari'),
        actions: [
          IconButton(
            tooltip: 'Perbarui hasil pencarian',
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: TextField(
              controller: _controller,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari catatan, tugas, atau jadwal',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _controller.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _controller.text.trim().isEmpty
                    ? const _SearchEmpty(
                        title: 'Temukan yang kamu cari',
                        message: 'Cari catatan, checklist, tugas, dan jadwal dari satu tempat.',
                      )
                    : results.isEmpty
                        ? const _SearchEmpty(
                            title: 'Tidak ada hasil',
                            message: 'Coba kata kunci yang berbeda.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            itemCount: results.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = results[index];
                              return Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    child: Icon(_iconFor(item.type)),
                                  ),
                                  title: Text(
                                    item.title,
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: Text(
                                    item.description.isEmpty ? item.category : '${item.category} • ${item.description}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const Icon(Icons.chevron_right_rounded),
                                  onTap: () => _openResult(item),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(_ResultType type) {
    switch (type) {
      case _ResultType.note:
        return Icons.sticky_note_2_outlined;
      case _ResultType.checklist:
        return Icons.checklist_rounded;
      case _ResultType.task:
        return Icons.assignment_outlined;
      case _ResultType.schedule:
        return Icons.calendar_month_outlined;
    }
  }
}

class _SearchDetailPage extends StatelessWidget {
  final _SearchResult result;

  const _SearchDetailPage({required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(result.category)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(result.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          if (result.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(result.description, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

class _SearchEmpty extends StatelessWidget {
  final String title;
  final String message;

  const _SearchEmpty({required this.title, required this.message});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_rounded, size: 54, color: Color(0xFF9A8DBB)),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      );
}
