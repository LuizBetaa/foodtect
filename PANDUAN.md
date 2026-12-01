# Panduan Menjalankan Sistem Deteksi Gizi Makanan

Sistem terdiri dari dua bagian:

1. **Backend (server)**: berjalan di MacBook. Menerima foto, menjalankan model RT-DETR, mencocokkan bahan yang terdeteksi dengan data gizi TKPI, lalu mengirim hasil.
2. **Aplikasi mobile (Flutter)**: berjalan di HP Android atau iPhone, dengan kode yang sama. Mengambil foto, mengirim ke server, lalu menampilkan kotak deteksi dan kandungan gizi per 100 g setiap bahan.

HP dan MacBook **harus tersambung ke WiFi yang sama**. Kalau di kampus WiFi-nya tidak bisa, nyalakan **hotspot dari HP**, lalu sambungkan MacBook ke hotspot itu.

---

## Bagian A. Menjalankan Backend di MacBook (sekali setup, ±15 menit)

### A1. Pastikan Python sudah terpasang
Buka **Terminal** (Cmd + Spasi, ketik "Terminal"), lalu ketik:
```
python3 --version
```
Kalau muncul `Python 3.10` atau lebih baru, lanjut. Kalau belum ada atau versinya di bawah 3.10, pasang Python dari https://www.python.org/downloads/macos/ (pilih versi 3.12).

### A2. Taruh file model
1. Buka Google Drive: `DataSet/4. Hasil Training/`
2. Download **best_model.pt** (hasil akhir training v2, 100 epoch, ±66 MB).
3. Pindahkan ke folder `backend/models/`. Nama file harus tetap `best_model.pt`.

### A3. Pasang library (sekali saja)
Di Terminal, masuk ke folder backend. Cara paling mudah: ketik `cd ` (pakai spasi), lalu **seret folder `backend` dari Finder ke jendela Terminal**, lalu tekan Enter. Setelah itu:
```
bash setup_mac.sh
```
Tunggu sampai muncul tulisan "Selesai" (±5–10 menit, karena mengunduh PyTorch).

### A4. Jalankan server
```
bash jalankan_server.sh
```
Akan muncul tulisan seperti:
```
Server berjalan. Masukkan alamat ini di aplikasi Android:
   http://192.168.1.7:8000
```
**Catat alamat itu**, karena alamat ini yang dimasukkan di aplikasi. Biarkan jendela Terminal ini terbuka selama demo.

Kalau macOS bertanya "Do you want the application python to accept incoming network connections?", klik **Allow**.

### A5. Coba server dari browser laptop
Buka http://localhost:8000/docs, lalu:
1. Klik **POST /api/v1/detect-nutrition**, lalu **Try it out**.
2. Pilih satu foto makanan, lalu klik **Execute**.
3. Di bagian *Response body* akan muncul hasil deteksi dan gizinya dalam bentuk JSON.

Tampilan ini juga bisa di-screenshot untuk Bab 4.7.1 (implementasi backend).

---

## Bagian B. Memasang Flutter di MacBook (sekali saja, ±20–30 menit)

1. Buka https://docs.flutter.dev/get-started/install/macos/mobile-android dan ikuti langkah **Install the Flutter SDK**. Cara paling mudah adalah lewat VS Code, atau dengan download file zip Flutter lalu diekstrak ke folder `~/development`.
2. Di **Android Studio**, buka **Settings → Plugins**, cari **Flutter**, klik Install (plugin Dart ikut terpasang), lalu restart Android Studio.
3. Di Android Studio, buka **Settings → Languages & Frameworks → Android SDK → SDK Tools**, centang **Android SDK Command-line Tools**, lalu Apply.
4. Di Terminal, jalankan:
   ```
   flutter doctor
   flutter doctor --android-licenses
   ```
   Pada perintah kedua, tekan `y` untuk semua pertanyaan. Pastikan baris **Flutter** dan **Android toolchain** di `flutter doctor` sudah centang hijau. Baris Xcode dan Chrome boleh tidak centang.

---

## Bagian C. Membuat dan Menjalankan Aplikasi Android

### C1. Siapkan project
Di Terminal, masuk ke folder `flutter` (cara seret folder seperti di A3), lalu:
```
bash siapkan_project.sh
```
Script ini membuat project `gizi_makanan`, memasukkan kode aplikasi, dan mengatur izin internet.

### C2. Sambungkan HP Android
1. Di HP, buka **Pengaturan → Tentang ponsel**, lalu ketuk **Nomor build** 7 kali sampai muncul "Anda sekarang developer".
2. Buka **Pengaturan → Opsi pengembang**, lalu aktifkan **USB debugging**.
3. Colokkan HP ke MacBook dengan kabel data. Kalau di HP muncul pertanyaan "Izinkan USB debugging?", ketuk **Izinkan**.

