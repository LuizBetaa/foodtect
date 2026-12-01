# FoodTect – Pengenalan Bahan Makanan Siap Saji

Kode program skripsi **"Pengenalan Bahan Makanan Siap Saji Menggunakan Metode Real-Time Detection Transformer (RT-DETR)"**.

- **Penyusun:** Luis Fernando (535220116)
- **Dosen pembimbing:** Dra. Chairisni Lubis, M.Kom.
- **Program studi:** Teknik Informatika, Fakultas Teknologi Informasi, Universitas Tarumanagara (2026)

FoodTect mengenali bahan makanan pada foto makanan siap saji, menandai setiap bahan dengan kotak, nama, dan persentase keyakinan, lalu menampilkan kalori, karbohidrat, dan protein per 100 gram berdasarkan Tabel Komposisi Pangan Indonesia (TKPI) 2020.

## Bahan yang dikenali

Almond, daging ayam, kacang mete, kentang, tahu, telur, tempe, timun, tomat, dan wortel.

## Struktur folder

| Folder | Isi |
|---|---|
| `backend/` | Server FastAPI (Python) yang menjalankan model RT-DETR dan basis data gizi TKPI 2020 |
| `flutter/foodtect/` | Aplikasi mobile FoodTect (Flutter, diuji di iPhone) |

## Model

| Keterangan | Nilai |
|---|---|
| Arsitektur | RT-DETR-L (backbone HGNetv2), Ultralytics |
| Dataset | 2.029 citra, 10 kelas (Roboflow versi 4), dibagi 80 : 10 : 10 |
| Pelatihan | 100 epoch, batch 8, GPU Tesla T4 (Kaggle) |
| Hasil data uji | mAP@0,5 0,665 · mAP@0,5:0,95 0,480 · Precision 0,714 · Recall 0,660 |
| Kecepatan | 42,4 ms per citra (23,6 FPS) pada GPU Tesla T4 |

File bobot model (`best_model.pt`) tidak disimpan di repository ini karena ukurannya besar. Salin file model ke `backend/models/best_model.pt` sebelum server dijalankan.

## Cara menjalankan

**1. Server (macOS, Apple Silicon)**

```bash
cd backend
bash setup_mac.sh          # sekali saja, memasang paket Python
bash jalankan_server.sh    # menjalankan server di port 8000
```

Catat alamat yang muncul di Terminal, misalnya `http://192.168.x.x:8000`.

**2. Aplikasi**

```bash
cd flutter/foodtect
flutter pub get
flutter run --release
```

Buka FoodTect di iPhone, tekan ikon ⚙, isi alamat server, lalu tekan **Tes Koneksi**. Ponsel dan laptop harus berada pada jaringan WiFi yang sama.

Panduan lengkap tersedia di Manual Book FoodTect v1.4.
