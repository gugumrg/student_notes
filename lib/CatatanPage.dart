import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CatatanPage extends StatefulWidget {
  const CatatanPage({super.key});
  @override
  State<CatatanPage> createState() => _CatatanPageState();
}

class _CatatanPageState extends State<CatatanPage> {
  final _searchController = TextEditingController();
  List<Map<String, String>> _notes = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _loadNotes(); }
  @override
  void dispose() { _searchController.dispose(); super.dispose(); }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('notes') ?? [];
    final loaded = <Map<String, String>>[];
    for (final raw in stored) {
      try {
        final value = jsonDecode(raw);
        if (value is Map) loaded.add({'judul': (value['judul'] ?? '').toString(), 'deskripsi': (value['deskripsi'] ?? '').toString()});
      } catch (_) { /* Skip invalid legacy entries. */ }
    }
    if (!mounted) return;
    setState(() { _notes = loaded; _loading = false; });
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('notes', _notes.map((item) => jsonEncode(item)).toList());
  }

  List<Map<String, String>> get _visibleNotes {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _notes;
    return _notes.where((item) => (item['judul'] ?? '').toLowerCase().contains(query) || (item['deskripsi'] ?? '').toLowerCase().contains(query)).toList();
  }

  Future<void> _editNote({int? index}) async {
    final title = TextEditingController(text: index == null ? '' : _notes[index]['judul']);
    final body = TextEditingController(text: index == null ? '' : _notes[index]['deskripsi']);
    final formKey = GlobalKey<FormState>();
    final saved = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, useSafeArea: true, backgroundColor: Colors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          decoration: const BoxDecoration(color: Color(0xFFF7F6FB), borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          child: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(5))),),
            const SizedBox(height: 20),
            Text(index == null ? 'Catatan baru' : 'Edit catatan', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            TextFormField(controller: title, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Judul catatan', prefixIcon: Icon(Icons.title_rounded)), validator: (v) => v == null || v.trim().isEmpty ? 'Judul wajib diisi' : null),
            const SizedBox(height: 12),
            TextFormField(controller: body, minLines: 5, maxLines: 9, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Tulis catatanmu...', alignLabelWithHint: true), validator: (v) => v == null || v.trim().isEmpty ? 'Isi catatan wajib diisi' : null),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(sheetContext, true); }, icon: const Icon(Icons.save_rounded), label: const Text('Simpan catatan'))),
          ]))),
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        final item = {'judul': title.text.trim(), 'deskripsi': body.text.trim()};
        if (index == null) { _notes.insert(0, item); } else { _notes[index] = item; }
      });
      await _saveNotes();
    }
    title.dispose(); body.dispose();
  }

  Future<void> _deleteNote(int index) async {
    final deleted = _notes[index];
    setState(() => _notes.removeAt(index));
    await _saveNotes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Catatan "${deleted['judul']}" dihapus'), action: SnackBarAction(label: 'Urungkan', onPressed: () async { setState(() => _notes.insert(index.clamp(0, _notes.length), deleted)); await _saveNotes(); })));
  }

  @override
  Widget build(BuildContext context) {
    final notes = _visibleNotes;
    return Scaffold(
      appBar: AppBar(title: const Text('Catatan'), actions: [Padding(padding: const EdgeInsets.only(right: 18), child: Center(child: Text('${_notes.length} catatan', style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600))))]),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _editNote(), icon: const Icon(Icons.add_rounded), label: const Text('Catatan baru')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: TextField(controller: _searchController, onChanged: (_) => setState(() {}), decoration: InputDecoration(hintText: 'Cari judul atau isi catatan', prefixIcon: const Icon(Icons.search_rounded), suffixIcon: _searchController.text.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded))))),
        Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : notes.isEmpty ? _EmptyNotes(searching: _searchController.text.isNotEmpty, onAdd: () => _editNote()) : ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100), itemCount: notes.length, separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, visibleIndex) {
            final item = notes[visibleIndex]; final index = _notes.indexOf(item);
            return Dismissible(key: ValueKey('${item['judul']}-$index'), direction: DismissDirection.endToStart, confirmDismiss: (_) async { await _deleteNote(index); return false; },
              background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 22), decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(18)), child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade700)),
              child: Card(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: () => _editNote(index: index), child: Padding(padding: const EdgeInsets.all(17), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFECE6FA), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.sticky_note_2_outlined, color: Color(0xFF6750A4))),
                const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item['judul'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 6), Text(item['deskripsi'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.4, color: Colors.black54)),
                ])), const SizedBox(width: 6), const Icon(Icons.more_horiz_rounded, color: Colors.black38),
              ])))));
          },
        )),
      ]),
    );
  }
}

class _EmptyNotes extends StatelessWidget {
  final bool searching; final VoidCallback onAdd;
  const _EmptyNotes({required this.searching, required this.onAdd});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.menu_book_rounded, size: 58, color: Color(0xFF9A8DBB)), const SizedBox(height: 14),
    Text(searching ? 'Catatan tidak ditemukan' : 'Belum ada catatan', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6), Text(searching ? 'Coba kata kunci lain.' : 'Simpan ide, materi, dan hal penting di sini.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
    if (!searching) ...[const SizedBox(height: 16), OutlinedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Buat catatan pertama'))],
  ])));
}