### C3. Jalankan aplikasi di HP
**Cara 1, lewat Android Studio:** buka folder `flutter/gizi_makanan` dengan **File → Open**, pilih HP kamu di daftar perangkat di bagian atas, lalu klik tombol ▶ Run.

**Cara 2, lewat Terminal:**
```
cd gizi_makanan
flutter run
```

### C4. Atur alamat server di aplikasi
1. Buka aplikasi, lalu ketuk ikon ⚙️ di kanan atas.
2. Isi alamat dari langkah A4, misalnya `http://192.168.1.7:8000`.
3. Ketuk **Tes Koneksi**. Harus muncul ✅ Terhubung.
4. Ketuk **Simpan**.

### C5. Membuat file APK (untuk dipasang tanpa kabel)
```
cd gizi_makanan
flutter build apk --release
```
File APK-nya ada di `gizi_makanan/build/app/outputs/flutter-apk/app-release.apk`. Kirim file itu ke HP (lewat WhatsApp, Google Drive, atau kabel), lalu pasang. Kalau diminta, izinkan "Instal dari sumber tidak dikenal".

---

## Bagian D. Menjalankan Aplikasi di iPhone

Kode aplikasinya sama dengan Android. Yang berbeda hanya cara memasangnya.

### D1. Pasang Xcode (sekali saja, ±1 jam karena ukurannya ±10 GB)
1. Buka **App Store** di MacBook, cari **Xcode**, lalu klik Get atau Install.
2. Setelah terpasang, buka Xcode sekali. Setujui lisensinya dan tunggu sampai komponen tambahan selesai dipasang. Kalau ditanya platform, centang **iOS**.
3. Di Terminal, jalankan:
   ```
   sudo xcode-select -s /Applications/Xcode.app
   sudo xcodebuild -runFirstLaunch
   brew install cocoapods
   ```
   Kalau `brew` belum ada, ganti baris terakhir dengan `sudo gem install cocoapods`.
4. Jalankan `flutter doctor`. Baris **Xcode** harus centang hijau.

### D2. Siapkan iPhone
1. Colokkan iPhone ke MacBook dengan kabel. Di iPhone, ketuk **Trust / Percayai** lalu masukkan kode sandi.
2. Di iPhone, buka **Settings → Privacy & Security → Developer Mode**, aktifkan, lalu iPhone akan restart. Kalau menu itu belum muncul, lanjut dulu ke D3. Menu ini akan muncul setelah Xcode mengenali iPhone.

### D3. Atur tanda tangan aplikasi (sekali saja)
1. Jalankan `bash siapkan_project.sh` di folder `flutter` (sama seperti C1).
2. Di Finder, buka `flutter/gizi_makanan/ios/` lalu klik dua kali **Runner.xcworkspace** sampai Xcode terbuka.
3. Di panel kiri klik **Runner** (ikon biru paling atas), lalu buka tab **Signing & Capabilities**.
4. Centang **Automatically manage signing**. Di bagian **Team**, klik **Add an Account**, lalu login dengan Apple ID. Setelah itu, pilih tim **(Personal Team)**.
5. Ubah **Bundle Identifier** menjadi nama yang unik, misalnya `com.luisfernando.gizimakanan`.

### D4. Pasang ke iPhone
Di Terminal, dari folder `flutter/gizi_makanan`:
```
flutter devices
flutter run --release
```
Pastikan iPhone muncul di `flutter devices`. Mode `--release` membuat aplikasi tetap bisa dibuka dari layar utama walaupun kabelnya sudah dicabut.

Saat pertama kali dibuka:
- Kalau muncul "Untrusted Developer", buka **Settings → General → VPN & Device Management**, pilih Apple ID-mu, lalu ketuk **Trust**.
- Kalau aplikasi meminta izin **Jaringan Lokal / Local Network**, ketuk **Allow**. Tanpa izin ini, aplikasi tidak bisa terhubung ke server di laptop.
- Izinkan juga akses kamera dan foto.

Dengan Apple ID gratis, aplikasi hanya berlaku **7 hari**. Setelah itu aplikasi tidak bisa dibuka dan perlu dipasang ulang dengan langkah D4. **Pasang ulang sehari sebelum sidang.**

### D5. Koneksi saat demo dengan iPhone
1. Di iPhone, nyalakan **Personal Hotspot** (Settings → Personal Hotspot).
2. Sambungkan MacBook ke hotspot iPhone itu.
3. Jalankan server (`bash jalankan_server.sh`). Alamatnya biasanya berawalan `http://172.20.10.x:8000`.
4. Di aplikasi, ketuk ⚙️, isi alamat itu, lalu **Tes Koneksi**.

---

## Bagian E. Menjalankan Versi Android Tanpa HP Android (Emulator)

