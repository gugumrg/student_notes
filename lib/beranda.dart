import 'package:flutter/material.dart';
import 'TugasPage.dart';
import 'JadwalPage.dart';
import 'TaskPage.dart';
import 'CatatanPage.dart';
import 'widgets/offline_ai_insight_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final greeting = today.hour < 11 ? 'Selamat pagi' : today.hour < 15 ? 'Selamat siang' : today.hour < 19 ? 'Selamat sore' : 'Selamat malam';
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(greeting, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text('Ruang belajarmu ✨', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF282238))),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF6750A4), Color(0xFF9178D5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 28),
                        const SizedBox(height: 16),
                        const Text('Belajar lebih teratur,\nlangkah demi langkah.', style: TextStyle(color: Colors.white, fontSize: 21, height: 1.25, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Catat ide, atur jadwal, dan selesaikan tugasmu.', style: TextStyle(color: Colors.white.withOpacity(.88), fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const OfflineAiInsightCard(),
                  const SizedBox(height: 26),
                  Text('Menu belajar', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  const Text('Semua yang kamu butuhkan dalam satu tempat.', style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.12,
              ),
              delegate: SliverChildListDelegate([
                _MenuCard(icon: Icons.edit_note_rounded, title: 'Catatan', subtitle: 'Simpan ide penting', tint: const Color(0xFFECE6FA), onTap: () => _open(context, const CatatanPage())),
                _MenuCard(icon: Icons.assignment_turned_in_outlined, title: 'Tugas', subtitle: 'Atur deadline', tint: const Color(0xFFFFEBD9), onTap: () => _open(context, const TugasPage())),
                _MenuCard(icon: Icons.checklist_rounded, title: 'Checklist', subtitle: 'Pantau progres', tint: const Color(0xFFDDF3EA), onTap: () => _open(context, const TaskPage())),
                _MenuCard(icon: Icons.schedule_rounded, title: 'Jadwal kelas', subtitle: 'Rencana mingguan', tint: const Color(0xFFDDEBFA), onTap: () => _open(context, JadwalPage())),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  const _MenuCard({required this.icon, required this.title, required this.subtitle, required this.tint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 46, width: 46,
                decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, color: const Color(0xFF45375F), size: 25),
              ),
              const SizedBox(height: 15),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}
