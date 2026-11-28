# PRODUCT REQUIREMENTS DOCUMENT (PRD)
# FRONTEND — Sistem Deteksi Dini Penyakit Tanaman Kelapa Sawit Berbasis IoT & AI Multi-Modal

**Versi:** 1.0  
**Tanggal:** 28 November 2026  
**Status:** Spesifikasi MVP Demo  
**Platform:** Flutter — Android  
**Target:** Prototype Presentasi  
**Dokumen terkait:** PRD Sistem Deteksi Dini Penyakit Tanaman Kelapa Sawit Berbasis IoT & AI Multi-Modal

---

## 1. Ringkasan Produk

### 1.1 Deskripsi

Frontend merupakan aplikasi mobile berbasis Flutter yang digunakan untuk menjalankan demonstrasi sistem deteksi dini penyakit tanaman kelapa sawit.

Aplikasi memungkinkan pengguna memilih blok dan nomor pohon, memilih skenario simulasi, mengirim payload JSON ke perangkat Arduino UNO Q, menerima respons pemrosesan, serta menampilkan hasil simulasi dalam bentuk informasi risiko, confidence score, severity level, bukti simulasi, dan rekomendasi tindakan.

Aplikasi juga menyediakan penyimpanan riwayat inspeksi secara lokal sehingga hasil demo tetap dapat diakses meskipun aplikasi ditutup atau perangkat tidak memiliki koneksi internet.

### 1.2 Tujuan Frontend

1. Menyediakan antarmuka inspeksi tanaman yang mudah digunakan dan intuitif.
2. Menghubungkan aplikasi Flutter dengan Arduino UNO Q melalui Wi-Fi LAN atau hotspot.
3. Memungkinkan pengguna memilih dan menjalankan lima skenario demo.
4. Menampilkan hasil simulasi berdasarkan respons JSON dari UNO Q.
5. Menyimpan riwayat simulasi menggunakan SQLite.
6. Menampilkan status perangkat dan koneksi secara transparan.
7. Memastikan semua hasil selalu ditandai sebagai `DEMO / SIMULATION`.

### 1.3 Prinsip Utama

- **Demo First:** aplikasi difokuskan untuk presentasi, bukan penggunaan operasional perkebunan.
- **Offline Capable:** aplikasi dapat berjalan tanpa koneksi internet.
- **Device Communication:** jalur utama komunikasi adalah Wi-Fi LAN/hotspot UNO Q.
- **Transparent Simulation:** hasil simulasi tidak boleh ditampilkan seolah-olah merupakan diagnosis aktual.
- **Deterministic Result:** setiap skenario menghasilkan respons yang konsisten.
- **Local Persistence:** riwayat tetap tersimpan setelah aplikasi ditutup dan dibuka kembali.

---

## 2. Target Pengguna

| Pengguna | Kebutuhan |
|---|---|
| Presenter / Operator | Menjalankan simulasi dan menunjukkan proses komunikasi aplikasi dengan UNO Q. |
| Mandor Kebun (simulasi) | Memilih blok, pohon, dan menjalankan inspeksi. |
| Agronomis (simulasi) | Meninjau hasil, bukti simulasi, severity, dan rekomendasi. |
| Pengunjung / Penilai | Memahami hasil demonstrasi melalui informasi visual yang mudah dibaca. |

**Catatan:** MVP Demo tidak membutuhkan autentikasi, registrasi akun, maupun sistem role-based access control.

---

## 3. Ruang Lingkup Frontend

### 3.1 Fitur yang Wajib Dibangun (P0)

| ID | Fitur | Deskripsi | Prioritas |
|---|---|---|---|
| FE-01 | Dashboard | Menampilkan ringkasan aplikasi, status perangkat, dan akses menu utama. | P0 |
| FE-02 | Device Connection | Menghubungkan aplikasi ke UNO Q melalui Wi-Fi LAN/hotspot. | P0 |
| FE-03 | Scenario Selection | Memilih salah satu dari lima skenario simulasi. | P0 |
| FE-04 | Inspection Form | Memasukkan informasi blok dan nomor pohon. | P0 |
| FE-05 | Payload Preview | Menampilkan ringkasan data JSON yang akan dikirim. | P0 |
| FE-06 | Inspection Processing | Mengirim request dan menampilkan status pemrosesan. | P0 |
| FE-07 | Simulation Result | Menampilkan hasil simulasi berdasarkan respons perangkat. | P0 |
| FE-08 | Sensor Fault Handling | Menampilkan kondisi sensor bermasalah tanpa menyatakan adanya penyakit. | P0 |
| FE-09 | Local Inspection History | Menyimpan dan menampilkan riwayat simulasi menggunakan SQLite. | P0 |
| FE-10 | Connection Failure Handling | Menampilkan informasi apabila UNO Q tidak dapat dihubungi. | P0 |
| FE-11 | Local Simulation Fallback | Menjalankan skenario lokal melalui pilihan eksplisit pengguna saat UNO Q tidak tersedia. | P0 |
| FE-12 | Demo Disclaimer | Menampilkan label dan disclaimer simulasi pada seluruh hasil. | P0 |

### 3.2 Fitur Tambahan (P1) — Berdasarkan Analisis Kebutuhan Petani & Mandor Lapangan

