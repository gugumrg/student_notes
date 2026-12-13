import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Deterministic, on-device study analysis. No network, model download, or API key.
class OfflineStudyTask {
  final String title;
  final DateTime deadline;

  const OfflineStudyTask({required this.title, required this.deadline});
}

class OfflineStudyReport {
  final int noteCount;
  final int checklistCount;
  final int completedChecklistCount;
  final List<OfflineStudyTask> activeTasks;
  final int overdueCount;
  final int dueTodayCount;
  final int dueSoonCount;
  final String headline;
  final String recommendation;

  const OfflineStudyReport({
    required this.noteCount,
    required this.checklistCount,
    required this.completedChecklistCount,
    required this.activeTasks,
    required this.overdueCount,
    required this.dueTodayCount,
    required this.dueSoonCount,
    required this.headline,
    required this.recommendation,
  });

  int get pendingChecklistCount => checklistCount - completedChecklistCount;
  double get checklistProgress =>
      checklistCount == 0 ? 0 : completedChecklistCount / checklistCount;
  OfflineStudyTask? get nextTask =>
      activeTasks.isEmpty ? null : activeTasks.first;
}

class OfflineStudyAnalyzer {
  const OfflineStudyAnalyzer();

  Future<OfflineStudyReport> analyze({DateTime? now}) async {
    final current = now ?? DateTime.now();
    final prefs = await SharedPreferences.getInstance();

    final notes = prefs.getStringList('notes') ?? const <String>[];
    final checklistTitles =
        prefs.getStringList('checklistItems') ?? const <String>[];
    final checklistStates =
        prefs.getStringList('checklistChecked') ?? const <String>[];

    final completed = List<int>.generate(
      checklistTitles.length,
      (index) => index < checklistStates.length &&
              checklistStates[index] == '1'
          ? 1
          : 0,
    ).fold<int>(0, (total, value) => total + value);

    final tasks = <OfflineStudyTask>[];
    for (final raw in prefs.getStringList('tasks') ?? const <String>[]) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map) continue;
        final title = (decoded['title'] ?? '').toString().trim();
        final dateValue = decoded['scheduledDateTime'];
        if (title.isEmpty || dateValue == null) continue;
        tasks.add(OfflineStudyTask(
          title: title,
          deadline: DateTime.parse(dateValue.toString()),
        ));
      } catch (_) {
        // Skip malformed legacy entries without affecting other saved data.
      }
    }

    tasks.sort((a, b) => a.deadline.compareTo(b.deadline));
    final overdue = tasks.where((task) => task.deadline.isBefore(current)).length;
    final dueToday = tasks.where((task) =>
        _sameDay(task.deadline, current) &&
        !task.deadline.isBefore(current)).length;
    final dueSoon = tasks.where((task) =>
        task.deadline.isAfter(current) &&
        task.deadline.difference(current) <= const Duration(hours: 24)).length;

    final headline = overdue > 0
        ? '$overdue tugas perlu segera ditangani'
        : dueToday > 0
            ? '$dueToday tugas memiliki tenggat hari ini'
            : dueSoon > 0
                ? '$dueSoon tugas mendekati tenggat'
                : tasks.isEmpty
                    ? 'Ruang belajarmu siap diatur'
                    : 'Jadwal tugasmu relatif aman';

    final recommendation = overdue > 0
        ? 'Mulai dari tugas yang paling lama terlambat. Pecah menjadi langkah kecil dan selesaikan satu per satu.'
        : dueToday > 0
            ? 'Utamakan tugas yang tenggatnya hari ini. Sisihkan waktu untuk memeriksa hasil sebelum dikumpulkan.'
            : dueSoon > 0
                ? 'Kerjakan tugas terdekat lebih dulu agar tidak menumpuk menjelang tenggat.'
                : checklistTitles.isNotEmpty && completed < checklistTitles.length
                    ? 'Selesaikan satu item checklist berikutnya untuk menjaga progres belajarmu.'
                    : tasks.isEmpty && checklistTitles.isEmpty
                        ? 'Tambahkan tugas atau checklist agar analisis prioritas dapat membantumu.'
                        : 'Pertahankan ritme belajar. Tinjau kembali agenda saat menambahkan tugas baru.';

    return OfflineStudyReport(
      noteCount: notes.length,
      checklistCount: checklistTitles.length,
      completedChecklistCount: completed,
      activeTasks: List.unmodifiable(tasks),
      overdueCount: overdue,
      dueTodayCount: dueToday,
      dueSoonCount: dueSoon,
      headline: headline,
      recommendation: recommendation,
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
