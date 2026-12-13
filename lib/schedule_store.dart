import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ClassSchedule {
  final String id;
  final String day;
  final String title;
  final String time;

  const ClassSchedule({
    required this.id,
    required this.day,
    required this.title,
    required this.time,
  });

  factory ClassSchedule.fromJson(Map<String, dynamic> json) {
    return ClassSchedule(
      id: (json['id'] ?? '').toString(),
      day: (json['day'] ?? '').toString(),
      title: (json['title'] ?? json['nama'] ?? '').toString(),
      time: (json['time'] ?? json['jam'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'day': day,
        'title': title,
        'time': time,
      };
}

class ScheduleStore {
  static const storageKey = 'schedules';

  static Future<List<ClassSchedule>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawItems = prefs.getStringList(storageKey) ?? [];
    final result = <ClassSchedule>[];

    for (var index = 0; index < rawItems.length; index++) {
      final raw = rawItems[index];
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final schedule =
              ClassSchedule.fromJson(Map<String, dynamic>.from(decoded));
          if (schedule.title.isNotEmpty) {
            result.add(ClassSchedule(
              id: schedule.id.isEmpty ? 'legacy-$index' : schedule.id,
              day: schedule.day,
              title: schedule.title,
              time: schedule.time,
            ));
          }
        } else {
          // Keep compatibility with older plain-text schedule entries.
          result.add(ClassSchedule(
            id: 'legacy-$index',
            day: '',
            title: raw,
            time: '',
          ));
        }
      } catch (_) {
        result.add(ClassSchedule(
          id: 'legacy-$index',
          day: '',
          title: raw,
          time: '',
        ));
      }
    }
    return result;
  }

  static Future<void> save(List<ClassSchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      storageKey,
      schedules.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