Berguna untuk menunjukkan bahwa aplikasi juga berjalan di Android, sesuai proposal.
1. Di Android Studio, buka **Device Manager** (ikon HP di sisi kanan), lalu klik **+ → Create Virtual Device**.
2. Pilih **Pixel 7**, lalu Next. Pilih system image terbaru (klik download kalau perlu), lalu Finish.
3. Klik ▶ di samping emulator untuk menyalakannya.
4. Di Terminal, dari folder `flutter/gizi_makanan`, jalankan `flutter run`, lalu pilih emulator itu.
5. Di aplikasi, isi alamat server dengan **`http://10.0.2.2:8000`**. Ini alamat khusus emulator untuk menghubungi laptop yang menjalankannya.
6. Untuk mencoba foto, seret file foto dari Finder ke jendela emulator. Foto akan masuk ke galeri emulator, lalu pilih lewat tombol **Galeri** di aplikasi.

Kalau mau langsung membuat file APK untuk dipasang di HP Android teman, lihat langkah C5.

---

## Bagian F. Checklist Saat Sidang

1. Nyalakan hotspot HP, lalu sambungkan MacBook ke hotspot itu.
2. Jalankan `bash jalankan_server.sh`, lalu catat alamat IP yang muncul.
3. Buka aplikasi, ketuk ⚙️, isi alamat baru, lalu **Tes Koneksi**. Alamat IP bisa berubah setiap ganti jaringan, jadi selalu dicek ulang.
4. Siapkan 3–5 foto hidangan di galeri HP sebagai cadangan kalau pencahayaan ruangan kurang bagus.
5. Colokkan charger MacBook, dan jalankan `caffeinate -dims` di Terminal lain supaya laptop tidak tidur.

---

## Masalah yang Sering Terjadi

| Masalah | Penyebab dan solusi |
|---|---|
| Tes Koneksi gagal | HP dan laptop beda jaringan, alamat IP salah, atau server belum jalan. Cek ulang langkah F1–F3. Coba juga buka alamat server di browser HP (`http://IP:8000/docs`). |
| `File model tidak ditemukan` saat menjalankan server | `best_model.pt` belum ditaruh di `backend/models/` atau namanya salah. |
| Analisis lambat (lebih dari 5 detik) | Normal di laptop tanpa GPU NVIDIA. Di MacBook M1/M2/M3 server otomatis memakai GPU Apple (`device: mps`). |
| `flutter: command not found` | Flutter belum masuk PATH. Ulangi langkah B1, lalu tutup dan buka lagi Terminal. |
| Build gagal karena Gradle/Java | Jalankan `flutter doctor` dan ikuti saran perbaikannya, atau buka project di Android Studio supaya Gradle diunduh otomatis. Kirim screenshot error ke Claude. |
| Kotak deteksi tidak pas di foto | Kirim screenshot ke Claude. |

---

## Struktur Kode (untuk dijelaskan di Bab 4.7)

```
backend/
  app/main.py      → server FastAPI, endpoint POST /api/v1/detect-nutrition
  app/gizi.py      → mencocokkan kelas terdeteksi dengan data gizi (Bab 2.2.5)
  app/database.py  → tabel gizi TKPI 2020 per 100 g di SQLite (Tabel 2.3)
  models/          → tempat file best_model.pt
flutter/lib/
  home_page.dart   → Modul Home (Gambar 3.13)
  input_page.dart  → Modul Input (Gambar 3.14)
  output_page.dart → Modul Output (Gambar 3.15)
  api.dart         → komunikasi HTTP ke backend
  models.dart      → struktur data hasil JSON
  riwayat.dart     → riwayat pemindaian terakhir
```

Contoh respons JSON dari server:
```json
{
  "berhasil": true,
  "jumlah_objek": 3,
  "ukuran_gambar": {"lebar": 1280, "tinggi": 960},
  "waktu_proses_ms": 412.5,
  "deteksi": [
    {"kelas": "telur", "nama": "Telur", "confidence": 0.91, "bbox": [210.4, 150.2, 480.9, 390.7]},
    {"kelas": "tomat", "nama": "Tomat", "confidence": 0.88, "bbox": [500.1, 300.0, 620.5, 410.2]},
    {"kelas": "tomat", "nama": "Tomat", "confidence": 0.80, "bbox": [640.0, 310.3, 760.8, 420.9]}
  ],
  "satuan_gizi": "per 100 g (TKPI 2020)",
  "gizi_per_bahan": [
    {"kelas": "telur", "nama": "Telur", "jumlah_terdeteksi": 1, "kalori_kkal": 154.0, "karbohidrat_g": 0.7, "protein_g": 12.4},
    {"kelas": "tomat", "nama": "Tomat", "jumlah_terdeteksi": 2, "kalori_kkal": 24.0, "karbohidrat_g": 4.2, "protein_g": 1.3}
  ]
}
```
