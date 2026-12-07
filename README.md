# Berkas Siswa — Android (Flutter, Offline)

APK Android offline untuk mengatur data dan berkas siswa. Data tersimpan lokal di HP (SharedPreferences + file di penyimpanan aplikasi). Tidak perlu internet / server.

## Fitur

- **Beranda:** total siswa, berkas lengkap, belum lengkap, berkas ada, per kelas
- **Daftar Siswa:** cari nama / NIS / NISN, filter kelas, tambah / edit / hapus (tekan lama untuk hapus)
- **Tambah Siswa:** nama, NIS, NISN, kelas, jenis kelamin, tempat/tanggal lahir, nama orang tua, telepon, alamat. Saat disimpan, 5 berkas wajib otomatis dibuat: Akte Kelahiran, Kartu Keluarga, Ijazah, Rapor, Foto 3x4
- **Detail Siswa:** data lengkap + daftar berkas, status Ada / Belum, lampirkan file PDF / foto dari HP (disalin ke penyimpanan aplikasi), hapus file, tambah jenis berkas lain (KTP Orang Tua, KIP/PKH, Surat Pindah, Lainnya)
- **Export CSV:** tombol download di Beranda menampilkan CSV daftar siswa (salin manual untuk sekarang)

## Cara dapat APK

1. Buat repo GitHub baru, misal `takterbatas/berkas-siswa-android`, push semua file ini ke branch `main` — **upload isi folder, bukan foldernya**, supaya `pubspec.yaml` dan `lib/` ada di root. File `.github` harus dibuat manual kalau tidak ikut ter-upload.
2. Buka repo di GitHub → tab **Actions** → tunggu workflow **Build APK** hijau.
3. Klik run yang hijau → **Artifacts** → download `berkas-siswa-apk`.
4. Di HP Android: buka file APK → izinkan **Install unknown apps** → Install.

```
git init
git add .
git commit -m "Berkas Siswa Android 1.0.0"
git branch -M main
git remote add origin https://github.com/takterbatas/berkas-siswa-android.git
git push -u origin main
```

## Cara build lokal (opsional)

Butuh Flutter 3.35 + Android Studio + JDK 17.

```
flutter pub get
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Batasan jujur

- **APK belum ter-build di sini** — di lingkungan ini tidak ada Flutter/Android SDK, jadi APK baru jadi setelah workflow GitHub Actions jalan (atau build lokal di Android Studio).
- Data hanya di HP ini. Kalau HP hilang / aplikasi di-uninstall tanpa backup, data hilang. Backup berkas penting secara berkala.
- Tidak ada login, tidak ada sinkron server, tidak ada multi-user. Itu sengaja sesuai pilihan offline.
- File yang dilampirkan disalin ke penyimpanan aplikasi, bukan ke galeri publik.

## Lisensi

MIT.