| ID | Fitur | Deskripsi | Penyimpanan & Integrasi | Prioritas |
|---|---|---|---|---|
| FE-13 | Block Health Summary & Census Progress | Menampilkan statistik kesehatan per blok (jumlah pohon sehat, terindikasi risiko, sensor fault) dan target progres sensus ancak tanpa perlu render peta. | **Local (SQLite Query)** dari hasil `POST /api/demo/analyze` | P1 |
| FE-14 | Agronomist Review & Action Checklist | Menampilkan daftar periksa (checklist) tindakan lapangan (misal: beri pita kuning, jadwal parit isolasi) dan catatan mandor atas rekomendasi UNO Q. | **Local (SQLite)** | P1 |
| FE-15 | Inspection Detail & Tree Timeline | Menampilkan detail lengkap riwayat dan tren komparasi kondisi 1 pohon dari waktu ke waktu berdasarkan `block_id` & `tree_number`. | **Local (SQLite)** | P1 |
| FE-16 | Payload Debug & Interactive Telemetry Sliders | Menampilkan preview request/response JSON serta slider penyesuaian nilai sensor (`sensor_telemetry`) untuk simulasi kondisi lapangan sebelum dikirim ke UNO Q. | **In-Memory & Remote (`POST /api/demo/analyze`)** | P1 |
| FE-17 | Quick Next-Tree Mode (Ancak Rapid Census) | Tombol "Inspeksi Pohon Berikutnya" yang otomatis menaikkan `tree_number` (+1) dan mempertahankan `block_id` untuk mempercepat sensus berurutan di lapangan. | **Local (SharedPreferences / SQLite)** | P1 |
| FE-18 | Offline Export Report (CSV / Ringkasan Teks) | Mengekspor riwayat inspeksi blok ke format CSV atau teks ringkas agar mandor/petani dapat membagikan laporan ke asisten kebun via WhatsApp saat mendapat sinyal. | **Local File System / Share Sheet** | P1 |

### 3.3 Di Luar Ruang Lingkup MVP

Fitur berikut tidak boleh dianggap sebagai kewajiban implementasi frontend MVP:

- Real-time diagnosis penyakit menggunakan model TensorFlow.
- Pengambilan data sensor multispektral secara nyata.
- Pengambilan gambar RGB dan NIR melalui kamera UNO Q.
- GPS pohon dengan koordinat aktual.
- Peta GIS interaktif dan heatmap penyebaran penyakit.
- Sinkronisasi cloud dan batch synchronization.
- Manajemen akun dan autentikasi multi-role.
- Pembuatan surat perintah kerja karantina aktual.
- Kontrol relay atau tindakan otomatis perangkat keras.
- Analisis akurasi model AI dan prediksi penyakit lapangan.

---

## 4. Struktur Navigasi Aplikasi

### 4.1 Navigasi Utama

Aplikasi menggunakan navigasi sederhana agar mudah digunakan selama presentasi.

Menu utama:

1. Dashboard
2. Inspeksi Demo
3. Riwayat
4. Pengaturan Perangkat

### 4.2 Alur Navigasi

Dashboard → Koneksi Perangkat → Inspeksi Demo → Pemilihan Skenario → Form Inspeksi → Preview Payload → Pemrosesan → Hasil Simulasi → Riwayat.

Apabila perangkat tidak tersedia:

Dashboard → Koneksi Perangkat → Status Gagal Terhubung → Pilihan Simulasi Lokal → Pemilihan Skenario → Hasil Simulasi Lokal.

Simulasi lokal wajib menggunakan indikator berbeda dari hasil yang diproses oleh UNO Q.

---

## 5. Spesifikasi Halaman Frontend

### 5.1 FE-01 — Dashboard

**Tujuan:** Menjadi halaman utama aplikasi dan pusat akses fitur.

Informasi yang ditampilkan:

- Nama sistem.
- Deskripsi singkat sistem.
- Label `DEMO VERSION`.
- Status koneksi UNO Q.
- Informasi perangkat yang terhubung.
- Jumlah riwayat simulasi.
- Ringkasan hasil simulasi terakhir.
- Tombol Mulai Inspeksi.
- Tombol Riwayat.
- Tombol Pengaturan Perangkat.

Elemen UI:

| Komponen | Perilaku |
|---|---|
| Device Status Card | Menunjukkan Connected, Disconnected, atau Connection Error. |
| Start Inspection | Membuka halaman pemilihan skenario. |
| History Summary | Menampilkan jumlah riwayat yang tersimpan. |
| Recent Result | Menampilkan hasil simulasi terakhir jika tersedia. |
| Device Settings | Membuka konfigurasi koneksi UNO Q. |

**Acceptance Criteria:**

- Dashboard dapat dibuka tanpa koneksi internet.
- Status perangkat ditampilkan berdasarkan status koneksi aktual aplikasi.
- Dashboard tidak menampilkan status Connected sebelum koneksi benar-benar berhasil.
- Semua hasil yang ditampilkan tetap memiliki penanda DEMO.

### 5.2 FE-02 — Device Connection

**Tujuan:** Mengatur koneksi antara Flutter dan Arduino UNO Q.

Metode koneksi:

