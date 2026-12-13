import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_notes/ai/offline_study_analyzer.dart';

void main() {
  const analyzer = OfflineStudyAnalyzer();
  final now = DateTime(2026, 12, 13, 8);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('analyzes overdue, today, and upcoming tasks offline', () async {
    SharedPreferences.setMockInitialValues({
      'notes': ['{"judul":"Fisika","deskripsi":"Hukum Newton"}'],
      'checklistItems': ['Baca bab 1', 'Kerjakan latihan'],
      'checklistChecked': ['1', '0'],
      'tasks': [
        '{"title":"Tugas terlambat","scheduledDateTime":"2026-12-12T09:00:00.000"}',
        '{"title":"Kumpulkan makalah","scheduledDateTime":"2026-12-13T15:00:00.000"}',
        '{"title":"Persiapan ujian","scheduledDateTime":"2026-12-14T07:00:00.000"}',
      ],
    });

    final report = await analyzer.analyze(now: now);

    expect(report.noteCount, 1);
    expect(report.checklistCount, 2);
    expect(report.completedChecklistCount, 1);
    expect(report.overdueCount, 1);
    expect(report.dueTodayCount, 1);
    expect(report.dueSoonCount, 2);
    expect(report.nextTask?.title, 'Tugas terlambat');
    expect(report.headline, '1 tugas perlu segera ditangani');
  });

  test('ignores malformed task records and handles empty data', () async {
    SharedPreferences.setMockInitialValues({
      'tasks': ['not-json', '{"title":"Tanpa tanggal"}'],
    });

    final report = await analyzer.analyze(now: now);

    expect(report.activeTasks, isEmpty);
    expect(report.overdueCount, 0);
    expect(report.checklistProgress, 0);
    expect(report.headline, 'Ruang belajarmu siap diatur');
  });

  test('calculates checklist progress and next task', () async {
    SharedPreferences.setMockInitialValues({
      'checklistItems': ['Satu', 'Dua', 'Tiga'],
      'checklistChecked': ['1', '1', '0'],
      'tasks': [
        '{"title":"Tugas besok","scheduledDateTime":"2026-12-14T10:00:00.000"}',
      ],
    });

    final report = await analyzer.analyze(now: now);

    expect(report.checklistProgress, closeTo(2 / 3, 0.0001));
    expect(report.pendingChecklistCount, 1);
    expect(report.nextTask?.title, 'Tugas besok');
    expect(report.dueSoonCount, 1);
  });
}
