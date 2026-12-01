"""Basis data gizi TKPI 2020 (SQLite).

Nilai kalori, karbohidrat, dan protein per 100 g bagian yang dapat dimakan (BDD)
diambil dari Tabel 2.3 pada proposal (sumber: TKPI 2020).
"""
import os
import sqlite3

DB_PATH = os.environ.get("DB_PATH", os.path.join(os.path.dirname(__file__), "..", "gizi_tkpi.db"))

# kelas: (nama tampilan, karbohidrat g, protein g, kalori kkal)  -> per 100 g
DATA_TKPI = {
    "tomat":       ("Tomat",        4.2,  1.3,  24.0),
    "wortel":      ("Wortel",       7.9,  1.0,  36.0),
    "timun":       ("Timun",        2.7,  0.7,  12.0),
    "kentang":     ("Kentang",     13.5,  2.0,  62.0),
    "daging_ayam": ("Daging Ayam",  0.0, 18.2, 298.0),
    "telur":       ("Telur",        0.7, 12.4, 154.0),
    "tahu":        ("Tahu",         0.8, 10.9,  80.0),
    "tempe":       ("Tempe",       13.5, 20.8, 201.0),
    "mete":        ("Kacang Mete", 26.5, 16.1, 616.0),
    "almond":      ("Almond",      19.7, 21.2, 579.0),
}


def init_db(path: str = DB_PATH) -> None:
    """Membuat tabel gizi dan mengisinya jika belum ada."""
    con = sqlite3.connect(path)
    con.execute(
        """CREATE TABLE IF NOT EXISTS gizi_tkpi (
               kelas TEXT PRIMARY KEY,
               nama TEXT NOT NULL,
               karbohidrat_per100g REAL NOT NULL,
               protein_per100g REAL NOT NULL,
               kalori_per100g REAL NOT NULL
           )"""
    )
    con.executemany(
        "INSERT OR IGNORE INTO gizi_tkpi VALUES (?, ?, ?, ?, ?)",
        [(k, *v) for k, v in DATA_TKPI.items()],
    )
    con.commit()
    con.close()


def ambil_semua(path: str = DB_PATH) -> dict:
    """Mengembalikan {kelas: dict data gizi per 100 g}."""
    con = sqlite3.connect(path)
    con.row_factory = sqlite3.Row
    rows = con.execute("SELECT * FROM gizi_tkpi").fetchall()
    con.close()
    return {r["kelas"]: dict(r) for r in rows}
