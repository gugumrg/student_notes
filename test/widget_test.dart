import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_notes/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Student Notes opens dashboard and main navigation works',
      (tester) async {
    await tester.pumpWidget(const StudentNotesApp());

    expect(find.text('Ruang belajarmu ✨'), findsOneWidget);
    expect(find.text('Menu belajar'), findsOneWidget);

    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.text('Kalender'), findsWidgets);

    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Temukan yang kamu cari'), findsOneWidget);
  });

  testWidgets('Search finds saved notes and opens the correct detail',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'notes': ['{"judul":"Fisika","deskripsi":"Hukum Newton"}'],
      'checklistItems': ['Baca bab satu'],
      'checklistChecked': ['1'],
      'tasks': ['{"title":"Kumpulkan makalah","content":"Sebelum Jumat","scheduledDateTime":"2026-12-18T09:00:00.000"}'],
    });

    await tester.pumpWidget(const StudentNotesApp());
    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Fisika');
    await tester.pumpAndSettle();

    expect(find.text('Fisika'), findsWidgets);
    await tester.tap(find.text('Fisika').last);
    await tester.pumpAndSettle();
    expect(find.text('Hukum Newton'), findsOneWidget);
  });

  testWidgets('Search finds checklist items with saved completion state',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'checklistItems': ['Baca materi'],
      'checklistChecked': ['1'],
    });

    await tester.pumpWidget(const StudentNotesApp());
    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Baca materi');
    await tester.pumpAndSettle();

    expect(find.textContaining('Checklist'), findsOneWidget);
    expect(find.textContaining('Selesai'), findsOneWidget);
  });
}
