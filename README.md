# abot_mobile

Aplikasi mobile Flutter untuk chatbot **Abot** (pemantauan suhu telur & inkubator). Aplikasi mendukung mode **offline** menggunakan `assets/data.json` dan mode **online** yang terhubung ke backend PHP (`../index.php`).

## Fitur Utama

- Pencocokan percakapan berbasis `assets/data.json` menggunakan normalisasi teks dan perhitungan kemiripan string (`similarTextPercent`, meniru logika `funcs.php`).
- Dukungan koneksi API ke server PHP (`GET index.php?key=...&input=...`) dengan URL dan API key yang bisa diatur langsung dari dalam aplikasi.
- Halaman awal ringkasan suhu inkubator (`37,6°C`) dan penyimpanan (`14°C`) beserta tombol cepat contoh pertanyaan.
- Drawer daftar seluruh topik `data.json`, mode chat sementara (incognito), serta tombol salin jawaban.

## Menjalankan Aplikasi

```bash
flutter pub get
flutter run          # Jalankan ke HP Android / emulator
flutter run -d chrome # Preview di browser Chrome
```

Build APK release:

```bash
flutter build apk --release
```

Verifikasi kode & test:

```bash
flutter analyze
flutter test
```

> Catatan: Jika memperbarui `../data.json`, salin juga ke `assets/data.json` lalu jalankan ulang `flutter run`.
