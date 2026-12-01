"""Backend FastAPI: deteksi bahan makanan (RT-DETR) + informasi gizi per 100 g (TKPI 2020).

Jalankan:  python -m app.main      (dari folder backend)
Dokumentasi API otomatis: http://<ip-laptop>:8000/docs
"""
import io
import os
import socket
import time

import torch
from fastapi import FastAPI, File, HTTPException, Query, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from PIL import Image, ImageOps
from ultralytics import RTDETR

from . import database
from .gizi import cocokkan_gizi

BASE = os.path.join(os.path.dirname(__file__), "..")
MODEL_PATH = os.environ.get("MODEL_PATH", os.path.join(BASE, "models", "best_model.pt"))
CONF_DEFAULT = 0.50   # ambang keyakinan sesuai proposal
IMGSZ = 640


def pilih_device() -> str:
    if torch.cuda.is_available():
        return "cuda"
    if getattr(torch.backends, "mps", None) and torch.backends.mps.is_available():
        return "mps"          # GPU Apple Silicon (MacBook M1/M2/M3)
    return "cpu"


app = FastAPI(title="API Deteksi Bahan Makanan dan Informasi Gizi", version="1.0")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

MODEL = None
DEVICE = pilih_device()
TABEL_GIZI = {}


@app.on_event("startup")
def muat():
    global MODEL, TABEL_GIZI
    if not os.path.exists(MODEL_PATH):
        raise RuntimeError(f"File model tidak ditemukan: {MODEL_PATH}. Taruh best_model.pt di folder models/.")
    MODEL = RTDETR(MODEL_PATH)
    # pemanasan agar permintaan pertama tidak lambat
    MODEL.predict(Image.new("RGB", (IMGSZ, IMGSZ)), imgsz=IMGSZ, device=DEVICE, verbose=False)
    database.init_db()
    TABEL_GIZI = database.ambil_semua()
    print(f"Model dimuat dari {MODEL_PATH} | device: {DEVICE} | kelas: {list(MODEL.names.values())}")


@app.get("/", include_in_schema=False)
def halaman_utama():
    """Halaman web sederhana untuk mencoba deteksi dari browser HP/laptop."""
    return FileResponse(os.path.join(os.path.dirname(__file__), "static", "index.html"))


@app.get("/api/v1/health")
def health():
    return {"status": "ok", "device": DEVICE, "kelas": list(MODEL.names.values()) if MODEL else []}


@app.get("/api/v1/gizi")
def daftar_gizi():
    """Isi tabel gizi TKPI yang dipakai sistem."""
    return list(TABEL_GIZI.values())


@app.post("/api/v1/detect-nutrition")
async def detect_nutrition(
    file: UploadFile = File(..., description="Foto hidangan (jpg/png)"),
    conf: float = Query(CONF_DEFAULT, ge=0.05, le=0.95, description="Ambang keyakinan"),
):
    data = await file.read()
    try:
        img = Image.open(io.BytesIO(data))
        img = ImageOps.exif_transpose(img).convert("RGB")   # perbaiki rotasi foto HP
    except Exception:  # bukan gambar / format tidak didukung
        raise HTTPException(status_code=400, detail="File bukan gambar yang valid.")

    t0 = time.perf_counter()
    hasil = MODEL.predict(img, imgsz=IMGSZ, conf=conf, device=DEVICE, verbose=False)[0]
    waktu_ms = (time.perf_counter() - t0) * 1000

    names = hasil.names
    deteksi = []
    for box, c, s in zip(hasil.boxes.xyxy.tolist(), hasil.boxes.cls.tolist(), hasil.boxes.conf.tolist()):
        if s < conf:
            continue
        kelas = names[int(c)]
        deteksi.append({
            "kelas": kelas,
            "nama": TABEL_GIZI.get(kelas, {}).get("nama", kelas),
            "confidence": round(float(s), 3),
            "bbox": [round(v, 1) for v in box],   # x1, y1, x2, y2 dalam piksel foto asli
        })
    deteksi.sort(key=lambda d: -d["confidence"])

    return {
        "berhasil": True,
        "jumlah_objek": len(deteksi),
        "ukuran_gambar": {"lebar": img.width, "tinggi": img.height},
        "waktu_proses_ms": round(waktu_ms, 1),
        "deteksi": deteksi,
        "satuan_gizi": "per 100 g (TKPI 2020)",
        "gizi_per_bahan": cocokkan_gizi(deteksi, TABEL_GIZI),
    }


def ip_lokal() -> list:
    ips = set()
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ips.add(s.getsockname()[0])
        s.close()
    except OSError:
        pass
    try:
        for info in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET):
            if not info[4][0].startswith("127."):
                ips.add(info[4][0])
    except OSError:
        pass
    return sorted(ips)


if __name__ == "__main__":
    import uvicorn
    port = int(os.environ.get("PORT", 8000))
    print("=" * 60)
    print("Server berjalan. Buka alamat ini di browser HP (Safari/Chrome):")
    for ip in ip_lokal() or ["(IP tidak terdeteksi, cek System Settings > Wi-Fi)"]:
        print(f"   http://{ip}:{port}")
    print(f"Uji di browser laptop: http://localhost:{port}   (dokumentasi API: /docs)")
    print("=" * 60)
    uvicorn.run("app.main:app", host="0.0.0.0", port=port)
