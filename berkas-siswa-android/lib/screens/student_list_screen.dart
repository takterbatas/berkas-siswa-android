import 'package:flutter/material.dart';
import '../models/student.dart';
import '../logic/student_store.dart';

class StudentListScreen extends StatefulWidget {
  final List<Student> students;
  final void Function(Student) onOpen;
  final VoidCallback onAdd;
  final void Function(Student) onDelete;
  final bool hanyaBelumLengkap;
  const StudentListScreen({
    super.key,
    required this.students,
    required this.onOpen,
    required this.onAdd,
    required this.onDelete,
    this.hanyaBelumLengkap = false,
  });

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  String _query = '';
  String _kelasFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final kelasList = ['Semua', ...StudentStore.daftarKelas(widget.students)];
    var list = widget.students.where((s) {
      if (widget.hanyaBelumLengkap && s.berkasLengkap) return false;
      if (_kelasFilter != 'Semua' && s.kelas != _kelasFilter) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return s.nama.toLowerCase().contains(q) ||
          s.nis.toLowerCase().contains(q) ||
          s.nisn.toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) => a.nama.compareTo(b.nama));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari nama, NIS, atau NISN...',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: kelasList.map((k) {
                final active = _kelasFilter == k;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(k == 'Semua' ? 'Semua Kelas' : 'Kelas $k'),
                    selected: active,
                    onSelected: (_) => setState(() => _kelasFilter = k),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        if (widget.hanyaBelumLengkap)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Menampilkan hanya siswa yang berkasnya belum lengkap.', style: TextStyle(color: Colors.orange)),
          ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('Tidak ada siswa yang cocok.\nKetuk + untuk tambah siswa.', textAlign: TextAlign.center))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final s = list[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(s.nama.isEmpty ? '?' : s.nama[0].toUpperCase()),
                        ),
                        title: Text(s.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('NIS ${s.nis.isEmpty ? '-' : s.nis} • Kelas ${s.kelas.isEmpty ? '-' : s.kelas}\n${s.ringkasanBerkas} ${s.berkasLengkap ? '• Lengkap' : '• Belum lengkap'}'),
                        isThreeLine: true,
                        trailing: Icon(
                          s.berkasLengkap ? Icons.check_circle : Icons.warning,
                          color: s.berkasLengkap ? Colors.green : Colors.orange,
                        ),
                        onTap: () => widget.onOpen(s),
                        onLongPress: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('Hapus siswa?'),
                              content: Text('Hapus ${s.nama} beserta semua berkasnya? Tindakan ini tidak bisa dibatalkan.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
                              ],
                            ),
                          );
                          if (ok == true) widget.onDelete(s);
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
