# Kalkulator — Android (Flutter)

Tiruan Windows Calculator ([Microsoft/calculator](https://github.com/Microsoft/calculator), lisensi MIT) untuk Android, dibuat ulang sebagai aplikasi Flutter native.

## Fitur

- **Standard:** + − × ÷, %, √, x², 1/x, +/-, C/CE/⌫, memory MC/MR/MS/M+/M-
- **Scientific:** sin cos tan + inversnya, log, ln, √, xʸ, π, e, faktorial, kurung, DEG/RAD/GRAD. Urutan operasi benar: `2+3*4 = 14`, `sin(30°) = 0.5`
- **Programmer:** HEX/DEC/OCT/BIN, AND OR XOR NOT, shift << >>, QWORD/DWORD/WORD/BYTE. Contoh: `255 DEC = FF HEX = 377 OCT = 11111111 BIN`
- **Tanggal:** selisih dua tanggal, tambah/kurangi tahun-bulan-hari
- **Konverter:** Panjang, Berat, Suhu, Volume, Luas, Kecepatan, Waktu, Data. Contoh: `1 km = 1000 m`, `100°C = 212°F`
- **Riwayat:** tersimpan lokal (SharedPreferences), bisa dihapus

## Cara dapat APK — paling mudah (tanpa install apa pun)

1. Buat repo GitHub baru, misal `takterbatas/kalkulator-android`, push semua file ini ke branch `main`.
2. Buka repo di GitHub → tab **Actions** → jalankan workflow **Build APK** (otomatis jalan saat push).
3. Setelah selesai (hijau), buka run tersebut → bagian **Artifacts** → download `kalkulator-apk`.
4. Di HP Android: buka file APK → izinkan **Install unknown apps** untuk aplikasi Files/Chrome → Install.

```
git init
git add .
git commit -m "Kalkulator Android 1.0.0"
git branch -M main
git remote add origin https://github.com/takterbatas/kalkulator-android.git
git push -u origin main
```

## Cara build lokal (opsional)

Butuh Flutter 3.35 + Android Studio + JDK 17.

```
flutter pub get
flutter analyze
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Batasan jujur

- **APK belum ter-build di sini** — di lingkungan ini tidak ada Flutter/Android SDK, jadi file APK-nya baru jadi setelah workflow GitHub Actions di atas jalan (atau build lokal di Android Studio).
- **Konverter mata uang tidak ada** — butuh API kurs live.
- **Grafik tidak ada** — engine grafik Microsoft proprietary, tidak open-source.
- Tampilan meniru Windows Calculator, bukan salinan piksel-per-piksel.

## Lisensi

MIT — lihat `LICENSE`. Kode asli Windows Calculator © Microsoft Corporation.