1. Wi-Fi hotspot UNO Q sebagai jalur utama.
2. Wi-Fi LAN sebagai alternatif.
3. USB-C/serial bridge sebagai alternatif lanjutan apabila implementasi bridge tersedia.

BLE bukan metode utama untuk mengirim payload inspeksi.

Informasi yang ditampilkan:

- Status koneksi.
- Nama jaringan Wi-Fi yang digunakan, apabila tersedia dari sistem operasi.
- IP address perangkat UNO Q.
- Port layanan.
- Base URL API.
- Tombol Test Connection.
- Tombol Connect / Disconnect.

Konfigurasi endpoint tidak boleh mengasumsikan IP address atau port tertentu sebelum ditentukan dalam implementasi bridge UNO Q. Pengguna harus dapat mengatur alamat perangkat melalui halaman pengaturan.

**Status koneksi:**

| Status | Keterangan |
|---|---|
| DISCONNECTED | Belum terhubung dengan UNO Q. |
| CONNECTING | Aplikasi sedang mencoba menghubungkan perangkat. |
| CONNECTED | Koneksi berhasil diuji. |
| CONNECTION_ERROR | Terjadi kesalahan koneksi. |

**Acceptance Criteria:**

- Pengguna dapat mengatur alamat IP dan port UNO Q.
- Aplikasi dapat menguji koneksi ke perangkat.
- Status koneksi diperbarui berdasarkan hasil pengujian.
- Kegagalan koneksi ditampilkan sebagai pesan yang jelas.
- Aplikasi tidak boleh menganggap internet tersedia sebagai syarat koneksi ke UNO Q.
- Aplikasi tidak boleh menganggap perangkat terhubung hanya karena ponsel tersambung ke jaringan Wi-Fi.

### 5.3 FE-03 — Scenario Selection

**Tujuan:** Memberikan pilihan skenario simulasi yang akan dijalankan.

Lima skenario wajib:

| Kode | Nama Skenario | Hasil UI | Severity | Confidence |
|---|---|---|---:|---:|
| HEALTHY | Healthy Plant | Sehat — Simulasi | 0 | 95% |
| GANODERMA_RISK | Ganoderma Risk | Risiko Ganoderma — Simulasi | 2 | 91% |
| LEAF_SPOT | Leaf Spot | Risiko Bercak Daun — Simulasi | 2 | 89% |
| NUTRIENT_DEFICIENCY | Nutrient Deficiency | Defisiensi Hara — Simulasi | 1 | 87% |
| SENSOR_FAULT | Sensor Fault | Sensor Perlu Diperiksa | Unknown | Tidak ditampilkan |

Setiap skenario ditampilkan dalam bentuk card dengan:

- Nama skenario.
- Deskripsi singkat.
- Ilustrasi atau icon.
- Indikator status.
- Tombol pilih.

**Aturan khusus SENSOR_FAULT:**

- Tidak menampilkan nama penyakit.
- Tidak menampilkan confidence score.
- Tidak menampilkan severity level numerik.
- Menampilkan informasi bahwa sensor memerlukan pemeriksaan.
- Tidak boleh ditafsirkan sebagai pohon terinfeksi.

**Acceptance Criteria:**

- Kelima skenario dapat dipilih.
- Hanya satu skenario aktif dalam satu sesi inspeksi.
- Skenario yang dipilih terlihat jelas.
- Setiap skenario menggunakan data simulasi yang sudah ditentukan.

### 5.4 FE-04 — Inspection Form

**Tujuan:** Mengumpulkan identitas objek inspeksi sebelum payload dikirim.

Field:

| Field | Tipe | Wajib | Contoh |
|---|---|---|---|
| Device ID | String | Ya | UNOQ-DEMO-001 |
| Block ID | String | Ya | BLK-DEMO-001 |
| Tree Number | Integer | Ya | 142 |
| Scenario | Enum | Ya | GANODERMA_RISK |
| Simulation | Boolean | Ya | true |

Aturan validasi:

- Device ID tidak boleh kosong.
- Block ID tidak boleh kosong.
- Tree Number harus berupa angka positif.
- Scenario harus salah satu dari lima skenario yang didukung.
- Simulation harus bernilai `true`.

**Acceptance Criteria:**

- Pengguna dapat mengisi identitas pohon.
- Form memiliki validasi input.
- Data yang telah diisi dapat diperiksa sebelum dikirim.
- Pengguna dapat kembali untuk mengubah pilihan skenario.

### 5.5 FE-05 — Payload Preview

**Tujuan:** Memberikan transparansi mengenai data yang akan dikirim ke UNO Q.

Aplikasi menampilkan preview payload JSON sebelum pengguna mengirimkan inspeksi.

Contoh:

```json
{
  "request_id": "UUID-GENERATED-BY-APP",
  "device_id": "UNOQ-DEMO-001",
  "block_id": "BLK-DEMO-001",
  "tree_number": 142,
  "scenario": "GANODERMA_RISK",
  "simulation": true,
  "sensor_telemetry": {
    "ndvi_raw": 0.48,
    "pri_raw": 0.03,
    "voc_ppm": 745.2,
    "stem_impedance_kohm": 12.4,
    "stem_moisture_pct": 68.5,
    "ambient_temp_c": 31.2,
    "ambient_humidity_rh": 84.0
  }
}
```

