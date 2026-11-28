# Dokumentasi Uji & Audit API `backend-system`

**Tanggal Audit:** 2026-11-28  
**Komponen:** `backend-system` (Bridge API untuk Flutter/Frontend ↔ `uno-q-gemini`)  
**Mode Sistem:** `DEMO / SIMULATION` (bukan diagnosis lapangan produksi)

---

## 1. Arsitektur & Alur Data

```text
Flutter / Frontend
   │  POST /api/inspections/analyze (multipart/form-data atau JSON)
   ▼
backend-system (:3000)
   ├── 1. Validasi & pembersihan citra (JPEG/PNG/WebP <= 10MB -> image_analysis)
   ├── 2. Siapkan sensor_telemetry (override / fallback soil_ph + voc_ppm + ndvi_raw)
   ├── 3. Filter telemetry -> { voc_ppm, ndvi_raw } + header X-Device-Token
   ▼
uno-q-gemini (:8081 / :18081)
   │  POST /api/analyze -> STM32 Bridge -> Gemini JSON -> { summary, next_step }
   ▼
backend-system (:3000)
   │  Gabungkan hasil Gemini + soil_ph + image_analysis + recommendation.actions
   │  Simpan ke ring buffer in-memory (maks 50 entri)
   ▼
Flutter / Frontend (JSON 200 OK dengan label DEMO & disclaimer)
```

---

## 2. Konfigurasi Lingkungan (`.env`)

| Variabel | Default / Contoh | Keterangan |
|---|---|---|
| `PORT` | `3000` | Port HTTP `backend-system` |
| `UNO_Q_BASE_URL` | `http://127.0.0.1:8081` | URL `uno-q-gemini` (`18081` jika via `adb forward`) |
| `UNO_Q_DEVICE_TOKEN` | `<token>` | Dikirim sebagai header `X-Device-Token` ke `uno-q-gemini` |
| `UNO_Q_TIMEOUT_MS` | `15000` | Timeout koneksi ke UNO Q + Gemini |

> **Catatan Database:** MySQL tidak diperlukan pada Demo MVP. Riwayat disimpan di memori (`inspectionHistory`, maks 50 item) pada `src/controllers/inspectionController.js`.

---

## 3. Spesifikasi Endpoint & Request/Response Aktual

### A. `GET /api/health`
Memeriksa status `backend-system` dan konektivitas ke `uno-q-gemini`.

**Response (`200 OK`):**
```json
{
  "status": "ok",
  "mode": "DEMO",
  "service": "backend-system-bridge",
  "uno_q_status": "ok",
  "uno_q": {
    "reachable": true,
    "status_code": 200,
    "data": {
      "status": "ok",
      "mode": "DEMO"
    }
  }
}
```

---

### B. `POST /api/inspections/analyze`

#### Parameter Input
Mendukung **`multipart/form-data`** (utama) dan **`application/json`**.

| Field | Tipe | Wajib | Keterangan |
|---|---|---|---|
| `block_id` | `string` | Ya | ID blok kebun (maks 100 karakter), mis. `"BLK-A01"` |
| `tree_number` | `integer >= 1` | Ya | Nomor pohon (bilangan bulat positif) |
| `scenario` | `string` | Tidak (default `HEALTHY`) | `HEALTHY`, `GANODERMA_RISK`, `LEAF_SPOT`, `NUTRIENT_DEFICIENCY`, `SENSOR_FAULT` |
| `request_id` | `string` | Tidak | Auto-generate `req-<uuid>` jika kosong |
| `device_id` | `string` | Tidak | Default `"UNOQ-DEMO-01"` |
| `rgb_image` | `file` (multipart) | Tidak | File JPEG/PNG/WebP, maks 10MB |
| `nir_image` | `file` (multipart) | Tidak | File JPEG/PNG/WebP, maks 10MB |
| `image_base64_rgb` | `string` (JSON) | Tidak | Alternatif base64 / data URI jika memakai `application/json` |
| `image_base64_nir` | `string` (JSON) | Tidak | Alternatif base64 / data URI untuk citra NIR |
| `sensor_telemetry` | `object` / JSON string | Tidak | Override manual; jika kosong memakai data simulasi (termasuk `soil_ph`) |

#### Ringkasan Perbandingan Versi Sehat vs Tidak Sehat (Dummy Citra + Dummy Sensor)

