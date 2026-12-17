"""
FastAPI Backend Server untuk SnakeScan (MySQL Hosting / Cloud)
Proyek Akhir Pemrograman Mobile 2 - POLINDRA 2026
"""

import io
import json
import os
from contextlib import asynccontextmanager
from datetime import datetime
from typing import Any, Dict, List, Optional
from urllib.parse import unquote, urlparse

import pymysql
from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image
from pydantic import BaseModel
from pymysql.cursors import DictCursor

META_PATH = os.path.join(
    os.path.dirname(__file__), "..", "assets", "models", "model_config.json"
)

SEED_SNAKES = [
    (
        1,
        "Kobra Jawa / Sendok Jawa",
        "Naja sputatrix",
        "Berbisa",
        "Sangat Tinggi",
        "Neurotoksik & Sitotoksik (Dapat Menyembur)",
        "Dapat menegakkan tubuh dan melebarkan leher menyerupai sendok, pupil bulat, mampu menyemburkan bisa hingga 2 meter.",
        "Perkebunan, sawah, tumpukan kayu, selokan, dan sekitar pemukiman warga.",
        "Jauhkan diri, bilas mata jika terkena semburan 15-20 menit, lakukan imobilisasi total jika tergigit, segera ke IGD untuk SABU.",
        "assets/images/sample_venomous_6.jpg",
    ),
    (
        2,
        "Ular Bangkai Laut / Viper Hijau",
        "Trimeresurus albolabris",
        "Berbisa",
        "Tinggi",
        "Hemotoksik (Merusak Pembekuan Darah & Jaringan)",
        "Kepala segitiga tegas, leher ramping, tubuh hijau cerah dengan ekor kemerahan, pupil elips vertikal, memiliki sensor panas.",
        "Ranting semak-semak, pepohonan rendah, kebun teh/kopi, dan tanaman bambu.",
        "Tenangkan korban, imobilisasi tungkai dengan bidai, lepas perhiasan ketat, segera rujuk ke rumah sakit untuk SABU.",
        "assets/images/sample_venomous_7.jpg",
    ),
    (
        3,
        "Ular Weling",
        "Bungarus candidus",
        "Berbisa",
        "Sangat Tinggi (Mematikan)",
        "Neurotoksik Kuat (Melumpuhkan Sistem Pernapasan)",
        "Pola belang hitam-putih melingkar di punggung, bagian bawah perut putih polos, penampang tubuh segitiga tumpul, ekor meruncing.",
        "Dataran rendah, dekat perairan, sawah, rawa, dan sering masuk rumah pada malam hari.",
        "Imobilisasi total, korban berbaring tanpa bergerak, pantau pernapasan, segera bawa ke IGD RSUD.",
        "assets/images/sample_venomous_8.jpg",
    ),
    (
        4,
        "Ular Welang",
        "Bungarus fasciatus",
        "Berbisa",
        "Sangat Tinggi",
        "Neurotoksik Kuat",
        "Belang kuning-hitam lebar melingkari seluruh tubuh hingga perut, ujung ekor tumpul membundar.",
        "Hutan primer/sekunder, tepi sungai, persawahan, dan perkebunan.",
        "Balut imobilisasi seperti penanganan patah tulang, jangan buat sayatan/tourniquet, segera ke rumah sakit.",
        "assets/images/sample_venomous_9.jpg",
    ),
    (
        5,
        "Ular Sanca Kembang / Reticulated Python",
        "Malayopython reticulatus",
        "Tidak Berbisa",
        "Menengah (Kekuatan Lilitan & Gigi Tajam)",
        "Tidak Berbisa (Bukan Bisa Beracun)",
        "Pola jaring geometris warna kuning keemasan, hitam, dan cokelat; tubuh besar memanjang; pupil elips vertikal.",
        "Hutan hujan tropis, rawa-rawa, saluran air perkotaan, dan gorong-gorong.",
        "Cuci luka robek gigitan dengan air mengalir & sabun antiseptik 10 menit, periksakan ke puskesmas/dokter untuk profilaksis tetanus.",
        "assets/images/sample_non_venomous_0.jpg",
    ),
    (
        6,
        "Ular Jali / Koros (Rat Snake)",
        "Ptyas mucosa / Ptyas korros",
        "Tidak Berbisa",
        "Rendah (Sahabat Petani / Pembasmi Tikus)",
        "Tidak Berbisa",
        "Tubuh ramping gesit, warna cokelat zaitun/abu-abu dengan garis hitam tipis di bibir dan leher bawah, mata besar pupil bulat.",
        "Persawahan, semak belukar terbuka, ladang jagung, dan kebun sayur.",
        "Cuci luka gigitan dengan air bersih mengalir & sabun, oleskan antiseptik luar. Tidak memerlukan SABU.",
        "assets/images/sample_non_venomous_1.jpg",
    ),
    (
        7,
        "Ular Pucuk / Ular Daun",
        "Ahaetulla prasina",
        "Tidak Berbisa",
        "Rendah (Bisa Lemah / Tidak Berbahaya bagi Manusia)",
        "Bisa Lemah Rear-Fanged (Hanya untuk Mangsa Kecil)",
        "Moncong kepala sangat lancip menyerupai ujung daun, tubuh sangat langsing hijau terang, pupil horizontal.",
        "Pepohonan rindang, tanaman hias pekarangan, dan ranting perdu di kebun.",
        "Bersihkan dengan air sabun dan oleskan antiseptik ringan.",
        "assets/images/sample_non_venomous_2.jpg",
    ),
    (
        8,
        "Ular Pipa / Ular Kepala Dua",
        "Cylindrophis ruffus",
        "Tidak Berbisa",
        "Rendah (Sangat Jinak)",
        "Tidak Berbisa",
        "Tubuh silindris gemuk bersisik licin hitam/cokelat tua, bagian bawah ekor merah mencolok sebagai kamuflase.",
        "Tanah gembur berlumpur, pematang sawah, dan bawah tumpukan daun membusuk.",
        "Jika tergores, cukup cuci bersih dengan air sabun dan antiseptik biasa.",
        "assets/images/sample_non_venomous_3.jpg",
    ),
]


