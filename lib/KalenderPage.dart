import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

import 'schedule_store.dart';

class KalenderPage extends StatefulWidget {
  const KalenderPage({super.key});

  @override
  State<KalenderPage> createState() => _KalenderPageState();
}

class _KalenderPageState extends State<KalenderPage> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  Map<DateTime, List<_CalendarEvent>> _taskEvents = {};
  List<ClassSchedule> _schedules = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  DateTime _dateKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  Future<void> _loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final taskEvents = <DateTime, List<_CalendarEvent>>{};

    for (final raw in prefs.getStringList('tasks') ?? <String>[]) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map) continue;
        final task = Map<String, dynamic>.from(decoded);
        final date = DateTime.parse(task['scheduledDateTime'].toString());
        final key = _dateKey(date);
        taskEvents.putIfAbsent(key, () => []).add(
              _CalendarEvent(
                title: (task['title'] ?? 'Tugas').toString(),
                subtitle: 'Tenggat ${TimeOfDay.fromDateTime(date).format(context)}',
                type: 'Tugas',
                icon: Icons.assignment_outlined,
              ),
            );
      } catch (_) {
        // Ignore invalid legacy task entries.
      }
    }

    final schedules = await ScheduleStore.load();
    if (!mounted) return;
    setState(() {
      _taskEvents = taskEvents;
      _schedules = schedules;
      _loading = false;
    });
  }

  List<_CalendarEvent> _eventsForDay(DateTime day) {
    final key = _dateKey(day);
    final events = [...?_taskEvents[key]];
    final weekday = _weekdayName(day.weekday);

    for (final schedule in _schedules) {
      if (schedule.day == weekday) {
        events.add(
          _CalendarEvent(
            title: schedule.title,
            subtitle: schedule.time,
            type: 'Jadwal kelas',
            icon: Icons.menu_book_outlined,
          ),
        );
      }
    }
    return events;
  }

  String _weekdayName(int weekday) {
    const names = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return names[weekday - 1];
  }

  String _formatDate(DateTime date) =>
      '${_weekdayName(date.weekday)}, ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _eventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender'),
        actions: [
          IconButton(
            tooltip: 'Perbarui agenda',
            onPressed: _loadEvents,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TableCalendar<_CalendarEvent>(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2050, 12, 31),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      calendarFormat: _calendarFormat,
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      eventLoader: _eventsForDay,
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      onFormatChanged: (format) {
                        setState(() => _calendarFormat = format);
                      },
                      onPageChanged: (focusedDay) {
                        _focusedDay = focusedDay;
                      },
                      calendarStyle: const CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Color(0xFFB9A8E8),
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: Color(0xFF6750A4),
                          shape: BoxShape.circle,
                        ),
                        markerDecoration: BoxDecoration(
                          color: Color(0xFF4C9A78),
                          shape: BoxShape.circle,
                        ),
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: true,
                        titleCentered: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Agenda • ${_formatDate(_selectedDay)}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 10),
                if (selectedEvents.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(22),
                      child: Column(
                        children: [
                          Icon(Icons.event_available_rounded,
                              size: 38, color: Color(0xFF9A8DBB)),
                          SizedBox(height: 8),
                          Text(
                            'Tidak ada agenda pada tanggal ini',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Tugas dan jadwal kelas akan muncul di sini.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...selectedEvents.map(
                    (event) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(event.icon),
                        ),
                        title: Text(
                          event.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          event.subtitle.isEmpty
                              ? event.type
                              : '${event.type} • ${event.subtitle}',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _CalendarEvent {
  final String title;
  final String subtitle;
  final String type;
  final IconData icon;

  const _CalendarEvent({
    required this.title,
    required this.subtitle,
    required this.type,
    required this.icon,
  });
}