Nilai telemetry pada contoh merupakan data simulasi, bukan pembacaan sensor aktual.

**Acceptance Criteria:**

- Payload dapat ditampilkan sebelum dikirim.
- Payload menggunakan format JSON valid.
- Request ID dibuat unik untuk setiap inspeksi baru.
- Nilai telemetry diambil dari konfigurasi skenario simulasi.
- Pengguna dapat membatalkan pengiriman.

### 5.6 FE-06 — Inspection Processing

**Tujuan:** Menampilkan proses pengiriman dan pemrosesan data.

Alur:

1. Pengguna menekan tombol Analisis Simulasi.
2. Frontend memvalidasi payload.
3. Frontend mengirim request ke UNO Q.
4. Frontend menerima response.
5. Frontend menyimpan hasil ke SQLite.
6. Frontend menampilkan halaman hasil.

Status UI:

| Status | Tampilan |
|---|---|
| VALIDATING | Memvalidasi data inspeksi. |
| SENDING | Mengirim payload ke perangkat. |
| PROCESSING | Perangkat sedang memproses skenario. |
| SUCCESS | Pemrosesan berhasil. |
| FAILED | Pemrosesan gagal. |
| FALLBACK_LOCAL | Hasil diproses melalui simulasi lokal. |

Ketentuan:

- Tidak boleh menggunakan artificial delay untuk membuat proses terlihat sedang berjalan.
- Animasi loading hanya mengikuti proses yang benar-benar berlangsung.
- Tombol analisis dinonaktifkan selama request aktif untuk mencegah pengiriman berulang.
- Request yang gagal dapat dicoba kembali.
- Retry atas request yang sama menggunakan request ID yang sama.

**Acceptance Criteria:**

- Aplikasi dapat mengirim request JSON ke UNO Q.
- UI menampilkan status proses.
- Request tidak dikirim berulang akibat double tap.
- Tidak ada artificial delay.
- Waktu komunikasi demo ditargetkan kurang dari 2 detik pada koneksi LAN/hotspot yang normal.

### 5.7 FE-07 — Simulation Result

**Tujuan:** Menampilkan informasi hasil simulasi yang diterima dari UNO Q.

Komponen hasil:

1. Label `DEMO / SIMULATION`.
2. Status hasil.
3. Nama skenario.
4. Nama penyakit atau kategori risiko simulasi.
5. Confidence score.
6. Severity level.
7. Evidence.
8. Recommended action.
9. Device ID.
10. Block ID.
11. Tree Number.
12. Processing latency.
13. Processed by.
14. Disclaimer.

Contoh informasi:

**Risiko Ganoderma — Simulasi**

- Confidence: 91%.
- Severity: Level 2 — Moderate.
- Processing: 350 ms.
- Processed by: UNO Q Demo Processor.
- Evidence: Nilai telemetry simulasi menunjukkan pola yang telah ditentukan untuk skenario Ganoderma.
- Rekomendasi simulasi: Lakukan pemeriksaan lanjutan terhadap pohon dan dokumentasikan hasil pemeriksaan.

Semua teks dan data di atas merupakan contoh tampilan. Hasil aktual pada aplikasi harus menggunakan response yang diterima dari endpoint demo.

**Aturan tampilan:**

| Kondisi | Tampilan |
|---|---|
| HEALTHY | Status Sehat — Simulasi |
| GANODERMA_RISK | Risiko Ganoderma — Simulasi |
| LEAF_SPOT | Risiko Bercak Daun — Simulasi |
| NUTRIENT_DEFICIENCY | Defisiensi Hara — Simulasi |
| SENSOR_FAULT | Sensor Perlu Diperiksa |

Untuk SENSOR_FAULT, komponen confidence dan severity harus disembunyikan atau ditampilkan sebagai tidak tersedia, bukan angka nol.

**Disclaimer wajib:**

"Hasil ini merupakan estimasi risiko simulasi untuk kebutuhan demonstrasi. Hasil bukan diagnosis aktual, bukan hasil pengukuran sensor terverifikasi, dan tidak dapat digunakan sebagai dasar keputusan penanganan tanaman di lapangan."

**Acceptance Criteria:**

- Hasil ditampilkan berdasarkan response API.
- Confidence dan severity hanya ditampilkan jika tersedia.
- Sensor fault tidak dinyatakan sebagai penyakit.
- Label simulasi selalu terlihat.
- Disclaimer selalu ditampilkan.
- Pengguna dapat kembali ke Dashboard atau membuka riwayat.

### 5.8 FE-08 — Local Inspection History

**Tujuan:** Menyediakan riwayat simulasi yang tetap tersedia tanpa koneksi internet.

Penyimpanan menggunakan SQLite melalui package `sqflite`.

Informasi minimum yang disimpan:

| Field | Tipe |
|---|---|
| id | Integer |
| request_id | String |
| device_id | String |
| block_id | String |
| tree_number | Integer |
| scenario | String |
| simulation | Boolean |
| result_status | String |
| diagnosis | String nullable |
| confidence | Double nullable |
| severity_level | Integer nullable |
| processed_by | String |
| latency_ms | Integer nullable |
| inspection_timestamp | DateTime |
| response_json | Text |
| processing_source | String |

