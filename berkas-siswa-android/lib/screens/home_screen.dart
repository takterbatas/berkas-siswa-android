import 'package:flutter/material.dart';
import '../models/student.dart';

class HomeScreen extends StatelessWidget {
  final List<Student> students;
  final VoidCallback onLihatBelumLengkap;
  final VoidCallback onTambahSiswa;
  const HomeScreen({
    super.key,
    required this.students,
    required this.onLihatBelumLengkap,
    required this.onTambahSiswa,
  });

  @override
  Widget build(BuildContext context) {
    final lengkap = students.where((s) => s.berkasLengkap).length;
    final belum = students.length - lengkap;
    final totalBerkas = students.fold<int>(0, (a, s) => a + s.berkasTotal);
    final adaBerkas = students.fold<int>(0, (a, s) => a + s.berkasAda);
    final kelas = StudentStoreKelas(students);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Berkas Siswa', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Data tersimpan offline di HP ini. Tidak perlu internet.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat(context, 'Total Siswa', students.length.toString(), Icons.people, Colors.blue),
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
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.warning, color: Colors.orange),
              title: Text('$belum siswa berkasnya belum lengkap'),
              subtitle: const Text('Ketuk untuk melihat daftarnya'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onLihatBelumLengkap,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_add, color: Colors.blue),
              title: const Text('Tambah siswa baru'),
              subtitle: const Text('Nama, NIS, kelas, dan 5 berkas wajib otomatis dibuat'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onTambahSiswa,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Per Kelas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (kelas.isEmpty)
            const Card(child: ListTile(title: Text('Belum ada siswa. Tambahkan siswa pertama kamu.')))
          else
            ...kelas.entries.map((e) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.class_),
                    title: Text('Kelas ${e.key}'),
                    trailing: Text('${e.value} siswa', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                )),
          const SizedBox(height: 16),
          const Text(
            'Berkas wajib per siswa: Akte Kelahiran, Kartu Keluarga, Ijazah, Rapor, Foto 3x4. Kamu bisa tambah jenis berkas lain di halaman detail siswa.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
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
