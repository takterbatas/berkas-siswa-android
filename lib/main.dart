import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'logic/student_store.dart';
import 'models/student.dart';
import 'screens/home_screen.dart';
import 'screens/student_detail_screen.dart';
import 'screens/student_form_screen.dart';
import 'screens/student_list_screen.dart';

void main() {
  runApp(const BerkasSiswaApp());
}

class BerkasSiswaApp extends StatelessWidget {
  const BerkasSiswaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Berkas Siswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A5F), brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A5F), brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  List<Student> _students = [];
  bool _loading = true;
  bool _hanyaBelum = false;
  DateTime? _lastBackup;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StudentStore.load();
    final backup = await StudentStore.getLastBackup();
    if (mounted) setState(() { _students = list; _lastBackup = backup; _loading = false; });
  }

  Future<void> _rekapKelas(String kelas) async {
    final list = _students.where((s) => (s.kelas.trim().isEmpty ? 'Tanpa Kelas' : s.kelas.trim()) == kelas).toList()
      ..sort((a, b) => a.nama.compareTo(b.nama));
    final lengkap = list.where((s) => s.berkasLengkap).length;
    final buf = StringBuffer();
    buf.writeln('Rekap Berkas Siswa — Kelas $kelas');
    buf.writeln('Total: ${list.length} siswa • $lengkap lengkap • ${list.length - lengkap} belum lengkap');
    buf.writeln('');
    for (final s in list) {
      buf.writeln('- ${s.nama} (NIS ${s.nis.isEmpty ? '-' : s.nis}) — ${s.ringkasanBerkas} ${s.berkasLengkap ? 'Lengkap' : 'Belum lengkap'}');
      for (final b in s.berkas.where((b) => !b.ada)) {
        buf.writeln('    Kurang: ${b.jenis}');
      }
    }
    try {
      await Share.share(buf.toString(), subject: 'Rekap Berkas Siswa — Kelas $kelas');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membagikan rekap: $e')));
      }
    }
  }

  Future<void> _save() async {
    await StudentStore.save(_students);
    if (mounted) setState(() {});
  }

  Future<void> _tambah() async {
    final result = await Navigator.push<Student>(
      context,
      MaterialPageRoute(builder: (_) => const StudentFormScreen()),
    );
    if (result != null) {
      setState(() => _students.add(result));
      await _save();
    }
  }

  Future<void> _edit(Student s) async {
    final result = await Navigator.push<Student>(
      context,
      MaterialPageRoute(builder: (_) => StudentFormScreen(existing: s)),
    );
    if (result != null) await _save();
  }

  void _buka(Student s) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentDetailScreen(
          student: s,
          onChanged: (_) => _save(),
          onEdit: () => _edit(s),
        ),
      ),
    );
  }

  void _hapus(Student s) {
    setState(() => _students.removeWhere((e) => e.id == s.id));
    _save();
  }

  String _bersihkanNama(String v) {
    return v.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  }

  /// Backup: simpan data.json + salinan semua file lampiran ke
  /// Download/Berkas Siswa/backup-YYYYMMDD-HHmmss/
  /// supaya data tidak hilang kalau aplikasi dihapus / HP ganti.
  Future<void> _backup() async {
    try {
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final folder = Directory('/storage/emulated/0/Download/Berkas Siswa/backup-$stamp');
      if (!await folder.exists()) await folder.create(recursive: true);
      var jumlahFile = 0;
      for (final s in _students) {
        for (final b in s.berkas) {
          if (!b.ada || b.path.isEmpty) continue;
          final f = File(b.path);
          if (!await f.exists()) continue;
          final nama = _bersihkanNama('${b.id}_${b.namaFile}');
          await f.copy('${folder.path}/$nama');
          jumlahFile++;
        }
      }
      final jsonFile = File('${folder.path}/data.json');
      await jsonFile.writeAsString(StudentStore.exportJson(_students));
      await StudentStore.setLastBackup(DateTime.now());
      final backupTime = await StudentStore.getLastBackup();
      if (mounted) setState(() => _lastBackup = backupTime);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup tersimpan: Download/Berkas Siswa/backup-$stamp (${_students.length} siswa, $jumlahFile file)')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Backup gagal: $e')));
      }
    }
  }

  /// Pulihkan data dari file data.json hasil backup.
  /// File lampiran dicari di folder yang sama dengan data.json.
  Future<void> _restore() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.single.path == null) return;
      final pickedPath = result.files.single.path!;
      final raw = await File(pickedPath).readAsString();
      final imported = StudentStore.importJson(raw);
      if (!mounted) return;
      final lanjut = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Pulihkan data?'),
          content: Text('Backup ini berisi ${imported.length} siswa. Data saat ini (${_students.length} siswa) akan diganti. Lanjutkan?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Pulihkan')),
          ],
        ),
      );
      if (lanjut != true) return;
      final backupDir = Directory(pickedPath).parent;
      final appDir = await getApplicationDocumentsDirectory();
      for (final s in imported) {
        for (final b in s.berkas) {
          if (!b.ada || b.path.isEmpty) continue;
          final lama = File(b.path);
          if (await lama.exists()) continue;
          // Cari salinan di folder backup berdasarkan nama file / id berkas.
          File? salinan;
          await for (final e in backupDir.list()) {
            if (e is File) {
              final nama = e.path.split('/').last;
              if (nama.endsWith(b.namaFile) || nama.startsWith(b.id)) {
                salinan = e;
                break;
              }
            }
          }
          if (salinan != null) {
            final folder = Directory('${appDir.path}/berkas/${s.id}');
            if (!await folder.exists()) await folder.create(recursive: true);
            final target = File('${folder.path}/${b.namaFile}');
            await salinan.copy(target.path);
            b.path = target.path;
          } else {
            b.ada = false;
            b.path = '';
            b.tanggal = '';
          }
        }
      }
      setState(() => _students = imported);
      await _save();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data dipulihkan: ${imported.length} siswa')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pulihkan gagal: $e')));
      }
    }
  }

  /// Export CSV sebagai file (bukan cuma teks di layar).
  Future<void> _exportCsvFile() async {
    try {
      final csv = StudentStore.exportCsv(_students);
      final folder = Directory('/storage/emulated/0/Download/Berkas Siswa');
      if (!await folder.exists()) await folder.create(recursive: true);
      final file = File('${folder.path}/daftar-siswa.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles([XFile(file.path)], text: 'Daftar Siswa — Berkas Siswa');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV tersimpan di Download/Berkas Siswa/daftar-siswa.csv')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export CSV gagal: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _index == 0 ? const Color(0xFF1E3A5F) : Colors.white,
        foregroundColor: _index == 0 ? Colors.white : Colors.black,
        title: Text(_index == 0 ? 'Berkas Siswa' : 'Daftar Siswa'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Backup / Pulihkan / Export',
            onSelected: (v) {
              if (v == 'backup') _backup();
              if (v == 'restore') _restore();
              if (v == 'csv') _exportCsvFile();
            },
            itemBuilder: (c) => const [
              PopupMenuItem(value: 'backup', child: Text('Backup Data')),
              PopupMenuItem(value: 'restore', child: Text('Pulihkan Data')),
              PopupMenuItem(value: 'csv', child: Text('Export CSV (file)')),
            ],
          ),
        ],
      ),
      body: _index == 0
          ? HomeScreen(
              students: _students,
              onLihatBelumLengkap: () => setState(() { _hanyaBelum = true; _index = 1; }),
              onTambahSiswa: _tambah,
              onBackup: _backup,
              onRekapKelas: _rekapKelas,
              lastBackup: _lastBackup,
            )
          : StudentListScreen(
              students: _students,
              onOpen: _buka,
              onAdd: _tambah,
              onDelete: _hapus,
              hanyaBelumLengkap: _hanyaBelum,
            ),
      floatingActionButton: _index == 1
          ? FloatingActionButton(onPressed: _tambah, child: const Icon(Icons.add))
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() {
          _index = i;
          if (i == 0) _hanyaBelum = false;
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Siswa'),
        ],
      ),
    );
  }
}
