import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student.dart';

class StudentStore {
  static const _key = 'berkas_siswa_v1';

  static Future<List<Student>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Student.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> save(List<Student> students) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(students.map((s) => s.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  static String exportJson(List<Student> students) {
    return jsonEncode(students.map((s) => s.toJson()).toList());
  }

  static List<Student> importJson(String raw) {
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => Student.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static const _backupKey = 'berkas_siswa_last_backup';

  static Future<DateTime?> getLastBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString(_backupKey);
    if (v == null || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  static Future<void> setLastBackup(DateTime t) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backupKey, t.toIso8601String());
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static List<String> daftarKelas(List<Student> students) {
    final set = <String>{};
    for (final s in students) {
      if (s.kelas.trim().isNotEmpty) set.add(s.kelas.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  static String exportCsv(List<Student> students) {
    final buf = StringBuffer();
    buf.writeln('Nama,NIS,NISN,Kelas,Jenis Kelamin,Tempat Lahir,Tanggal Lahir,Nama Orang Tua,Telepon,Berkas Ada,Berkas Total');
    String esc(String v) => '"${v.replaceAll('"', '""')}"';
    for (final s in students) {
      buf.writeln([
        esc(s.nama),
        esc(s.nis),
        esc(s.nisn),
        esc(s.kelas),
        esc(s.jenisKelamin),
        esc(s.tempatLahir),
        esc(s.tanggalLahir),
        esc(s.namaOrtu),
        esc(s.telepon),
        s.berkasAda.toString(),
        s.berkasTotal.toString(),
      ].join(','));
    }
    return buf.toString();
  }
}
