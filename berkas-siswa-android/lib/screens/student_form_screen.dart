import 'package:flutter/material.dart';
import '../models/student.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? existing;
  const StudentFormScreen({super.key, this.existing});
  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _nis;
  late final TextEditingController _nisn;
  late final TextEditingController _kelas;
  late final TextEditingController _tempat;
  late final TextEditingController _tanggal;
  late final TextEditingController _ortu;
  late final TextEditingController _telepon;
  late final TextEditingController _alamat;
  String _jk = 'L';

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nama = TextEditingController(text: e?.nama ?? '');
    _nis = TextEditingController(text: e?.nis ?? '');
    _nisn = TextEditingController(text: e?.nisn ?? '');
    _kelas = TextEditingController(text: e?.kelas ?? '');
    _tempat = TextEditingController(text: e?.tempatLahir ?? '');
    _tanggal = TextEditingController(text: e?.tanggalLahir ?? '');
    _ortu = TextEditingController(text: e?.namaOrtu ?? '');
    _telepon = TextEditingController(text: e?.telepon ?? '');
    _alamat = TextEditingController(text: e?.alamat ?? '');
    _jk = e?.jenisKelamin ?? 'L';
  }

  @override
  void dispose() {
    _nama.dispose();
    _nis.dispose();
    _nisn.dispose();
    _kelas.dispose();
    _tempat.dispose();
    _tanggal.dispose();
    _ortu.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(2015, 1, 1),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      setState(() {
        _tanggal.text = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Siswa' : 'Tambah Siswa')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama lengkap *', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(controller: _nis, decoration: const InputDecoration(labelText: 'NIS', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(controller: _nisn, decoration: const InputDecoration(labelText: 'NISN', border: OutlineInputBorder()), keyboardType: TextInputType.number),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(controller: _kelas, decoration: const InputDecoration(labelText: 'Kelas (mis. 7A)', border: OutlineInputBorder())),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _jk,
                      decoration: const InputDecoration(labelText: 'Jenis Kelamin', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                        DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                      ],
                      onChanged: (v) => setState(() => _jk = v ?? 'L'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(controller: _tempat, decoration: const InputDecoration(labelText: 'Tempat Lahir', border: OutlineInputBorder())),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _tanggal,
                      decoration: const InputDecoration(labelText: 'Tanggal Lahir', border: OutlineInputBorder()),
                      readOnly: true,
                      onTap: _pickDate,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(controller: _ortu, decoration: const InputDecoration(labelText: 'Nama Orang Tua / Wali', border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextFormField(controller: _telepon, decoration: const InputDecoration(labelText: 'Telepon Orang Tua', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              TextFormField(controller: _alamat, decoration: const InputDecoration(labelText: 'Alamat', border: OutlineInputBorder()), maxLines: 2),
              const SizedBox(height: 16),
              if (!isEdit)
                const Text(
                  'Saat disimpan, 5 berkas wajib otomatis dibuat dengan status Belum: Akte Kelahiran, Kartu Keluarga, Ijazah, Rapor, Foto 3x4. Kamu bisa lampirkan filenya di halaman detail siswa.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    if (isEdit) {
                      final s = widget.existing!;
                      s.nama = _nama.text.trim();
                      s.nis = _nis.text.trim();
                      s.nisn = _nisn.text.trim();
                      s.kelas = _kelas.text.trim();
                      s.jenisKelamin = _jk;
                      s.tempatLahir = _tempat.text.trim();
                      s.tanggalLahir = _tanggal.text.trim();
                      s.namaOrtu = _ortu.text.trim();
                      s.telepon = _telepon.text.trim();
                      s.alamat = _alamat.text.trim();
                      Navigator.pop(context, s);
                    } else {
                      final s = Student.baru(
                        nama: _nama.text.trim(),
                        nis: _nis.text.trim(),
                        nisn: _nisn.text.trim(),
                        kelas: _kelas.text.trim(),
                        jenisKelamin: _jk,
                        tempatLahir: _tempat.text.trim(),
                        tanggalLahir: _tanggal.text.trim(),
                        namaOrtu: _ortu.text.trim(),
                        telepon: _telepon.text.trim(),
                        alamat: _alamat.text.trim(),
                      );
                      Navigator.pop(context, s);
                    }
                  },
                  child: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Siswa'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
