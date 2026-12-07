/// Satu berkas milik siswa. Status Ada = file sudah dilampirkan.
class Berkas {
  final String id;
  final String jenis;
  String namaFile;
  String path;
  bool ada;
  String tanggal;

  Berkas({
    required this.id,
    required this.jenis,
    this.namaFile = '',
    this.path = '',
    this.ada = false,
    this.tanggal = '',
  });

  factory Berkas.fromJson(Map<String, dynamic> j) => Berkas(
        id: j['id'] as String? ?? '',
        jenis: j['jenis'] as String? ?? '',
        namaFile: j['namaFile'] as String? ?? '',
        path: j['path'] as String? ?? '',
        ada: j['ada'] as bool? ?? false,
        tanggal: j['tanggal'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'jenis': jenis,
        'namaFile': namaFile,
        'path': path,
        'ada': ada,
        'tanggal': tanggal,
      };
}

const List<String> jenisBerkasWajib = [
  'Akte Kelahiran',
  'Kartu Keluarga',
  'Ijazah',
  'Rapor',
  'Foto 3x4',
];

const List<String> jenisBerkasTambahan = [
  'KTP Orang Tua',
  'KIP / PKH',
  'Surat Pindah',
  'Lainnya',
];

class Student {
  final String id;
  String nama;
  String nis;
  String nisn;
  String kelas;
  String jenisKelamin; // L / P
  String tempatLahir;
  String tanggalLahir; // yyyy-MM-dd
  String namaOrtu;
  String telepon;
  String alamat;
  List<Berkas> berkas;

  Student({
    required this.id,
    required this.nama,
    this.nis = '',
    this.nisn = '',
    this.kelas = '',
    this.jenisKelamin = 'L',
    this.tempatLahir = '',
    this.tanggalLahir = '',
    this.namaOrtu = '',
    this.telepon = '',
    this.alamat = '',
    List<Berkas>? berkas,
  }) : berkas = berkas ?? [];

  factory Student.baru({
    required String nama,
    String nis = '',
    String nisn = '',
    String kelas = '',
    String jenisKelamin = 'L',
    String tempatLahir = '',
    String tanggalLahir = '',
    String namaOrtu = '',
    String telepon = '',
    String alamat = '',
  }) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final list = jenisBerkasWajib
        .map((j) => Berkas(id: '${id}_$j', jenis: j))
        .toList();
    return Student(
      id: id,
      nama: nama,
      nis: nis,
      nisn: nisn,
      kelas: kelas,
      jenisKelamin: jenisKelamin,
      tempatLahir: tempatLahir,
      tanggalLahir: tanggalLahir,
      namaOrtu: namaOrtu,
      telepon: telepon,
      alamat: alamat,
      berkas: list,
    );
  }

  int get berkasAda => berkas.where((b) => b.ada).length;
  int get berkasTotal => berkas.length;
  bool get berkasLengkap => berkas.isNotEmpty && berkas.every((b) => b.ada);
  String get ringkasanBerkas => '$berkasAda/$berkasTotal berkas';

  factory Student.fromJson(Map<String, dynamic> j) => Student(
        id: j['id'] as String? ?? '',
        nama: j['nama'] as String? ?? '',
        nis: j['nis'] as String? ?? '',
        nisn: j['nisn'] as String? ?? '',
        kelas: j['kelas'] as String? ?? '',
        jenisKelamin: j['jenisKelamin'] as String? ?? 'L',
        tempatLahir: j['tempatLahir'] as String? ?? '',
        tanggalLahir: j['tanggalLahir'] as String? ?? '',
        namaOrtu: j['namaOrtu'] as String? ?? '',
        telepon: j['telepon'] as String? ?? '',
        alamat: j['alamat'] as String? ?? '',
        berkas: ((j['berkas'] as List?) ?? [])
            .map((e) => Berkas.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'nis': nis,
        'nisn': nisn,
        'kelas': kelas,
        'jenisKelamin': jenisKelamin,
        'tempatLahir': tempatLahir,
        'tanggalLahir': tanggalLahir,
        'namaOrtu': namaOrtu,
        'telepon': telepon,
        'alamat': alamat,
        'berkas': berkas.map((b) => b.toJson()).toList(),
      };
}
