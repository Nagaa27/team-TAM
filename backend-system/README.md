# backend-system

Middleware/bridge backend (Express.js) yang menghubungkan aplikasi **Flutter** dengan **Arduino UNO Q (`uno-q-gemini`)** untuk pemrosesan citra, pengambilan data sensor tanah/tanaman, dan penyusunan rekomendasi.

> **Mode Demo MVP:** Hasil bertanda `DEMO / SIMULATION` dan bukan diagnosis lapangan terverifikasi. MySQL tidak diperlukan pada mode demo (riwayat disimpan di memori server, maks 50 entri).

---

## Alur Real Case (Jika Diterapkan di Lapangan)

> **Catatan:** Diagram di bawah menggambarkan **skenario *real case* saat diterapkan penuh di lapangan** (sensor fisik STM32 + pembacaan sensor live dari UNO Q sudah aktif). Pada **Demo MVP saat ini**, `backend-system` belum membaca sensor tanah fisik secara langsung dan otomatis memakai nilai `soil_ph` / telemetri simulasi sebagai fallback jika endpoint sensor UNO Q belum tersedia.

```mermaid
sequenceDiagram
    actor Mandor as Mandor / User
    participant Flutter as Flutter App (HP)
    participant Bridge as backend-system (:3000)
    participant UnoQ as UNO Q Linux (:8081 / :18081)
    participant STM32 as UNO Q STM32 (Sensor Fisik)
    participant Gemini as Gemini / AI Service

    Mandor->>Flutter: 1. Tekan "Mulai Pemindaian" (pilih Blok & No. Pohon)
    par Pengambilan Data Bersamaan
        Flutter->>Flutter: 2a. Kamera ambil citra (RGB / NIR)
    and
        STM32->>UnoQ: 2b. Baca sensor tanah (pH), VOC, kelembaban & NDVI
    end

    Flutter->>Bridge: 3. POST /api/inspections/analyze (multipart: rgb_image + block_id + tree_number)
    Bridge->>Bridge: 4. Validasi & bersihkan citra -> image_analysis

    Bridge->>UnoQ: 5. GET /api/demo/sensors (ambil pembacaan pH & sensor live)
    UnoQ-->>Bridge: 6. Return sensor_telemetry (soil_ph, voc_ppm, ndvi_raw, dll.)

    Bridge->>UnoQ: 7. POST /api/analyze (gabungan payload + X-Device-Token)
    UnoQ->>STM32: 8. Bridge verifikasi / proses nilai sensor
    STM32-->>UnoQ: 9. processed_telemetry
    UnoQ->>Gemini: 10. Kirim prompt & data telemetri terproses
    Gemini-->>UnoQ: 11. JSON { summary, next_step }
    UnoQ-->>Bridge: 12. 200 OK (hasil analisis + disclaimer)

    Bridge->>Bridge: 13. Format rekomendasi terstruktur + gabungkan soil_ph & image_analysis
    Bridge-->>Flutter: 14. 200 OK (diagnosis, soil_ph, recommendation.actions)
    Flutter-->>Mandor: 15. Tampilkan status pohon, pH tanah, & daftar tindakan
```

### Peran Tiap Komponen
- **Flutter:** Mengambil citra sawit, mengirim request ke `backend-system`, dan menampilkan status pohon, nilai pH tanah, serta checklist rekomendasi.
- **`backend-system`:** Memvalidasi & membersihkan citra (`image_analysis`), mengambil/menyiapkan data sensor (`soil_ph`, `voc_ppm`, `ndvi_raw`), meneruskannya ke `uno-q-gemini`, lalu memformat rekomendasi. Jika UNO Q terputus, mengembalikan HTTP `503` (`UNO_Q_UNAVAILABLE`).
- **Arduino UNO Q (`uno-q-gemini`):** Membaca sensor via STM32 dan menjalankan inferensi/ringkasan Gemini.

---

## Setup

1. Masuk ke folder project:
   ```bash
   cd backend-system
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Buat/sesuaikan file `.env`:
   ```dotenv
   PORT=3000
   UNO_Q_BASE_URL=http://127.0.0.1:8081
   UNO_Q_DEVICE_TOKEN=demo-device-token
   UNO_Q_TIMEOUT_MS=15000
   ```
   > Jika terhubung ke UNO Q lewat USB ADB (`adb forward tcp:18081 tcp:8081`), ubah `UNO_Q_BASE_URL` menjadi `http://127.0.0.1:18081` dan samakan `UNO_Q_DEVICE_TOKEN` dengan `DEVICE_API_TOKEN` di UNO Q.

---

## Menjalankan Server

- Mode development (auto-reload):
  ```bash
  npm run dev
  ```
- Mode normal:
  ```bash
  npm start
  ```

Server aktif di `http://127.0.0.1:3000`.

---

## Endpoint Utama

| Method | Endpoint | Keterangan |
|---|---|---|
| `GET` | `/api/health` | Cek status `backend-system` & konektivitas `uno-q-gemini` |
| `POST` | `/api/inspections/analyze` | Upload citra (`multipart/form-data` atau JSON base64) + metadata pohon, mengembalikan diagnosis simulasi, sensor, & rekomendasi |
| `GET` | `/api/inspections/history` | Riwayat 50 inspeksi demo terakhir (in-memory) |

## Dokumentasi Terkait

- Panduan integrasi Flutter: [FLUTTER_INTEGRATION.md](./FLUTTER_INTEGRATION.md)
- Laporan uji & audit payload: [AUDIT_TEST_REPORT.md](./AUDIT_TEST_REPORT.md)