Nilai `processing_source`:

- `UNO_Q`
- `LOCAL_SIMULATION`

Ketentuan:

- Minimal lima rekaman simulasi harus tetap tersimpan setelah aplikasi restart.
- Riwayat ditampilkan berdasarkan waktu terbaru.
- Riwayat lokal tidak membutuhkan koneksi internet.
- Pengguna dapat membuka detail riwayat.
- Data SENSOR_FAULT tetap disimpan meskipun tidak memiliki diagnosis.
- Riwayat tidak boleh menyatakan hasil lokal sebagai hasil dari UNO Q.

**Acceptance Criteria:**

- Riwayat masuk ke SQLite setelah inspeksi berhasil diproses.
- Minimal lima rekaman dapat ditampilkan.
- Data tidak hilang setelah aplikasi ditutup dan dibuka kembali.
- Detail riwayat dapat dibuka kembali tanpa menghubungi perangkat.

### 5.9 FE-09 — Local Simulation Fallback

**Tujuan:** Memastikan presentasi tetap dapat dilanjutkan saat UNO Q tidak tersedia.

Fallback hanya boleh dilakukan setelah aplikasi menunjukkan bahwa koneksi perangkat gagal atau perangkat tidak tersedia.

Alur:

1. Aplikasi mencoba menghubungi UNO Q.
2. Koneksi gagal atau endpoint tidak dapat diakses.
3. UI menampilkan pesan bahwa perangkat tidak tersedia.
4. UI menawarkan opsi:
   - Coba Hubungkan Kembali.
   - Lanjutkan dengan Simulasi Lokal.
5. Pengguna memilih simulasi lokal secara eksplisit.
6. Frontend membaca mapping hasil skenario lokal.
7. Aplikasi menampilkan hasil dengan label `DEMO / SIMULATION — LOCAL`.
8. Riwayat disimpan dengan `processing_source = LOCAL_SIMULATION`.

Ketentuan:

- Tidak boleh menjalankan fallback secara diam-diam.
- Tidak boleh menampilkan `processed_by = UNO_Q` untuk hasil lokal.
- Hasil lokal menggunakan mapping skenario yang sama dengan demo UNO Q.
- Hasil lokal tidak boleh dianggap sebagai hasil komunikasi perangkat.

**Acceptance Criteria:**

- Kegagalan perangkat terlihat oleh pengguna.
- Pengguna harus memilih fallback secara eksplisit.
- Hasil fallback dapat ditampilkan dan disimpan.
- Sumber pemrosesan ditampilkan secara jelas.

### 5.10 FE-10 — Pengaturan Perangkat

Informasi dan pengaturan:

- Device ID.
- IP Address UNO Q.
- Port.
- Base URL.
- Connection Test.
- Status endpoint.
- Informasi versi aplikasi.

Pengaturan harus menyediakan validasi format alamat IP atau hostname dan port.

Aplikasi tidak boleh mengasumsikan endpoint yang belum disepakati dengan developer bridge UNO Q.

---

## 6. Kontrak Integrasi Frontend dan UNO Q

### 6.1 Endpoint

```http
POST /api/demo/analyze
Content-Type: application/json
```

Base URL mengikuti alamat IP dan port yang dikonfigurasi pada aplikasi.

### 6.2 Request Contract

Field wajib:

| Field | Tipe | Keterangan |
|---|---|---|
| request_id | String | UUID unik dari frontend. |
| device_id | String | Identitas perangkat. |
| block_id | String | Identitas blok simulasi. |
| tree_number | Integer | Nomor pohon. |
| scenario | String | Salah satu dari lima skenario. |
| simulation | Boolean | Wajib bernilai true. |
| sensor_telemetry | Object | Data sensor simulasi. |

### 6.3 Response Contract

Contoh response untuk skenario GANODERMA_RISK:

```json
{
  "status": "success",
  "mode": "DEMO",
  "request_id": "UUID-GENERATED-BY-APP",
  "processed_by": "UNO_Q",
  "latency_ms": 350,
  "diagnosis": {
    "primary_disease": "Ganoderma Risk (Simulation)",
    "confidence": 0.91,
    "severity_level": 2,
    "severity_label": "MODERATE_SIMULATED_RISK"
  },
  "evidence": [
    {
      "parameter": "VOC",
      "value": 745.2,
      "unit": "ppm",
      "description": "Nilai simulasi sesuai skenario."
    },
    {
      "parameter": "NDVI",
      "value": 0.48,
      "unit": "index",
      "description": "Nilai simulasi sesuai skenario."
    }
  ],
  "recommended_action": [
    "Lakukan pemeriksaan lanjutan terhadap pohon.",
    "Dokumentasikan hasil pemeriksaan.",
    "Jadwalkan inspeksi ulang sebagai simulasi."
  ],
  "disclaimer": "Hasil merupakan simulasi demonstrasi dan bukan diagnosis aktual."
}
```

Response di atas adalah bentuk kontrak yang disarankan. Implementasi frontend dan bridge UNO Q harus menggunakan struktur field yang disepakati bersama.

### 6.4 Ketentuan Response