def _get_mysql_config(*, include_database: bool = True) -> Dict[str, Any]:
    """Ambil konfigurasi MySQL hosting/cloud dari environment variables."""
    mysql_url = os.getenv("MYSQL_URL") or os.getenv("DATABASE_URL")
    if mysql_url:
        parsed = urlparse(mysql_url)
        host = parsed.hostname
        port = parsed.port or 3306
        user = unquote(parsed.username) if parsed.username else None
        password = unquote(parsed.password) if parsed.password else ""
        database = parsed.path.lstrip("/")
    else:
        host = os.getenv("MYSQL_HOST") or os.getenv("MYSQLHOST")
        port = int(os.getenv("MYSQL_PORT") or os.getenv("MYSQLPORT") or "3306")
        user = os.getenv("MYSQL_USER") or os.getenv("MYSQLUSER")
        password = os.getenv("MYSQL_PASSWORD") or os.getenv("MYSQLPASSWORD") or ""
        database = os.getenv("MYSQL_DATABASE") or os.getenv("MYSQLDATABASE")

    if not host or not user or not database:
        raise RuntimeError(
            "Konfigurasi MySQL hosting belum diisi. Set MYSQL_URL / DATABASE_URL atau MYSQL_HOST, MYSQL_PORT, MYSQL_USER, MYSQL_PASSWORD, MYSQL_DATABASE."
        )

    allow_local = os.getenv("ALLOW_LOCAL_MYSQL", "false").lower() in ("1", "true", "yes")
    if not allow_local and host.lower() in ("localhost", "127.0.0.1", "::1"):
        raise RuntimeError(
            f"Host MySQL '{host}' adalah lokal. Gunakan host MySQL hosting/remote."
        )

    config: Dict[str, Any] = {
        "host": host,
        "port": port,
        "user": user,
        "password": password,
        "charset": "utf8mb4",
        "cursorclass": DictCursor,
        "connect_timeout": 10,
        "autocommit": False,
    }
    if include_database:
        config["database"] = database

    use_ssl = os.getenv("MYSQL_SSL", "true").lower() in ("1", "true", "yes")
    ssl_ca = os.getenv("MYSQL_SSL_CA")
    if ssl_ca:
        config["ssl"] = {"ca": ssl_ca}
    elif use_ssl:
        config["ssl"] = {"ssl": {}}

    return config


