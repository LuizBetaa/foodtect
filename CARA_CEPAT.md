# Cara Cepat: Uji Deteksi dari HP (tanpa pasang aplikasi)

1. Taruh `best_model.pt` (dari Drive: DataSet/4. Hasil Training/) ke folder `backend/models/`.
2. Nyalakan **Personal Hotspot** di iPhone, lalu sambungkan MacBook ke hotspot itu.
3. Buka Terminal, ketik `cd ` (pakai spasi), seret folder `backend` ke Terminal, lalu tekan Enter.
4. Sekali saja: `bash setup_mac.sh`
5. Setiap mau demo: `bash jalankan_server.sh`
   Akan muncul alamat seperti `http://172.20.10.2:8000`.
6. Di iPhone, buka **Safari**, lalu ketik alamat itu.
7. Ketuk **Ambil Foto** atau **Pilih dari Galeri**. Hasil deteksi dan tabel gizinya akan muncul.

Supaya mudah dibuka lagi: di Safari ketuk Share, lalu **Add to Home Screen**. Ikonnya akan muncul seperti aplikasi.