| Kategori | Skenario | Dummy Sensor (`soil_ph`, `ndvi_raw`, `voc_ppm`) | Prioritas Rekomendasi | Status Diagnosis |
|---|---|---|---|---|
| **Sehat** | `HEALTHY` | `pH 6.2`, `NDVI 0.84`, `VOC 120.5 ppm` | `LOW` | Normal (simulasi sehat) |
| **Tidak Sehat** | `GANODERMA_RISK` | `pH 5.1`, `NDVI 0.48`, `VOC 745.2 ppm` | `HIGH` | Risiko Ganoderma (simulasi) |
| **Tidak Sehat** | `LEAF_SPOT` | `pH 5.8`, `NDVI 0.51`, `VOC 165 ppm` | `HIGH` | Risiko Bercak Daun (simulasi) |
| **Tidak Sehat** | `NUTRIENT_DEFICIENCY` | `pH 4.6`, `NDVI 0.61`, `VOC 140 ppm` | `MEDIUM` | Defisiensi Hara (simulasi) |
| **Gangguan Sensor** | `SENSOR_FAULT` | `pH null`, `NDVI 0`, `VOC 99999 ppm` | `HARDWARE_CHECK` | `diagnosis: null` (bukan penyakit) |

#### Contoh 0: Versi Sehat (`multipart/form-data`) — Skenario `HEALTHY` (`200 OK`)

**Request (`curl`):**
```bash
curl -X POST http://127.0.0.1:3000/api/inspections/analyze \
  -F "request_id=audit-healthy" \
  -F "device_id=UNOQ-DEMO-01" \
  -F "block_id=BLK-A01" \
  -F "tree_number=10" \
  -F "scenario=HEALTHY" \
  -F "rgb_image=@healthy.png"
```

**Response (`200 OK`):**
```json
{
  "status": "success",
  "mode": "DEMO",
  "simulation": true,
  "request_id": "audit-healthy",
  "processed_by": "BACKEND-BRIDGE -> UNO-Q-GEMINI",
  "scenario": "HEALTHY",
  "diagnosis": {
    "scenario": "HEALTHY",
    "summary": "Ringkasan simulasi Gemini (HEALTHY)"
  },
  "sensor_telemetry": {
    "soil_ph": 6.2,
    "ndvi_raw": 0.84,
    "pri_raw": 0.08,
    "voc_ppm": 120.5,
    "stem_impedance_kohm": 45.1,
    "stem_moisture_pct": 70,
    "ambient_temp_c": 30.8,
    "ambient_humidity_rh": 79,
    "source": "demo_fallback"
  },
  "processed_telemetry": {
    "voc_ppm": 120.5,
    "ndvi_raw": 0.84
  },
  "image_analysis": {
    "has_image": true,
    "rgb": {
      "filename": "healthy.png",
      "mime_type": "image/png",
      "size_bytes": 68,
      "width": 1,
      "height": 1,
      "sha256_short": "431ced6916a2",
      "status": "CLEANED_DUMMY_READY"
    },
    "nir": null,
    "processing_ms": 1
  },
  "recommendation": {
    "priority": "LOW",
    "summary": "Ringkasan simulasi Gemini (HEALTHY)",
    "next_step": "Lakukan pemeriksaan visual oleh agronomis (simulasi).",
    "actions": [
      "Lakukan pemeriksaan visual oleh agronomis (simulasi).",
      "Lanjutkan pemantauan rutin sesuai jadwal blok (simulasi)",
      "Pertahankan pemupukan berimbang dan sanitasi piringan pohon"
    ],
    "agronomic_explanation": "Simulasi menunjukkan pH tanah, indeks NDVI, dan emisi VOC berada dalam rentang normal tanpa anomali visual pada citra."
  },
  "disclaimer": "SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN.",
  "context": {
    "device_id": "UNOQ-DEMO-01",
    "block_id": "BLK-A01",
    "tree_number": 10
  },
  "bridge_latency_ms": 12
}
```

#### Contoh 1: Versi Tidak Sehat (`multipart/form-data`) — Skenario `GANODERMA_RISK` (`200 OK`)

