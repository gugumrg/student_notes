import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  static const _itemsKey = 'checklistItems';
  static const _checkedKey = 'checklistChecked';

  final TextEditingController _controller = TextEditingController();
  final List<ChecklistItem> _items = [];
  bool _loading = true;

  int get _completedCount => _items.where((item) => item.checked).length;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final titles = prefs.getStringList(_itemsKey) ?? [];
    final checked = prefs.getStringList(_checkedKey) ?? [];
    if (!mounted) return;

    setState(() {
      _items
        ..clear()
        ..addAll(List.generate(
          titles.length,
          (index) => ChecklistItem(
            titles[index],
            index < checked.length && checked[index] == '1',
          ),
        ));
      _loading = false;
    });
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _itemsKey,
      _items.map((item) => item.title).toList(),
    );
    await prefs.setStringList(
      _checkedKey,
      _items.map((item) => item.checked ? '1' : '0').toList(),
    );
  }

  Future<void> _addItem() async {
    final title = _controller.text.trim();
    if (title.isEmpty) return;

    setState(() {
      _items.add(ChecklistItem(title, false));
      _controller.clear();
    });
    await _saveItems();
  }

  Future<void> _toggleItem(int index, bool? value) async {
    setState(() => _items[index].checked = value ?? false);
    await _saveItems();
  }

  Future<void> _removeItem(int index) async {
    final removed = _items.removeAt(index);
    setState(() {});
    await _saveItems();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"'${removed.title}'" dihapus'),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () async {
            setState(() => _items.insert(index.clamp(0, _items.length), removed));
            await _saveItems();
          },
        ),
      ),
    );
  }

  Future<void> _showAddDialog() async {
    _controller.clear();
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah checklist'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Apa yang perlu dilakukan?',
              prefixIcon: Icon(Icons.check_circle_outline_rounded),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Tuliskan nama tugas terlebih dahulu'
                : null,
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext);
                _addItem();
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext);
                _addItem();
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _items.isEmpty ? 0.0 : _completedCount / _items.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checklist'),
        actions: [
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Text(
                  '$_completedCount/${_items.length}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_items.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.insights_rounded,
                                    color: Color(0xFF6750A4)),
                                const SizedBox(width: 9),
                                const Expanded(
                                  child: Text(
                                    'Progres hari ini',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                Text(
                                  '${(progress * 100).round()}%',
                                  style: const TextStyle(
                                    color: Color(0xFF6750A4),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 9,
                                backgroundColor: const Color(0xFFECE6FA),
                                color: const Color(0xFF6750A4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ' $_completedCount dari ${_items.length} tugas selesai',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: _items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.checklist_rounded,
                                    size: 64, color: Color(0xFF9A8DBB)),
                                const SizedBox(height: 16),
                                const Text(
                                  'Mulai dari satu langkah kecil',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                const Text(
                                  'Tambahkan tugas agar progres belajarmu lebih teratur.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black54),
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: _showAddDialog,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Buat checklist'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 9),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return Dismissible(
                              key: ValueKey('checklist-${index}-${item.title}'),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _removeItem(index),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 22),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Icon(Icons.delete_outline_rounded,
                                    color: Colors.red.shade700),
                              ),
                              child: Card(
                                child: CheckboxListTile(
                                  value: item.checked,
                                  onChanged: (value) =>
                                      _toggleItem(index, value),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  activeColor: const Color(0xFF6750A4),
                                  title: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      decoration: item.checked
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                      color: item.checked
                                          ? Colors.black45
                                          : null,
                                    ),
                                  ),
                                  secondary: Icon(
                                    item.checked
                                        ? Icons.check_circle_rounded
                                        : Icons.circle_outlined,
                                    color: item.checked
                                        ? const Color(0xFF4C9A78)
                                        : Colors.black26,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class ChecklistItem {
  final String title;
  bool checked;

  ChecklistItem(this.title, this.checked);
}
