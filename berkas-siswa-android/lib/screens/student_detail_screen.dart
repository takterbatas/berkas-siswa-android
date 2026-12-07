import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/student.dart';

class StudentDetailScreen extends StatefulWidget {
  final Student student;
  final void Function(Student) onChanged;
  final VoidCallback onEdit;
  const StudentDetailScreen({super.key, required this.student, required this.onChanged, required this.onEdit});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  Future<void> _attach(Berkas b) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result == null || result.files.single.path == null) return;
      final picked = File(result.files.single.path!);
      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/berkas/${widget.student.id}');
      if (!await folder.exists()) await folder.create(recursive: true);
      final target = File('${folder.path}/${result.files.single.name}');
      await picked.copy(target.path);
      setState(() {
        b.namaFile = result.files.single.name;
        b.path = target.path;
        b.ada = true;
        b.tanggal = DateTime.now().toString().substring(0, 10);
      });
      widget.onChanged(widget.student);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Berkas ${b.jenis} tersimpan: ${b.namaFile}')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal melampirkan berkas: $e')));
      }
    }
  }

  Future<void> _tambahJenis() async {
    String? pilih;
    await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Tambah jenis berkas'),
        content: DropdownButton<String>(
          isExpanded: true,
          value: jenisBerkasTambahan.first,
          items: jenisBerkasTambahan.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
          onChanged: (v) {
            pilih = v;
            Navigator.pop(c);
          },
        ),
      ),
    );
    if (pilih == null) return;
    setState(() {
      widget.student.berkas.add(Berkas(id: '${widget.student.id}_${DateTime.now().millisecondsSinceEpoch}', jenis: pilih!));
    });
    widget.onChanged(widget.student);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.nama),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: widget.onEdit, tooltip: 'Edit siswa'),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('NIS ${s.nis.isEmpty ? '-' : s.nis} • NISN ${s.nisn.isEmpty ? '-' : s.nisn}'),
                    Text('Kelas ${s.kelas.isEmpty ? '-' : s.kelas} • ${s.jenisKelamin == 'L' ? 'Laki-laki' : 'Perempuan'}'),
                    Text('Lahir: ${s.tempatLahir.isEmpty ? '-' : s.tempatLahir}, ${s.tanggalLahir.isEmpty ? '-' : s.tanggalLahir}'),
                    Text('Orang tua: ${s.namaOrtu.isEmpty ? '-' : s.namaOrtu}'),
                    Text('Telepon: ${s.telepon.isEmpty ? '-' : s.telepon}'),
                    Text('Alamat: ${s.alamat.isEmpty ? '-' : s.alamat}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Chip(
                  label: Text(s.ringkasanBerkas),
                  backgroundColor: s.berkasLengkap ? Colors.green.shade100 : Colors.orange.shade100,
                ),
                const SizedBox(width: 8),
                Chip(label: Text(s.berkasLengkap ? 'Lengkap' : 'Belum Lengkap')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Berkas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: _tambahJenis,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Jenis'),
                ),
              ],
            ),
            ...s.berkas.map((b) => Card(
                  child: ListTile(
                    leading: Icon(b.ada ? Icons.check_circle : Icons.circle_outlined, color: b.ada ? Colors.green : Colors.grey),
                    title: Text(b.jenis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(b.ada ? '${b.namaFile}\nDitambah: ${b.tanggal}' : 'Belum ada file — ketuk Lampirkan'),
                    isThreeLine: b.ada,
                    trailing: b.ada
                        ? IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Hapus file',
                            onPressed: () {
                              setState(() {
                                b.namaFile = '';
                                b.path = '';
                                b.ada = false;
                                b.tanggal = '';
                              });
                              widget.onChanged(s);
                            },
                          )
                        : null,
                    onTap: b.ada ? null : () => _attach(b),
                  ),
                )),
            const SizedBox(height: 12),
            const Text(
              'Ketuk berkas yang belum ada untuk melampirkan file PDF / foto dari HP. File disalin ke penyimpanan aplikasi, jadi tetap ada meski file aslinya dihapus dari galeri.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _attach(s.berkas.firstWhere((b) => !b.ada, orElse: () => s.berkas.first)),
                icon: const Icon(Icons.attach_file),
                label: const Text('Lampirkan Berkas Berikutnya'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