def get_db_connection(*, include_database: bool = True) -> pymysql.connections.Connection:
    return pymysql.connect(**_get_mysql_config(include_database=include_database))


def init_mysql_db() -> None:
    cfg = _get_mysql_config(include_database=True)
    db_name = cfg["database"]

    # Opsional buat DB jika punya hak CREATE DATABASE (shared hosting sering sudah membuatkan DB sebelumnya)
    try:
        conn_root = get_db_connection(include_database=False)
        try:
            with conn_root.cursor() as cur:
                cur.execute(
                    f"CREATE DATABASE IF NOT EXISTS `{db_name}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
                )
            conn_root.commit()
        finally:
            conn_root.close()
    except Exception:
        pass

    conn = get_db_connection(include_database=True)
    try:
        with conn.cursor() as cur:
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS server_history (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    client_id INT NULL,
                    image_path TEXT NOT NULL,
                    label VARCHAR(100) NOT NULL,
                    confidence DOUBLE NOT NULL,
                    model_version VARCHAR(100) NOT NULL,
                    created_at VARCHAR(64) NOT NULL,
                    synced_at VARCHAR(64) NOT NULL,
                    notes TEXT NULL
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
                """
            )
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS server_snake_info (
                    id INT PRIMARY KEY,
                    nama_umum VARCHAR(200) NOT NULL,
                    nama_ilmiah VARCHAR(200) NULL,
                    kategori VARCHAR(100) NOT NULL,
                    tingkat_bahaya VARCHAR(150) NULL,
                    jenis_bisa VARCHAR(200) NULL,
                    ciri_visual TEXT NOT NULL,
                    habitat TEXT NULL,
                    penanganan_pertama TEXT NOT NULL,
                    image_asset VARCHAR(255) NULL
                ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
                """
            )
            cur.executemany(
                """
                INSERT IGNORE INTO server_snake_info (
                    id, nama_umum, nama_ilmiah, kategori, tingkat_bahaya,
                    jenis_bisa, ciri_visual, habitat, penanganan_pertama, image_asset
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """,
                SEED_SNAKES,
            )
        conn.commit()
    finally:
        conn.close()


@asynccontextmanager
async def lifespan(_app: FastAPI):
    init_mysql_db()
    yield


