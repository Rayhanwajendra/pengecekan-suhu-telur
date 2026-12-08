# Chatbot Pemantauan Suhu Telur & Inkubator

Aplikasi chatbot berbasis **Flutter (Mobile/Web)** dan **PHP (REST API + JSON)** untuk membantu memantau kondisi suhu inkubator penetasan serta ruang penyimpanan telur berdasarkan basis pengetahuan `data.json`.

## Fitur Utama

- **Pemantauan Suhu Telur & Inkubator:** Menampilkan ringkasan suhu inkubator (`37,6°C`, kelembapan `58%`) dan ruang penyimpanan (`14°C`) serta tombol pertanyaan cepat di halaman awal.
- **Berbasis JSON (`data.json`):** Pencocokan pertanyaan menggunakan normalisasi teks (huruf kecil, hapus spasi dan tanda baca `. , ? !`) serta algoritma kemiripan string (`similar_text`) dan variasi jawaban acak.
- **3 Mode Chatbot:**
  - **`Quantum 3`** — Mode lokal offline membaca `mobile/assets/data.json` (ambang kemiripan 20%).
  - **`Abot JSON`** — Mode lokal offline dengan pencocokan lebih ketat (ambang kemiripan 45%).
  - **`PHP Server`** — Terhubung langsung ke backend PHP (`index.php`) melalui jaringan lokal (Wi-Fi) maupun internet (tunnel/hosting).
- **Antarmuka Minimalis:** Mendukung chat sementara (*incognito*), drawer daftar seluruh topik dari `data.json`, dialog status pemantauan telur, pengaturan URL Server PHP langsung di aplikasi, dan tombol salin jawaban.

## Struktur Proyek

| File / Folder | Peran |
|---|---|
| `index.php` | Endpoint API PHP (`GET index.php?key=...&input=...`) yang mengembalikan respons JSON |
| `funcs.php` | Logika pencocokan teks (`load_data`, `normalize`, `get_response`) |
| `data.json` | Basis pengetahuan percakapan pengecekan suhu telur dalam format JSON |
| `test.php` | Klien uji berbasis CLI untuk mencoba `data.json` lewat terminal |
| `mobile/` | Source code aplikasi mobile Flutter |
| `mobile/assets/data.json` | Salinan `data.json` yang dibundel di dalam aplikasi Flutter |
| `mobile/lib/main.dart` | Entry point aplikasi dan konfigurasi tema |
| `mobile/lib/models/chat_entry.dart` | Model data `KnowledgeEntry`, `ChatMessage`, dan `ChatbotReply` |
| `mobile/lib/services/chatbot_service.dart` | Logika pencocokan JSON lokal dan client API ke `index.php` |
| `mobile/lib/services/http_fetcher_*.dart` | Client HTTP lintas platform (Android/iOS dan Chrome/Web) |
| `mobile/lib/screens/chat_screen.dart` | Halaman utama chat, drawer topik, dialog status telur, dan pengaturan server PHP |
| `mobile/lib/widgets/chat_top_bar.dart` | Bar atas (tombol menu, pill status inkubator, mode chat sementara) |
| `mobile/lib/widgets/chat_message_list.dart` | Halaman awal ringkasan suhu telur dan daftar bubble percakapan |
| `mobile/lib/widgets/chat_composer.dart` | Kartu input pesan, tombol `+` contoh pertanyaan, dan pemilih mode |
| `mobile/android/app/src/main/AndroidManifest.xml` | Izin `INTERNET` dan `usesCleartextTraffic="true"` untuk akses HTTP PHP |

## Topik Percakapan di `data.json`

Beberapa pertanyaan yang tersedia untuk dicek melalui chatbot:
- `cek suhu telur`
- `cek suhu inkubator`
- `cek suhu penyimpanan telur`
- `suhu inkubator naik 39 derajat`
- `suhu penyimpanan telur biar awet`
- `atur peringatan suhu telur`
- `kenapa telur berembun saat dikeluarkan`
- `apakah suhu 14 derajat aman untuk telur`
- `berapa suhu ideal inkubator telur`
- `status alarm suhu telur`
- `rekap suhu inkubator dan penyimpanan`

## Spesifikasi Endpoint API PHP (`index.php`)

- **Method:** `GET`
- **Parameter wajib:**
  - `key`: API key server (default: `qna-st407`)
  - `input`: teks pertanyaan dari pengguna

Contoh request:

```
GET /index.php?key=qna-st407&input=cek%20suhu%20telur
```

Contoh respons JSON (`200 OK`):

```json
{
  "timestamp": "2026-12-08 22:20:00",
  "message": "OK",
  "input": "cek suhu telur",
  "response": "Saat ini suhu di inkubator penetasan terpantau stabil pada 37,6°C dengan kelembapan 58%..."
}
```

Kode status respons lainnya: `400` (parameter kurang), `401` (API key salah), `405` (method bukan GET), `500` (`data.json` gagal dimuat).

## Cara Menjalankan

### 1. Menjalankan Server PHP (Backend)

Dari folder root proyek (tempat `index.php` berada):

- Menggunakan PHP CLI / XAMPP:
  ```bash
  C:\xampp\php\php.exe -S 0.0.0.0:8000
  ```
- Atau salin folder proyek ke `C:\xampp\htdocs\abot` lalu aktifkan **Apache** melalui XAMPP Control Panel.
- Untuk uji coba cepat lewat terminal:
  ```bash
  php test.php
  ```

### 2. Menjalankan Aplikasi Flutter (Mobile / Web)

Masuk ke folder `mobile/`:

```bash
cd mobile
flutter pub get
```

- **Jalankan di HP Android (via USB Debugging):**
  ```bash
  flutter devices
  flutter run
  ```
- **Preview di Browser Chrome:**
  ```bash
  flutter run -d chrome
  ```
- **Build file APK untuk dipasang di HP:**
  ```bash
  flutter build apk --release
  ```
  File APK berada di `mobile/build/app/outputs/flutter-apk/app-release.apk`.

### 3. Menghubungkan Aplikasi HP ke Server PHP

Buka menu **Atur Server PHP** (dari drawer kiri atau saat memilih mode **`PHP Server`**), lalu isi URL sesuai kondisi jaringan:
- **Android Emulator:** `http://10.0.2.2:8000`
- **HP & laptop di Wi-Fi yang sama:** `http://<IP-LAPTOP>:8000` (cek IP dengan `ipconfig`, atau `http://<IP-LAPTOP>/abot` jika memakai Apache XAMPP)
- **HP di Wi-Fi berbeda / kuota seluler:** jalankan tunnel seperti `ngrok http 8000` atau `cloudflared tunnel --url http://localhost:8000` (atau upload ke hosting PHP), lalu masukkan URL `https://...` tersebut.

## Pembaruan Data & Pengujian

- Jika mengubah `data.json` di folder root, salin juga pembaruannya ke `mobile/assets/data.json`, lalu hentikan (`q`) dan jalankan ulang `flutter run` agar aset terbaru ikut dimuat.
- Menjalankan analisis kode dan unit/widget test Flutter:
  ```bash
  cd mobile
  flutter analyze
  flutter test
  ```