**Request (`curl`):**
```bash
curl -X POST http://127.0.0.1:3000/api/inspections/analyze \
  -F "request_id=audit-001" \
  -F "device_id=UNOQ-DEMO-01" \
  -F "block_id=BLK-A01" \
  -F "tree_number=42" \
  -F "scenario=GANODERMA_RISK" \
  -F "rgb_image=@palm.png"
```

**Response (`200 OK`):**
```json
{
  "status": "success",
  "mode": "DEMO",
  "simulation": true,
  "request_id": "audit-001",
  "processed_by": "BACKEND-BRIDGE -> UNO-Q-GEMINI",
  "scenario": "GANODERMA_RISK",
  "diagnosis": {
    "scenario": "GANODERMA_RISK",
    "summary": "Ringkasan simulasi Gemini (GANODERMA_RISK)"
  },
  "sensor_telemetry": {
    "soil_ph": 5.1,
    "ndvi_raw": 0.48,
    "pri_raw": 0.03,
    "voc_ppm": 745.2,
    "stem_impedance_kohm": 12.4,
    "stem_moisture_pct": 42.5,
    "ambient_temp_c": 31.2,
    "ambient_humidity_rh": 84,
    "source": "demo_fallback"
  },
  "processed_telemetry": {
    "voc_ppm": 745.2,
    "ndvi_raw": 0.48
  },
  "image_analysis": {
    "has_image": true,
    "rgb": {
      "filename": "palm.png",
      "mime_type": "image/png",
      "size_bytes": 68,
      "width": 1,
      "height": 1,
      "sha256_short": "431ced6916a2",
      "status": "CLEANED_DUMMY_READY"
    },
    "nir": null,
    "processing_ms": 0
  },
  "recommendation": {
    "priority": "HIGH",
    "summary": "Ringkasan simulasi Gemini (GANODERMA_RISK)",
    "next_step": "Lakukan pemeriksaan visual oleh agronomis (simulasi).",
    "actions": [
      "Lakukan pemeriksaan visual oleh agronomis (simulasi).",
      "Tandai pohon dengan pita karantina untuk inspeksi visual agronomis (simulasi)",
      "Simulasikan evaluasi parit isolasi di sekitar zona perakaran",
      "Jadwalkan verifikasi lanjutan dan aplikasi Trichoderma harzianum (simulasi)"
    ],
    "agronomic_explanation": "Simulasi menggabungkan pembacaan VOC tinggi, penurunan NDVI/kelembaban batang, serta pH tanah cenderung masam yang mengindikasikan stres pangkal batang."
  },
  "disclaimer": "SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN.",
  "context": {
    "device_id": "UNOQ-DEMO-01",
    "block_id": "BLK-A01",
    "tree_number": 42
  },
  "bridge_latency_ms": 10
}
```

#### Contoh 2: `multipart/form-data` — Skenario `SENSOR_FAULT` (`200 OK`)
Sesuai aturan PRD D-05, `SENSOR_FAULT` **tidak** menghasilkan diagnosis penyakit (`diagnosis: null`) dan `soil_ph: null`.

**Response (`200 OK`):**
```json
{
  "status": "success",
  "mode": "DEMO",
  "simulation": true,
  "request_id": "audit-002",
  "processed_by": "BACKEND-BRIDGE -> UNO-Q-GEMINI",
  "scenario": "SENSOR_FAULT",
  "diagnosis": null,
  "sensor_telemetry": {
    "soil_ph": null,
    "ndvi_raw": 0,
    "pri_raw": 0,
    "voc_ppm": 99999,
    "stem_impedance_kohm": 0,
    "stem_moisture_pct": 0,
    "ambient_temp_c": 0,
    "ambient_humidity_rh": 0,
    "source": "demo_fallback"
  },
  "processed_telemetry": {
    "voc_ppm": 99999,
    "ndvi_raw": 0
  },
  "image_analysis": {
    "has_image": true,
    "rgb": {
      "filename": "palm.png",
      "mime_type": "image/png",
      "size_bytes": 68,
      "width": 1,
      "height": 1,
      "sha256_short": "431ced6916a2",
      "status": "CLEANED_DUMMY_READY"
    },
    "nir": null,
    "processing_ms": 0
  },
  "recommendation": {
    "priority": "HARDWARE_CHECK",
    "summary": "Ringkasan simulasi Gemini (SENSOR_FAULT)",
    "next_step": "Lakukan pemeriksaan visual oleh agronomis (simulasi).",
    "actions": [
      "Lakukan pemeriksaan visual oleh agronomis (simulasi).",
      "Periksa koneksi probe impedansi dan sensor pH pada perangkat UNO Q",
      "Lakukan kalibrasi ulang titik nol VOC dan white-balance kamera",
      "Ulangi pemindaian setelah status perangkat kembali normal"
    ],
    "agronomic_explanation": "Data telemetri berada di luar batas wajar atau terputus sehingga hasil tidak dapat diinterpretasikan sebagai kondisi penyakit."
  },
  "disclaimer": "SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN.",
  "context": {
    "device_id": "UNOQ-DEMO-01",
    "block_id": "BLK-A01",
    "tree_number": 43
  },
  "bridge_latency_ms": 8
}
```