- `mode` harus bernilai `DEMO`.
- `request_id` pada response harus sesuai dengan request.
- `processed_by` menunjukkan sumber pemrosesan.
- `latency_ms` menunjukkan waktu pemrosesan yang dilaporkan perangkat.
- `diagnosis` dapat bernilai null ketika terjadi sensor fault.
- `confidence` menggunakan rentang 0–1 pada API dan dikonversi menjadi persentase di UI.
- `severity_level` dapat bernilai null untuk sensor fault.
- `evidence` dan `recommended_action` ditampilkan sebagai informasi simulasi.
- `disclaimer` wajib ditampilkan.

### 6.5 HTTP Status Handling

| HTTP Status | Arti | Perilaku Frontend |
|---|---|---|
| 200 | Pemrosesan berhasil | Menampilkan hasil. |
| 400 | Payload tidak valid | Menampilkan pesan validasi. |
| 503 | Bridge atau processor tidak tersedia | Menampilkan status perangkat gagal dan pilihan retry/fallback. |
| Timeout / Network Error | Tidak ada respons | Menampilkan koneksi bermasalah dan pilihan retry/fallback. |
| 500 | Kesalahan internal | Menampilkan pesan pemrosesan gagal. |

Frontend tidak boleh menghasilkan diagnosis baru ketika response tidak valid atau perangkat gagal merespons.

---

## 7. Mapping Skenario Frontend

Frontend harus menyediakan data simulasi yang konsisten untuk setiap skenario.

| Scenario | NDVI | PRI | VOC (ppm) | Impedance (kΩ) | Moisture (%) | Temp (°C) | Humidity (%) |
|---|---:|---:|---:|---:|---:|---:|---:|
| HEALTHY | 0.72 | 0.08 | 120.5 | 45.1 | 42.0 | 32.5 | 79.0 |
| GANODERMA_RISK | 0.48 | 0.03 | 745.2 | 12.4 | 68.5 | 31.2 | 84.0 |
| LEAF_SPOT | 0.52 | 0.04 | 180.0 | 38.0 | 48.0 | 30.5 | 82.0 |
| NUTRIENT_DEFICIENCY | 0.42 | 0.02 | 140.0 | 40.0 | 45.0 | 31.0 | 80.0 |
| SENSOR_FAULT | null | null | null | null | null | null | null |

**Penting:**

Nilai di atas hanya fixture simulasi untuk demonstrasi. Nilai tersebut bukan batas biologis, standar diagnosis, hasil kalibrasi, atau parameter klasifikasi penyakit yang tervalidasi.

Skenario SENSOR_FAULT tidak boleh mengirim nilai sensor seolah-olah berhasil diukur. Representasi kegagalan pembacaan harus disepakati dengan bridge UNO Q, misalnya menggunakan null dan status sensor fault.

---

## 8. State Management dan Arsitektur Frontend

### 8.1 Rekomendasi Arsitektur

Gunakan Flutter dengan pemisahan tanggung jawab yang jelas.

Struktur:

```text
lib/
├── core/
│   ├── constants/
│   ├── network/
│   ├── database/
│   ├── errors/
│   └── utils/
│
├── data/
│   ├── datasources/
│   │   ├── device_remote_datasource.dart
│   │   └── local_database_datasource.dart
│   ├── models/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
├── presentation/
│   ├── dashboard/
│   ├── device_connection/
│   ├── scenario_selection/
│   ├── inspection/
│   ├── result/
│   ├── history/
│   └── settings/
│
└── main.dart
```

### 8.2 State Management

Gunakan salah satu pendekatan secara konsisten.

Rekomendasi: BLoC/Cubit, karena aplikasi memiliki state koneksi perangkat, pengiriman request, pemrosesan, serta penyimpanan riwayat.

State minimum:

**Device State**
- Disconnected
- Connecting
- Connected
- ConnectionError

**Inspection State**
- Initial
- Validating
- Sending
- Processing
- Success
- Failure
- LocalFallback

**History State**
- Loading
- Loaded
- Empty
- Error

Jangan mencampur logika request HTTP, query SQLite, dan komponen UI dalam satu file halaman.

---

## 9. Teknologi dan Dependency Frontend

| Kebutuhan | Teknologi |
|---|---|
| Framework | Flutter |
| Bahasa | Dart |
| State Management | flutter_bloc |
| HTTP Client | Dio atau http |
| Local Database | sqflite |
| UUID | uuid |
| Network Status | connectivity_plus |
| JSON Serialization | dart:convert atau json_serializable |
| UI Icons | Material Icons / Lucide Icons |
| Routing | go_router atau Navigator |

Dependency harus ditentukan berdasarkan kebutuhan implementasi. Hindari menambahkan package yang tidak digunakan.

Catatan: `connectivity_plus` hanya dapat membantu mengetahui jenis koneksi jaringan. Package tersebut tidak membuktikan bahwa endpoint UNO Q benar-benar dapat dijangkau. Validasi koneksi tetap harus dilakukan dengan request ke perangkat.

---

## 10. Non-Functional Requirements Frontend

### 10.1 Performance

- Waktu komunikasi aplikasi ke UNO Q ditargetkan kurang dari 2 detik pada jaringan LAN/hotspot demo yang normal.
- Perpindahan halaman harus responsif.
- Riwayat lokal dapat ditampilkan tanpa request jaringan.
- Hindari rendering ulang yang tidak diperlukan.
- Tidak menggunakan artificial delay untuk mensimulasikan proses perangkat.

