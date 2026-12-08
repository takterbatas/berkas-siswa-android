import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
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

  bool _isGambar(Berkas b) {
    final ext = b.path.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png'].contains(ext);
  }

  Future<void> _lihat(Berkas b) async {
    if (b.path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Belum ada file untuk berkas ini')));
      return;
    }
    final file = File(b.path);
    if (!await file.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File tidak ditemukan di HP — lampirkan ulang berkas ini')));
      }
      return;
    }
    // Foto: tampilkan langsung di dalam aplikasi.
    if (_isGambar(b)) {
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (c) => Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(b.jenis, style: const TextStyle(fontSize: 16)),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(c)),
                ],
              ),
              Flexible(
                child: InteractiveViewer(
                  child: Image.file(file),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(b.namaFile, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () async {
                            Navigator.pop(c);
                            await _unduh(b);
                          },
                          icon: const Icon(Icons.download),
                          label: const Text('Unduh'),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            Navigator.pop(c);
                            await _bagikan(b);
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Bagikan'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }
    // PDF dan lainnya: buka dengan aplikasi di HP (PDF viewer, dll).
    final result = await OpenFilex.open(b.path);
    if (result.type != ResultType.done && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tidak bisa membuka file ini: ${result.message}')));
    }
  }

  Future<File?> _fileAda(Berkas b) async {
    if (b.path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Belum ada file untuk berkas ini')));
      return null;
    }
    final file = File(b.path);
    if (!await file.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File tidak ditemukan di HP — lampirkan ulang berkas ini')));
      }
      return null;
    }
    return file;
  }

  /// Bagikan file ke WhatsApp / Gmail / Drive / dll.
  /// Dari menu bagikan, pengguna juga bisa pilih "Simpan" / "Save to Files".
  Future<void> _bagikan(Berkas b) async {
    final file = await _fileAda(b);
    if (file == null) return;
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Berkas ${b.jenis} — ${widget.student.nama}',
        subject: 'Berkas ${b.jenis} — ${widget.student.nama}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membagikan: $e')));
      }
    }
  }

  /// Unduh: salin file ke folder Download/Berkas Siswa di HP,
  /// supaya bisa dibuka dari File Manager / Galeri tanpa aplikasi ini.
  Future<void> _unduh(Berkas b) async {
    final file = await _fileAda(b);
    if (file == null) return;
    try {
      final downloadDir = Directory('/storage/emulated/0/Download/Berkas Siswa');
      if (!await downloadDir.exists()) await downloadDir.create(recursive: true);
      final target = File('${downloadDir.path}/${b.namaFile.isEmpty ? file.path.split('/').last : b.namaFile}');
      await file.copy(target.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tersimpan di Download/Berkas Siswa/${target.path.split('/').last}')),
        );
      }
    } catch (e) {
      // Android baru kadang menolak tulis langsung ke Download.
      // Jatuhkan ke menu Bagikan — di sana pilih "Simpan".
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak bisa simpan langsung ke Download — dibuka menu Bagikan, pilih Simpan di sana.')),
        );
      }
      await _bagikan(b);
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
        title: const Text('Detail Siswa'),
        centerTitle: true,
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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Builder(
                      builder: (context) {
                        final foto = s.berkas.where((b) => b.jenis == 'Foto 3x4' && b.ada && b.path.isNotEmpty).firstOrNull;
                        if (foto == null) {
                          return CircleAvatar(
                            radius: 56,
                            backgroundColor: const Color(0xFF1E3A5F),
                            foregroundColor: Colors.white,
                            child: Text(s.nama.isEmpty ? '?' : s.nama[0].toUpperCase(), style: const TextStyle(fontSize: 40)),
                          );
                        }
                        return GestureDetector(
                          onTap: () => _lihat(foto),
                          child: CircleAvatar(
                            radius: 56,
                            backgroundImage: FileImage(File(foto.path)),
                            onBackgroundImageError: (_, __) {},
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(s.nama, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('NIS ${s.nis.isEmpty ? '-' : s.nis} • Kelas ${s.kelas.isEmpty ? '-' : s.kelas}', textAlign: TextAlign.center),
                    Text('NISN ${s.nisn.isEmpty ? '-' : s.nisn} • ${s.jenisKelamin == 'L' ? 'Laki-laki' : 'Perempuan'}', textAlign: TextAlign.center),
                    Text('Lahir: ${s.tempatLahir.isEmpty ? '-' : s.tempatLahir}, ${s.tanggalLahir.isEmpty ? '-' : s.tanggalLahir}', textAlign: TextAlign.center),
                    Text('Orang tua: ${s.namaOrtu.isEmpty ? '-' : s.namaOrtu}', textAlign: TextAlign.center),
                    Text('Telepon: ${s.telepon.isEmpty ? '-' : s.telepon}', textAlign: TextAlign.center),
                    Text('Alamat: ${s.alamat.isEmpty ? '-' : s.alamat}', textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(color: const Color(0xFF1E3A5F), borderRadius: BorderRadius.circular(8)),
                  child: Text(s.ringkasanBerkas, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: s.berkasLengkap ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(s.berkasLengkap ? 'Lengkap' : 'Belum Lengkap', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Kelengkapan Berkas ${s.ringkasanBerkas} • ${s.berkasTotal == 0 ? 0 : ((s.berkasAda / s.berkasTotal) * 100).round()}%',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: s.berkasTotal == 0 ? 0 : s.berkasAda / s.berkasTotal,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(s.berkasLengkap ? Colors.green : Colors.orange),
                minHeight: 8,
              ),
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
                  child: InkWell(
                    onTap: b.ada ? () => _lihat(b) : () => _attach(b),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              b.ada && _isGambar(b)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: Image.file(
                                        File(b.path),
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(Icons.check_circle, color: Colors.green, size: 32),
                                      ),
                                    )
                                  : Icon(b.ada ? Icons.check_circle : Icons.circle_outlined, color: b.ada ? Colors.green : Colors.grey, size: 32),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.jenis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Text(
                                      b.ada ? 'Status: Lengkap' : 'Status: Belum lengkap',
                                      style: TextStyle(color: b.ada ? Colors.green.shade700 : Colors.orange.shade800),
                                    ),
                                    if (b.ada)
                                      Text('Ditambah: ${b.tanggal}', style: const TextStyle(color: Colors.grey, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (b.ada) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _lihat(b),
                                    icon: const Icon(Icons.visibility, size: 16),
                                    label: const Text('Lihat', style: TextStyle(fontSize: 12)),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _unduh(b),
                                    icon: const Icon(Icons.download, size: 16),
                                    label: const Text('Unduh', style: TextStyle(fontSize: 12)),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _bagikan(b),
                                    icon: const Icon(Icons.share, size: 16),
                                    label: const Text('Bagikan', style: TextStyle(fontSize: 12)),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                  tooltip: 'Hapus file',
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    setState(() {
                                      b.namaFile = '';
                                      b.path = '';
                                      b.ada = false;
                                      b.tanggal = '';
                                    });
                                    widget.onChanged(s);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )),
            const SizedBox(height: 12),
            const Text(
              'Ketuk berkas yang belum ada untuk melampirkan file PDF / foto dari HP. File disalin ke penyimpanan aplikasi, jadi tetap ada meski file aslinya dihapus dari galeri. Berkas yang sudah ada: ketuk nama berkas atau tombol mata (Lihat) untuk membukanya — foto tampil di aplikasi, PDF dibuka dengan aplikasi PDF di HP. Tombol panah bawah (Unduh) menyimpan salinan ke folder Download/Berkas Siswa, tombol bagikan mengirim file ke WhatsApp / Gmail / Drive.',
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