#### Contoh 3: `application/json` + Base64 — Skenario `HEALTHY` (`200 OK`)

**Request Body:**
```json
{
  "request_id": "audit-003",
  "block_id": "BLK-B02",
  "tree_number": 7,
  "scenario": "HEALTHY",
  "image_base64_rgb": "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
}
```

**Response (`200 OK`):**
Mengembalikan `diagnosis.scenario: "HEALTHY"`, `sensor_telemetry.soil_ph: 6.2`, `recommendation.priority: "LOW"`, dan `image_analysis.rgb.width: 1`.

---

### C. `GET /api/inspections/history`
Mengembalikan daftar riwayat inspeksi demo terbaru (maksimal 50 entri di memori).

**Response (`200 OK`):**
```json
{
  "status": "success",
  "mode": "DEMO",
  "count": 3,
  "items": [
    {
      "status": "success",
      "mode": "DEMO",
      "request_id": "audit-003",
      "scenario": "HEALTHY",
      "recorded_at": "2026-11-28T06:50:32.237Z"
    }
  ]
}
```

---

### D. Pengujian Error Handling (Audit Ketahanan)

| Kondisi Uji | HTTP Status | Response Body Aktual |
|---|---|---|
| `tree_number: 0` (bukan integer positif) | `400` | `{"status":"error","mode":"DEMO","error_code":"INVALID_TREE_NUMBER","message":"tree_number must be a positive integer"}` |
| File gambar bukan JPEG/PNG/WebP | `400` | `{"status":"error","mode":"DEMO","error_code":"UNSUPPORTED_IMAGE_TYPE","message":"..."}` |
| Route tidak terdaftar (`GET /api/tidak-ada`) | `404` | `{"status":false,"message":"Endpoint Not Found"}` |
| `uno-q-gemini` mati / tidak terjangkau | `503` | `{"status":"error","mode":"DEMO","error_code":"UNO_Q_UNAVAILABLE","message":"UNO Q Gemini bridge unreachable (fetch failed)"}` |
| Token `X-Device-Token` salah (diteruskan dari UNO Q) | `401` | `{"status":"error","mode":"DEMO","error_code":"UNAUTHORIZED","message":"UNO Q Gemini returned 401: UNAUTHORIZED"}` |

---

## 4. Rekapitulasi Hasil Pengujian

| No | Kasus Uji | Target | Hasil |
|---|---|---|---|
| 1 | Unit test Python `uno-q-gemini` (`python3 -m unittest discover -s ./uno-q-gemini/python -p 'test_*.py' -v`) | `uno-q-gemini` | **5/5 PASS** |
| 2 | `GET /api/health` | `backend-system` ↔ `uno-q-gemini` | **PASS (200 OK)** |
| 3 | `POST /api/inspections/analyze` (`multipart/form-data`, `rgb_image` + `nir_image`, 5 skenario) | `backend-system` ↔ `uno-q-gemini` | **PASS (5/5 200 OK)** |
| 4 | `POST /api/inspections/analyze` (`application/json` + `image_base64_rgb`) | `backend-system` ↔ `uno-q-gemini` | **PASS (200 OK)** |
| 5 | `GET /api/inspections/history` | `backend-system` | **PASS (200 OK)** |
| 6 | Validasi input (`tree_number=0`, invalid MIME, invalid scenario) | `backend-system` | **PASS (400)** |
| 7 | Route tidak ditemukan | `backend-system` | **PASS (404)** |
| 8 | Simulasi UNO Q mati / terputus | `backend-system` | **PASS (503 UNO_Q_UNAVAILABLE)** |