### 10.2 Offline Capability

- Aplikasi dapat dibuka tanpa internet.
- Pemilihan skenario tetap dapat dilakukan tanpa internet.
- Simulasi lokal dapat dijalankan ketika pengguna memilih fallback.
- Riwayat tetap tersedia tanpa internet.
- Koneksi ke UNO Q melalui Wi-Fi lokal tidak memerlukan akses internet.

### 10.3 Reliability

- Request yang sama tidak boleh terkirim akibat double tap.
- Kegagalan jaringan harus ditangani.
- Kegagalan parsing JSON harus ditangani.
- Riwayat hanya menyimpan respons yang dapat divalidasi.
- Riwayat SENSOR_FAULT dapat disimpan tanpa diagnosis.

### 10.4 Security

Untuk MVP demo:

- Hanya gunakan jaringan lokal atau hotspot demo yang dipercaya.
- Jangan menyimpan password Wi-Fi atau kredensial sensitif sebagai plaintext.
- Jangan memasukkan API key atau secret produksi ke dalam aplikasi.
- Validasi data response sebelum digunakan.
- Jangan mengaktifkan cleartext HTTP untuk seluruh domain secara global jika konfigurasi dapat dibatasi hanya ke endpoint LAN demo.
- Persyaratan TLS 1.3, HMAC, dan enkripsi database produksi menjadi backlog hardening, bukan klaim keamanan yang sudah dipenuhi MVP demo.

### 10.5 Usability

- Tombol aksi utama mudah ditemukan.
- Informasi perangkat terbaca jelas.
- Pengguna dapat membedakan hasil UNO Q dan hasil simulasi lokal.
- Informasi SENSOR_FAULT tidak boleh membingungkan pengguna.
- Disclaimer dapat dibaca tanpa harus membuka halaman tambahan.

---

## 11. Acceptance Criteria Frontend

| ID | Kriteria | Target |
|---|---|---|
| D-FE-01 | Aplikasi dapat dibuka tanpa internet. | Berhasil |
| D-FE-02 | Aplikasi dapat terhubung ke UNO Q melalui Wi-Fi LAN/hotspot. | Berhasil |
| D-FE-03 | Lima skenario dapat dipilih dan dijalankan. | 5 skenario |
| D-FE-04 | Payload JSON sesuai kontrak API. | Valid |
| D-FE-05 | Response UNO Q dapat ditampilkan. | Berhasil |
| D-FE-06 | Waktu komunikasi demo. | < 2 detik pada kondisi jaringan normal |
| D-FE-07 | Hasil selalu menampilkan label DEMO/SIMULATION. | Wajib |
| D-FE-08 | SENSOR_FAULT tidak menghasilkan diagnosis penyakit. | Wajib |
| D-FE-09 | Riwayat tersimpan setelah aplikasi restart. | Minimal 5 rekaman |
| D-FE-10 | Fallback lokal memerlukan tindakan eksplisit pengguna. | Wajib |
| D-FE-11 | Sumber pemrosesan dapat dibedakan. | UNO_Q / LOCAL_SIMULATION |
| D-FE-12 | Kegagalan koneksi ditampilkan dengan jelas. | Wajib |
| D-FE-13 | Aplikasi dapat digunakan pada satu ponsel dan ditampilkan melalui monitor presentasi. | Berhasil |

---

## 12. Skenario Pengujian Frontend

### TC-01 — Dashboard Tanpa Internet

1. Matikan koneksi internet.
2. Buka aplikasi.
3. Periksa dashboard.
4. Periksa status perangkat.

**Expected Result:** Dashboard tetap dapat dibuka. Aplikasi tidak menampilkan status UNO Q Connected sebelum endpoint berhasil diuji.

### TC-02 — Koneksi UNO Q

1. Hubungkan ponsel ke hotspot UNO Q.
2. Masukkan alamat perangkat.
3. Tekan Test Connection.

**Expected Result:** Aplikasi menampilkan Connected setelah endpoint berhasil dijangkau.

### TC-03 — Healthy Scenario

1. Pilih HEALTHY.
2. Isi informasi blok dan pohon.
3. Periksa payload.
4. Kirim request ke UNO Q.

**Expected Result:** UI menampilkan Sehat — Simulasi, confidence 95%, dan severity 0 berdasarkan response demo.

### TC-04 — Ganoderma Scenario

1. Pilih GANODERMA_RISK.
2. Kirim request.
3. Periksa hasil.

**Expected Result:** UI menampilkan Risiko Ganoderma — Simulasi, confidence 91%, dan severity 2 berdasarkan response demo.

### TC-05 — Leaf Spot Scenario

**Expected Result:** UI menampilkan Risiko Bercak Daun — Simulasi, confidence 89%, dan severity 2 berdasarkan response demo.

### TC-06 — Nutrient Deficiency Scenario

**Expected Result:** UI menampilkan Defisiensi Hara — Simulasi, confidence 87%, dan severity 1 berdasarkan response demo.

### TC-07 — Sensor Fault Scenario

**Expected Result:** UI menampilkan Sensor Perlu Diperiksa tanpa nama penyakit, confidence score, ataupun severity numerik.

