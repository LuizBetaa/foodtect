"""Pencocokan hasil deteksi dengan data gizi TKPI 2020.

Setiap kelas bahan yang terdeteksi dicocokkan dengan nilai kalori, karbohidrat,
dan protein per 100 g dari basis data. Nilai ditampilkan per bahan apa adanya,
tanpa dikalikan berat porsi dan tanpa dijumlahkan.
"""
from collections import Counter


def cocokkan_gizi(deteksi: list, tabel_gizi: dict) -> list:
    """deteksi = [{'kelas': str, 'confidence': float, ...}], tabel_gizi = database.ambil_semua()."""
    jumlah = Counter(d["kelas"] for d in deteksi if d["kelas"] in tabel_gizi)
    keyakinan = {}
    for d in deteksi:
        keyakinan[d["kelas"]] = max(keyakinan.get(d["kelas"], 0.0), d.get("confidence", 0.0))

    hasil = []
    # urut dari keyakinan tertinggi agar bahan yang paling jelas tampil di atas
    for kelas in sorted(jumlah, key=lambda k: -keyakinan[k]):
        g = tabel_gizi[kelas]
        hasil.append({
            "kelas": kelas,
            "nama": g["nama"],
            "jumlah_terdeteksi": jumlah[kelas],
            "kalori_kkal": g["kalori_per100g"],
            "karbohidrat_g": g["karbohidrat_per100g"],
            "protein_g": g["protein_per100g"],
        })
    return hasil