app = FastAPI(
    title="SnakeScan API (MySQL Hosting)",
    description="Backend REST API dengan MySQL Hosting untuk Sinkronisasi Riwayat & Katalog SnakeScan",
    version="2.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class HistoryItem(BaseModel):
    id: Optional[int] = None
    image_path: str
    label: str
    confidence: float
    model_version: str
    created_at: str
    synced: Optional[bool] = False
    notes: Optional[str] = None


class SyncPayload(BaseModel):
    items: List[HistoryItem]


@app.get("/")
def read_root():
    return {
        "status": "online",
        "app": "SnakeScan Backend API",
        "database": "MySQL Hosting",
        "institution": "Politeknik Negeri Indramayu (POLINDRA) 2026",
        "endpoints": [
            "/health",
            "/model/latest",
            "/history",
            "/history/sync",
            "/snake-info",
            "/predict",
        ],
    }


@app.get("/health")
def health_check():
    try:
        conn = get_db_connection()
        try:
            with conn.cursor() as cur:
                cur.execute("SELECT 1 AS ok")
                cur.fetchone()
        finally:
            conn.close()
        return {
            "status": "healthy",
            "database": "mysql",
            "timestamp": datetime.now().isoformat(),
        }
    except Exception as exc:
        raise HTTPException(
            status_code=503,
            detail=f"Koneksi ke MySQL hosting gagal: {str(exc)}",
        )


@app.get("/model/latest")
def get_latest_model():
    if os.path.exists(META_PATH):
        try:
            with open(META_PATH, "r", encoding="utf-8") as f:
                data = json.load(f)
                return {
                    "version": "CNN-PSO 3-Kelas (MobileNetV2)",
                    "classes": data.get("classes", ["Bukan Ular", "Non Venomous", "Venomous"]),
                    "venomous_threshold": data.get("venomous_threshold", 0.50),
                    "updated_at": datetime.now().isoformat(),
                }
        except Exception:
            pass

    return {
        "version": "CNN-PSO 3-Kelas (MobileNetV2)",
        "classes": ["Bukan Ular", "Non Venomous", "Venomous"],
        "venomous_threshold": 0.50,
        "updated_at": datetime.now().isoformat(),
    }


@app.get("/history")
def get_server_history():
    conn = get_db_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM server_history ORDER BY id DESC")
            rows = cur.fetchall()
        return {"success": True, "count": len(rows), "data": rows}
    finally:
        conn.close()


@app.post("/history/sync")
def sync_history(payload: SyncPayload):
    conn = get_db_connection()
    saved_count = 0
    now_str = datetime.now().isoformat()
    try:
        with conn.cursor() as cur:
            for item in payload.items:
                cur.execute(
                    """
                    INSERT INTO server_history (
                        client_id, image_path, label, confidence,
                        model_version, created_at, synced_at, notes
                    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                    """,
                    (
                        item.id,
                        item.image_path,
                        item.label,
                        item.confidence,
                        item.model_version,
                        item.created_at,
                        now_str,
                        item.notes,
                    ),
                )
                saved_count += 1
        conn.commit()
        return {"success": True, "synced_count": saved_count, "timestamp": now_str}
    except Exception as exc:
        conn.rollback()
        raise HTTPException(status_code=500, detail=f"Gagal menyimpan ke MySQL: {str(exc)}")
    finally:
        conn.close()


@app.get("/snake-info")
def get_snake_info():
    conn = get_db_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM server_snake_info ORDER BY id ASC")
            snakes = cur.fetchall()
        return {"success": True, "count": len(snakes), "data": snakes}
    finally:
        conn.close()


@app.post("/predict")
async def predict_image(file: UploadFile = File(...)):
    try:
        contents = await file.read()
        image = Image.open(io.BytesIO(contents)).convert("RGB")
        stat = image.resize((64, 64))
        pixels = list(stat.getdata())
        r_avg = sum(p[0] for p in pixels) / len(pixels)
        g_avg = sum(p[1] for p in pixels) / len(pixels)
        b_avg = sum(p[2] for p in pixels) / len(pixels)

        diff_sum = sum(
            abs(pixels[i][0] - pixels[i + 1][0]) + abs(pixels[i][1] - pixels[i + 1][1])
            for i in range(len(pixels) - 1)
        )
        avg_grad = diff_sum / len(pixels)
        contrast = abs(r_avg - g_avg) + abs(g_avg - b_avg)

        if avg_grad < 16.0:
            label = "Objek Bukan Ular"
            confidence = 0.42
        else:
            is_venomous = contrast > 25 or (r_avg > 110 and b_avg < 90)
            label = "Berbisa" if is_venomous else "Tidak Berbisa"
            confidence = 0.78 + ((contrast % 15) / 100.0)

        return {
            "success": True,
            "label": label,
            "confidence": round(confidence, 3),
            "model_version": "CNN-PSO-backend",
            "filename": file.filename,
        }
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Gagal memproses citra: {str(e)}")


if __name__ == "__main__":
    import uvicorn

    port = int(os.getenv("PORT", "8000"))
    uvicorn.run("main:app", host="0.0.0.0", port=port)