### TC-08 — Device Disconnected

1. Putuskan koneksi ke UNO Q.
2. Jalankan pengujian koneksi.
3. Coba memulai inspeksi.

**Expected Result:** Aplikasi menampilkan kegagalan koneksi dan menawarkan retry atau simulasi lokal.

### TC-09 — Local Fallback

1. Pastikan UNO Q tidak tersedia.
2. Pilih Lanjutkan dengan Simulasi Lokal.
3. Jalankan satu skenario.

**Expected Result:** Hasil tampil dengan sumber `LOCAL_SIMULATION`, bukan `UNO_Q`.

### TC-10 — Local History Persistence

1. Jalankan minimal lima skenario.
2. Tutup aplikasi.
3. Buka kembali aplikasi.
4. Masuk ke menu Riwayat.

**Expected Result:** Minimal lima rekaman sebelumnya tetap tersedia dan dapat dibuka.

---

## 13. Prioritas Pengerjaan Frontend

Urutan implementasi yang direkomendasikan:

| Urutan | Modul | Alasan |
|---:|---|---|
| 1 | Struktur proyek dan tema UI | Fondasi semua halaman. |
| 2 | Dashboard | Entry point aplikasi. |
| 3 | Device Connection | Memastikan jalur komunikasi perangkat siap. |
| 4 | Scenario Selection | Menentukan data demo. |
| 5 | Inspection Form dan Payload Preview | Menyiapkan input request. |
| 6 | HTTP Integration | Mengirim payload ke UNO Q. |
| 7 | Result Page | Menampilkan response perangkat. |
| 8 | Sensor Fault dan Error Handling | Menangani kondisi gagal dengan benar. |
| 9 | SQLite History | Menjamin riwayat tetap tersedia. |
| 10 | Local Simulation Fallback | Menjamin demo tetap dapat berjalan tanpa UNO Q. |
| 11 | Testing dan Polish UI | Memastikan seluruh alur stabil. |
| 12 | Block Health Summary, Quick Next-Tree, Agronomist Checklist & Offline Export | Fitur tambahan bernilai praktis bagi petani/mandor berbasis penyimpanan lokal apabila waktu memungkinkan. |

---

## 14. Definition of Done

Frontend dinyatakan selesai untuk MVP Demo apabila:

1. Aplikasi Flutter dapat dijalankan pada Android.
2. Dashboard dapat diakses tanpa internet.
3. Pengguna dapat menghubungkan aplikasi ke Arduino UNO Q melalui Wi-Fi lokal.
4. Lima skenario demo tersedia.
5. Payload JSON sesuai kontrak API.
6. Aplikasi berhasil menerima dan menampilkan response UNO Q.
7. Hasil selalu menggunakan label DEMO/SIMULATION.
8. SENSOR_FAULT tidak dinyatakan sebagai penyakit.
9. Kegagalan koneksi dapat ditangani dengan jelas.
10. Local fallback hanya berjalan setelah dipilih pengguna.
11. Riwayat tersimpan secara permanen menggunakan SQLite.
12. Minimal lima rekaman tetap tersedia setelah aplikasi restart.
13. Aplikasi dapat digunakan untuk presentasi melalui satu ponsel dan satu monitor eksternal.

---

## 15. Batas Tanggung Jawab Frontend

| Komponen | Tanggung Jawab |
|---|---|
| Flutter Frontend | UI, input, validasi, koneksi HTTP, parsing response, state management, SQLite, dan fallback lokal. |
| Arduino UNO Q Bridge | Menyediakan endpoint lokal dan memproses request skenario demo. |
| STM32 | Opsional untuk pembacaan atau simulasi data sensor pada demo. |
| Backend Cloud | Tidak wajib untuk MVP demo. |
| AI/TensorFlow | Tidak wajib untuk MVP demo. |
| Tim Hardware | Menentukan konfigurasi perangkat, jaringan, alamat API, dan ketersediaan sensor. |

**Prinsip integrasi:** Frontend hanya bertanggung jawab mengirim data dan menampilkan hasil. Frontend tidak boleh mengklaim melakukan inferensi AI apabila hasil sebenarnya berasal dari mapping skenario simulasi.

---

## 16. Catatan Pengembangan Selanjutnya

Setelah MVP demo dinyatakan stabil, frontend dapat dikembangkan bertahap menuju sistem produksi melalui:

- Integrasi pembacaan sensor aktual.
- Pengambilan gambar RGB/NIR.
- Offline inspection queue yang lebih lengkap.
- Sinkronisasi data dengan backend cloud.
- Peta GIS dan visualisasi kesehatan blok.
- Autentikasi serta role-based access.
- Agronomist review workflow.
- Integrasi model AI multi-modal.
- Pengamanan komunikasi dan penyimpanan data tingkat produksi.

Pengembangan tersebut harus mengikuti validasi perangkat, kontrak API, dataset, dan hasil pengujian lapangan. Fitur demo tidak boleh otomatis dianggap sudah memenuhi kebutuhan produksi.

---

**Dokumen ini menjadi acuan implementasi Frontend Flutter untuk MVP Demo.** Perubahan kontrak API, skenario, atau alur komunikasi harus disepakati bersama developer UNO Q sebelum diimplementasikan pada frontend.