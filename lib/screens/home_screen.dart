import 'package:flutter/material.dart';
import '../models/student.dart';

class HomeScreen extends StatelessWidget {
  final List<Student> students;
  final VoidCallback onLihatBelumLengkap;
  final VoidCallback onTambahSiswa;
  final VoidCallback? onBackup;
  final void Function(String kelas)? onRekapKelas;
  final DateTime? lastBackup;
  const HomeScreen({
    super.key,
    required this.students,
    required this.onLihatBelumLengkap,
    required this.onTambahSiswa,
    this.onBackup,
    this.onRekapKelas,
    this.lastBackup,
  });

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1E3A5F);
    final lengkap = students.where((s) => s.berkasLengkap).length;
    final belum = students.length - lengkap;
    final totalBerkas = students.fold<int>(0, (a, s) => a + s.berkasTotal);
    final adaBerkas = students.fold<int>(0, (a, s) => a + s.berkasAda);
    final persen = totalBerkas == 0 ? 0.0 : adaBerkas / totalBerkas;
    final kelas = StudentStoreKelas(students);
    final perluBackup = lastBackup == null || DateTime.now().difference(lastBackup!).inDays >= 7;
    final backupText = lastBackup == null
        ? 'Belum pernah backup — amankan datamu sekarang.'
        : 'Backup terakhir: ${lastBackup!.day}/${lastBackup!.month}/${lastBackup!.year} — sudah lebih dari 7 hari, backup lagi yuk.';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Berkas Siswa', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 4),
          const Text('Data tersimpan offline di HP ini. Tidak perlu internet.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          // Progress keseluruhan
          Card(
            color: navy,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Kelengkapan Berkas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text('$adaBerkas/$totalBerkas (${(persen * 100).round()}%)', style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: persen,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$lengkap siswa lengkap • $belum siswa belum lengkap',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _stat(context, 'Total Siswa', students.length.toString(), Icons.people, navy),
              const SizedBox(width: 8),
              _stat(context, 'Berkas Lengkap', lengkap.toString(), Icons.check_circle, Colors.green),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _stat(context, 'Belum Lengkap', belum.toString(), Icons.warning, Colors.orange),
              const SizedBox(width: 8),
              _stat(context, 'Berkas Ada', '$adaBerkas/$totalBerkas', Icons.folder, Colors.teal),
            ],
          ),
          const SizedBox(height: 12),
          if (perluBackup && students.isNotEmpty)
            Card(
              color: Colors.orange.shade50,
              child: ListTile(
                leading: const Icon(Icons.backup, color: Colors.orange),
                title: const Text('Waktunya backup', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(backupText),
                trailing: TextButton(
                  onPressed: onBackup,
                  child: const Text('Backup'),
                ),
                onTap: onBackup,
              ),
            ),
          if (perluBackup && students.isNotEmpty) const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning, color: Colors.orange),
              title: Text('$belum siswa berkasnya belum lengkap'),
              subtitle: const Text('Ketuk untuk melihat daftarnya — yang belum lengkap tampil paling atas'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onLihatBelumLengkap,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_add, color: navy),
              title: const Text('Tambah siswa baru'),
              subtitle: const Text('Nama, NIS, kelas, dan 5 berkas wajib otomatis dibuat'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onTambahSiswa,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Per Kelas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 4),
          const Text('Ketuk tombol bagikan untuk kirim rekap kelas.', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          if (kelas.isEmpty)
            const Card(child: ListTile(title: Text('Belum ada siswa. Tambahkan siswa pertama kamu.')))
          else
            ...kelas.entries.map((e) {
              final siswaKelas = students.where((s) => (s.kelas.trim().isEmpty ? 'Tanpa Kelas' : s.kelas.trim()) == e.key).toList();
              final lengkapKelas = siswaKelas.where((s) => s.berkasLengkap).length;
              final totalBerkasKelas = siswaKelas.fold<int>(0, (a, s) => a + s.berkasTotal);
              final adaBerkasKelas = siswaKelas.fold<int>(0, (a, s) => a + s.berkasAda);
              final persenKelas = totalBerkasKelas == 0 ? 0.0 : adaBerkasKelas / totalBerkasKelas;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(6)),
                            child: Text(e.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$adaBerkasKelas/$totalBerkasKelas • ${(persenKelas * 100).round()}%',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text('${e.value} siswa • $lengkapKelas lengkap', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          IconButton(
                            icon: const Icon(Icons.share, color: navy),
                            tooltip: 'Bagikan rekap kelas ${e.key}',
                            onPressed: () => onRekapKelas?.call(e.key),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: persenKelas,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(persenKelas >= 1 ? Colors.green : (persenKelas >= 0.5 ? Colors.green : Colors.orange)),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),
          const Text(
            'Berkas wajib per siswa: Akte Kelahiran, Kartu Keluarga, Ijazah, Rapor, Foto 3x4. Kamu bisa tambah jenis berkas lain di halaman detail siswa.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Berkas Siswa v1.3.2 • Offline',
              style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, int> StudentStoreKelas(List<Student> list) {
    final m = <String, int>{};
    for (final s in list) {
      final k = s.kelas.trim().isEmpty ? 'Tanpa Kelas' : s.kelas.trim();
      m[k] = (m[k] ?? 0) + 1;
    }
    return m;
  }

  Widget _stat(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
