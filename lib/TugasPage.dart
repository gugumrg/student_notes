import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class Task {
  final int id;
  String title;
  String content;
  DateTime scheduledDateTime;

  Task({
    required this.id,
    required this.title,
    required this.content,
    required this.scheduledDateTime,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final title = (json['title'] ?? '').toString();
    final date = DateTime.parse(json['scheduledDateTime'].toString());
    final storedId = json['id'];
    return Task(
      id: storedId is num ? storedId.toInt() : _stableTaskId(title, date),
      title: title,
      content: (json['content'] ?? '').toString(),
      scheduledDateTime: date,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'scheduledDateTime': scheduledDateTime.toIso8601String(),
      };
}

int _stableTaskId(String title, DateTime date) {
  final input = '$title|$date';
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
  }
  return hash == 0 ? 1 : hash;
}

class TugasPage extends StatefulWidget {
  const TugasPage({Key? key}) : super(key: key);

  @override
  _TugasPageState createState() => _TugasPageState();
}

class _TugasPageState extends State<TugasPage> {
  List<Task> tasks = [];
  late SharedPreferences preferences;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  late final Future<void> _notificationsReady;

  @override
  void initState() {
    super.initState();
    initializeSharedPreferences();
    _notificationsReady = initializeNotifications();
  }

  Future<void> initializeSharedPreferences() async {
    preferences = await SharedPreferences.getInstance();
    final savedTasks = preferences.getStringList('tasks') ?? <String>[];
    final loaded = <Task>[];
    for (final taskString in savedTasks) {
      try {
        loaded.add(Task.fromJson(
          Map<String, dynamic>.from(jsonDecode(taskString) as Map),
        ));
      } catch (_) {
        // Ignore malformed legacy records without losing other tasks.
      }
    }
    if (!mounted) return;
    setState(() => tasks = loaded);
  }

  Future<void> saveTasksToSharedPreferences() async {
    List<String> taskList = tasks.map((task) {
      return jsonEncode(task.toJson());
    }).toList();
    await preferences.setStringList('tasks', taskList);
  }

  Future<void> initializeNotifications() async {
    tzdata.initializeTimeZones();
    try {
      final timeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    } catch (_) {
      // Safe fallback for devices where the timezone plugin is unavailable.
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    }

    const androidSettings = AndroidInitializationSettings('app_icon');
    const settings = InitializationSettings(android: androidSettings);
    await flutterLocalNotificationsPlugin.initialize(settings: settings);
  }

  Future<bool> _requestNotificationPermission() async {
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final notificationsGranted = await android.requestNotificationsPermission();
    if (notificationsGranted != true) return false;

    final exactAlarmsGranted = await android.requestExactAlarmsPermission();
    return exactAlarmsGranted ?? false;
  }

  Future<void> showNotification(Task task) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'Learn Student',
      'Tugas Akan Melewati Deadline',
      importance: Importance.high,
      priority: Priority.high,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
      id: task.id,
      title: task.title,
      body: task.content,
      notificationDetails: platformChannelSpecifics,
      payload: jsonEncode(task.toJson()),
    );
  }

  void showSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void showAddTaskDialog() {
    TextEditingController titleController = TextEditingController();
    TextEditingController contentController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Tambah Tugas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Judul',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contentController,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  hintText: 'Konten',
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() {
                      selectedDate = picked;
                    });
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('EEE, dd MMM yyyy').format(selectedDate),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (picked != null) {
                    setState(() {
                      selectedTime = picked;
                    });
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.access_time),
                    const SizedBox(width: 8),
                    Text(selectedTime.format(context)),
                  ],
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                String title = titleController.text;
                String content = contentController.text;
                DateTime scheduledDateTime = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  selectedTime.hour,
                  selectedTime.minute,
                );
                if (title.trim().isEmpty) {
                  showSnackbar('Judul tugas wajib diisi');
                  return;
                }
                Task newTask = Task(
                  id: DateTime.now().microsecondsSinceEpoch.remainder(0x7fffffff),
                  title: title.trim(),
                  content: content.trim(),
                  scheduledDateTime: scheduledDateTime,
                );

                setState(() {
                  tasks.add(newTask);
                });

                await saveTasksToSharedPreferences();

                showSnackbar('Tugas berhasil ditambahkan');
                Navigator.of(context).pop();

                await scheduleNotification(newTask);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> scheduleNotification(Task task) async {
    await _notificationsReady;
    if (!task.scheduledDateTime.isAfter(DateTime.now())) {
      showSnackbar('Pengingat tidak dijadwalkan karena waktunya sudah lewat');
      return;
    }
    final permitted = await _requestNotificationPermission();
    if (!permitted) {
      showSnackbar('Izin notifikasi belum diberikan. Aktifkan dari pengaturan aplikasi.');
      return;
    }

    final scheduledDateTime = tz.TZDateTime.from(
      task.scheduledDateTime,
      tz.local,
    );
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: task.id,
        title: task.title,
        body: task.content,
        scheduledDate: scheduledDateTime,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'student_notes_tasks',
            'Pengingat tugas',
            channelDescription: 'Pengingat deadline tugas belajar',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: jsonEncode(task.toJson()),
      );
    } catch (error) {
      showSnackbar('Pengingat gagal dijadwalkan: periksa izin alarm dan notifikasi.');
    }
  }

  Future<void> cancelNotification(Task task) async {
    await flutterLocalNotificationsPlugin.cancel(id: task.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
      ),
      body: ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          Task task = tasks[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              title: Text(
                task.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.content,
                    style: TextStyle(
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEE, dd MMM yyyy HH:mm')
                        .format(task.scheduledDateTime),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    TextEditingController titleController =
                        TextEditingController(text: task.title);
                    TextEditingController contentController =
                        TextEditingController(text: task.content);
                    DateTime selectedDate = task.scheduledDateTime;
                    TimeOfDay selectedTime =
                        TimeOfDay.fromDateTime(task.scheduledDateTime);

                    return AlertDialog(
                      title: const Text('Edit Tugas'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: titleController,
                            style: const TextStyle(color: Colors.black),
                            decoration: const InputDecoration(
                              hintText: 'Judul',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: contentController,
                            style: const TextStyle(color: Colors.black),
                            decoration: const InputDecoration(
                              hintText: 'Konten',
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () async {
                              DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedDate = picked;
                                });
                              }
                            },
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('EEE, dd MMM yyyy')
                                      .format(selectedDate),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () async {
                              TimeOfDay? picked = await showTimePicker(
                                context: context,
                                initialTime:
                                    TimeOfDay.fromDateTime(selectedDate),
                              );
                              if (picked != null) {
                                setState(() {
                                  selectedTime = picked;
                                });
                              }
                            },
                            child: Row(
                              children: [
                                const Icon(Icons.access_time),
                                const SizedBox(width: 8),
                                Text(selectedTime.format(context)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () async {
                            String title = titleController.text;
                            String content = contentController.text;
                            DateTime scheduledDateTime = DateTime(
                              selectedDate.year,
                              selectedDate.month,
                              selectedDate.day,
                              selectedTime.hour,
                              selectedTime.minute,
                            );

                            setState(() {
                              task.title = title;
                              task.content = content;
                              task.scheduledDateTime = scheduledDateTime;
                            });

                            await saveTasksToSharedPreferences();

                            showSnackbar('Tugas berhasil diperbarui');
                            Navigator.of(context).pop();

                            await cancelNotification(task);
                            await scheduleNotification(task);
                          },
                          child: const Text('Simpan'),
                        ),
                      ],
                    );
                  },
                );
              },
              onLongPress: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Hapus Tugas'),
                      content:
                          const Text('Anda yakin ingin menghapus tugas ini?'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text('Batal'),
                        ),
                        TextButton(
                          onPressed: () async {
                            setState(() {
                              tasks.remove(task);
                            });

                            await saveTasksToSharedPreferences();

                            showSnackbar('Tugas berhasil dihapus');
                            Navigator.of(context).pop();

                            await cancelNotification(task);
                          },
                          child: const Text('Hapus'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddTaskDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tugas App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const TugasPage(),
    );
  }
}
