import 'package:flutter_test/flutter_test.dart';
import 'package:student_notes/main.dart';

void main() {
  testWidgets('Student Notes opens the dashboard and navigation works',
      (tester) async {
    await tester.pumpWidget(const StudentNotesApp());

    expect(find.text('Ruang belajarmu ✨'), findsOneWidget);
    expect(find.text('Menu belajar'), findsOneWidget);

    await tester.tap(find.text('Kalender'));
    await tester.pumpAndSettle();
    expect(find.text('Kalender'), findsWidgets);

    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
  });
}
