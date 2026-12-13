import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student_notes/schedule_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('class schedules persist and can be loaded again', () async {
    const original = ClassSchedule(
      id: 'schedule-1',
      day: 'Senin',
      title: 'Matematika',
      time: '08.00',
    );

    await ScheduleStore.save([original]);
    final loaded = await ScheduleStore.load();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, original.id);
    expect(loaded.single.day, original.day);
    expect(loaded.single.title, original.title);
    expect(loaded.single.time, original.time);
  });

  test('legacy plain-text schedules remain readable', () async {
    SharedPreferences.setMockInitialValues({
      ScheduleStore.storageKey: ['Kelas tambahan'],
    });

    final loaded = await ScheduleStore.load();

    expect(loaded.single.title, 'Kelas tambahan');
  });
}
