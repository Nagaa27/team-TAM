# Smart Palm Oil: Frontend Demo (Flutter, Android)

Aplikasi demo sistem deteksi dini penyakit kelapa sawit (IoT & AI multi-modal).
Semua hasil adalah **simulasi deterministik** dan selalu bertanda `DEMO / SIMULATION`
dengan disclaimer. Tidak ada diagnosis AI nyata dan tidak ada pembacaan sensor aktual.

Spesifikasi produk: [`PRD.md`](PRD.md).

## Environment

| Item | Versi |
|---|---|
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Target | Android |
| Application ID | `com.teamtam.smart_palm_oil` |

## Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter run            # butuh perangkat Android / emulator
```

## Struktur

```text
lib/
├── core/
│   ├── config/       app_config.dart            (timeout jaringan)
│   ├── constants/    app_constants.dart, analysis_scenario.dart
│   ├── database/     app_database.dart          (sqflite, schema v1)
│   ├── network/      api_client.dart, endpoint_config.dart
│   ├── theme/        app_colors.dart, app_theme.dart
│   └── utils/        request_id.dart
├── features/
│   ├── dashboard/    presentation/dashboard_page.dart
│   ├── device/       data/ (SharedPreferencesAsync), models/, presentation/ (Cubit)
│   ├── history/      presentation/history_page.dart
│   ├── inspection/   data/ (Dio API, repository), models/, presentation/
│   └── settings/     presentation/settings_page.dart
├── shared/widgets/   app_button, app_card, status_badge, demo_banner,
│                     device_status_card, loading_indicator
├── app.dart
├── app_shell.dart    (bottom navigation, IndexedStack)
└── main.dart
```

Pemisahan: UI (`presentation`) tidak mengakses Dio/SQLite langsung; model di
`models/`, akses data di `data/`.

## Dependency

| Package | Fungsi |
|---|---|
| flutter_bloc | state management Cubit (`DeviceCubit`) |
| dio | HTTP client untuk `POST /api/demo/analyze` |
| sqflite | penyimpanan riwayat inspeksi lokal |
| path | penyusunan path file database |
| uuid | `request_id` unik per inspeksi |
| shared_preferences | `SharedPreferencesAsync` untuk device ID & endpoint |
| flutter_lints | aturan lint (dev) |

Catatan: Flutter 3.50 memisahkan Material ke paket `material_ui`, sehingga UI
mengimpor `package:material_ui/material_ui.dart` (mengikuti template SDK).

## Database

`smart_palm_oil.db`, versi schema **1**, tabel `inspections`:

`id, request_id (UNIQUE), device_id, block_id, tree_number, scenario, simulation
(CHECK = 1), result_status, diagnosis (nullable), confidence (nullable),
severity_level (nullable), processed_by, latency_ms (nullable),
inspection_timestamp, response_json, processing_source (CHECK IN
'UNO_Q','LOCAL_SIMULATION')`

Index: `block_id`, `tree_number`, `inspection_timestamp`.
Perubahan schema berikutnya: naikkan `AppDatabase.schemaVersion` dan tambahkan
`case` di `_upgradeSchema`.

## Jaringan dan integrasi backend

Kontrak mengikuti `backend-system/FLUTTER_INTEGRATION.md`:

| Method | Path | Dipakai di aplikasi |
|---|---|---|
| POST | `/api/inspections/analyze` | `DemoAnalysisApi` (Kirim untuk simulasi) |
| GET | `/api/health` | `BackendHealthApi` (Tes koneksi di Pengaturan) |
| GET | `/api/inspections/history` | belum dipakai (riwayat memakai SQLite lokal) |

- Base URL dibentuk dari host + port yang diisi pengguna (`EndpointConfig`).
  Tidak ada IP/port default di kode.
- Emulator Android: host `10.0.2.2`, port `3000`. HP fisik: IP laptop pada Wi-Fi
  yang sama, port `3000`. USB: `adb reverse tcp:3000 tcp:3000` lalu host `127.0.0.1`.
- Timeout: connect 5 s, receive/send 10 s.
- Hanya HTTP 200 yang dianggap sukses. 400, 401, 502, 503 dipetakan ke pesan
  yang bisa dibaca presenter; tidak ada hasil palsu saat gagal.
- Respons divalidasi: `mode` harus `DEMO`, `request_id` harus cocok, dan
  `diagnosis: null` ditampilkan sebagai gangguan sensor.
- Cleartext HTTP hanya diaktifkan untuk build **debug** (`android/app/src/debug/AndroidManifest.xml`).
  Build release tetap memakai kebijakan default Android.
- Jika backend/UNO Q gagal, hasil hanya ditampilkan setelah pengguna memilih
  simulasi lokal, dan ditandai `LOCAL_SIMULATION`.

## Aturan demo yang dijaga kode

- Base URL dibentuk dari host + port yang diisi pengguna (`EndpointConfig`).
  Tidak ada IP/port default dan tidak ada endpoint health-check.
- Timeout: connect 5 s, receive/send 10 s.
- Hanya HTTP 200 yang dianggap sukses; 400 dan 503 dipetakan ke pesan yang bisa
  dibaca presenter.
- Respons divalidasi: `mode` harus `DEMO` dan `request_id` harus cocok.
- Android: hanya permission `INTERNET` yang ditambahkan. Cleartext HTTP **tidak**
  diaktifkan global; host demo cleartext perlu keputusan/konfigurasi terpisah.

## Aturan demo yang dijaga kode

- `SENSOR_FAULT` tidak boleh menyimpan diagnosis, confidence, atau severity
  (ditolak `InspectionRepository.save`).
- Hanya record `simulation = true` yang dapat disimpan.
- `processing_source` dipisah tegas: `UNO_Q` atau `LOCAL_SIMULATION`.
- Tidak ada artificial delay di mana pun.

## Belum dikerjakan (tahap berikutnya)

Dashboard penuh, alur inspeksi (skenario, form, payload preview, processing,
result), local simulation fallback, detail riwayat, pengujian koneksi perangkat.
