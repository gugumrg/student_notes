import 'package:flutter/material.dart';

import 'schedule_store.dart';

const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  List<ClassSchedule> _schedules = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await ScheduleStore.load();
    if (!mounted) return;
    setState(() {
      _schedules = items;
      _loading = false;
    });
  }

  Future<void> _save() async {
    await ScheduleStore.save(_schedules);
  }

  Future<void> _addSchedule() async {
    final titleController = TextEditingController();
    final timeController = TextEditingController();
    String selectedDay = _days[0];
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<ClassSchedule>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah jadwal kelas'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Nama mata pelajaran'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama jadwal wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedDay,
                    decoration: const InputDecoration(labelText: 'Hari'),
                    items: _days
                        .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => selectedDay = value);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: timeController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Jam',
                      hintText: 'Pilih waktu',
                      suffixIcon: Icon(Icons.access_time_rounded),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.now(),
                      );
                      if (picked != null) {
                        timeController.text = picked.format(context);
                      }
                    },
                    validator: (value) => value == null || value.isEmpty
                        ? 'Jam jadwal wajib dipilih'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  dialogContext,
                  ClassSchedule(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    day: selectedDay,
                    title: titleController.text.trim(),
                    time: timeController.text,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    timeController.dispose();

    if (result == null || !mounted) return;
    setState(() => _schedules.add(result));
    await _save();
  }

  Future<void> _editSchedule(ClassSchedule item) async {
    final titleController = TextEditingController(text: item.title);
    final timeController = TextEditingController(text: item.time);
    String selectedDay = _days.contains(item.day) ? item.day : _days[0];
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<ClassSchedule>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit jadwal'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Nama mata pelajaran'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama jadwal wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedDay,
                  decoration: const InputDecoration(labelText: 'Hari'),
                  items: _days
                      .map((day) => DropdownMenuItem(value: day, child: Text(day)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => selectedDay = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: timeController,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Jam', suffixIcon: Icon(Icons.access_time)),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (picked != null) timeController.text = picked.format(context);
                  },
                  validator: (value) => value == null || value.isEmpty
                      ? 'Jam wajib dipilih'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  dialogContext,
                  ClassSchedule(
                    id: item.id,
                    day: selectedDay,
                    title: titleController.text.trim(),
                    time: timeController.text,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    timeController.dispose();
    if (result == null || !mounted) return;
    setState(() {
      final index = _schedules.indexWhere((entry) => entry.id == item.id);
      if (index != -1) _schedules[index] = result;
    });
    await _save();
  }

  Future<void> _deleteSchedule(ClassSchedule item) async {
    final index = _schedules.indexWhere((entry) => entry.id == item.id);
    if (index == -1) return;
    setState(() => _schedules.removeAt(index));
    await _save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Jadwal "${item.title}" dihapus'),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: () async {
            setState(() => _schedules.insert(index.clamp(0, _schedules.length), item));
            await _save();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal kelas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSchedule,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah jadwal'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                for (final day in _days) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 8),
                    child: Text(day, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  ..._schedules.where((item) => item.day == day).map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.menu_book_rounded)),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(item.time),
                        onTap: () => _editSchedule(item),
                        trailing: IconButton(
                          tooltip: 'Hapus jadwal',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _deleteSchedule(item),
                        ),
                      ),
                    ),
                  ),
                ],
                if (_schedules.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: Center(child: Text('Belum ada jadwal. Tambahkan jadwal kelas pertamamu.')),
                  ),
              ],
            ),
    );
  }
}
