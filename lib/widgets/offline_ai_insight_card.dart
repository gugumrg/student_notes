import 'package:flutter/material.dart';

import '../ai/offline_study_analyzer.dart';

class OfflineAiInsightCard extends StatefulWidget {
  const OfflineAiInsightCard({super.key});

  @override
  State<OfflineAiInsightCard> createState() => _OfflineAiInsightCardState();
}

class _OfflineAiInsightCardState extends State<OfflineAiInsightCard> {
  late Future<OfflineStudyReport> _report;

  @override
  void initState() {
    super.initState();
    _report = const OfflineStudyAnalyzer().analyze();
  }

  void _refresh() {
    setState(() {
      _report = const OfflineStudyAnalyzer().analyze();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OfflineStudyReport>(
      future: _report,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('AI lokal sedang menganalisis agenda...'),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.auto_awesome, color: Color(0xFF6750A4)),
              title: const Text('Asisten belajar offline'),
              subtitle: const Text('Analisis belum tersedia. Coba perbarui.'),
              trailing: IconButton(
                tooltip: 'Coba lagi',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
          );
        }

        final report = snapshot.data!;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE6FA),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFF6750A4),
                      ),
                    ),
                    const SizedBox(width: 11),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Asisten Belajar',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Analisis AI di perangkat • Offline',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Analisis ulang',
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  report.headline,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  report.recommendation,
                  style: const TextStyle(
                    height: 1.4,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _Metric(
                        label: 'Tugas',
                        value: report.activeTasks.length.toString(),
                        icon: Icons.assignment_outlined,
                      ),
                    ),
                    Expanded(
                      child: _Metric(
                        label: 'Terlambat',
                        value: report.overdueCount.toString(),
                        icon: Icons.warning_amber_rounded,
                        alert: report.overdueCount > 0,
                      ),
                    ),
                    Expanded(
                      child: _Metric(
                        label: 'Catatan',
                        value: report.noteCount.toString(),
                        icon: Icons.sticky_note_2_outlined,
                      ),
                    ),
                  ],
                ),
                if (report.checklistCount > 0) ...[
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Progres checklist',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        '${report.completedChecklistCount}/${report.checklistCount}',
                        style: const TextStyle(
                          color: Color(0xFF6750A4),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: report.checklistProgress,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFECE6FA),
                      color: const Color(0xFF6750A4),
                    ),
                  ),
                ],
                if (report.nextTask != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F6FB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          size: 19,
                          color: Color(0xFF6750A4),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pengingat berikutnya',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                report.nextTask!.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _formatDeadline(report.nextTask!.deadline),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDeadline(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} • $hour:$minute';
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool alert;

  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
    this.alert = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = alert ? const Color(0xFFB3261E) : const Color(0xFF6750A4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
      ],
    );
  }
}
