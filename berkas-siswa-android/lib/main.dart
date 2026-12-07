import 'package:flutter/material.dart';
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StudentStore.load();
    if (mounted) setState(() { _students = list; _loading = false; });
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Berkas Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export CSV (info)',
            onPressed: () {
              final csv = StudentStore.exportCsv(_students);
              showDialog(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Export CSV'),
                  content: SingleChildScrollView(child: Text(csv.isEmpty ? 'Belum ada data.' : csv)),
                  actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup'))],
                ),
              );
            },
          ),
        ],
      ),
      body: _index == 0
          ? HomeScreen(
              students: _students,
              onLihatBelumLengkap: () => setState(() { _hanyaBelum = true; _index = 1; }),
              onTambahSiswa: _tambah,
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
