# Panduan Integrasi Flutter ↔ `backend-system`

Dokumen ini menjelaskan cara menghubungkan aplikasi Flutter ke `backend-system` (`:3000`) yang meneruskan data ke `uno-q-gemini`.

---

## 1. Base URL Koneksi

Jalankan `backend-system` terlebih dahulu:
```bash
cd backend-system
npm run dev
```

Gunakan `baseUrl` berikut di Flutter sesuai perangkat uji:

| Lingkungan Flutter | Base URL | Catatan |
|---|---|---|
| **Android Emulator** | `http://10.0.2.2:3000` | `10.0.2.2` mengarah ke `localhost` laptop |
| **iOS Simulator / Web / Desktop** | `http://127.0.0.1:3000` | Langsung ke localhost |
| **HP Fisik (Wi-Fi LAN sama)** | `http://<IP_LAPTOP>:3000` | Pastikan firewall mengizinkan port `3000` |
| **HP Fisik (USB ADB)** | `http://127.0.0.1:3000` | Jalankan `adb reverse tcp:3000 tcp:3000` di laptop |

---

## 2. Daftar Endpoint

| Method | Path | Fungsi |
|---|---|---|
| `GET` | `/api/health` | Cek status `backend-system` dan koneksi ke `uno-q-gemini` |
| `POST` | `/api/inspections/analyze` | Kirim citra + metadata pohon, terima rekomendasi & data sensor |
| `GET` | `/api/inspections/history` | Ambil riwayat inspeksi demo terbaru (maks 50 item) |

---

## 3. Contoh Implementasi Dart (`package:http`)

Tambahkan `http` di `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.2.0
```

### Service Client (`api_service.dart`)

```dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class SawitBridgeService {
  final String baseUrl;

  SawitBridgeService({this.baseUrl = 'http://10.0.2.2:3000'});

  /// 1. Cek kesehatan bridge dan koneksi UNO Q Gemini
  Future<Map<String, dynamic>> checkHealth() async {
    final uri = Uri.parse('$baseUrl/api/health');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  /// 2. Kirim citra (multipart/form-data) + metadata inspeksi
  Future<Map<String, dynamic>> analyzeInspection({
    required String blockId,
    required int treeNumber,
    String scenario = 'HEALTHY', // HEALTHY | GANODERMA_RISK | LEAF_SPOT | NUTRIENT_DEFICIENCY | SENSOR_FAULT
    String deviceId = 'UNOQ-DEMO-01',
    File? rgbImage,
    File? nirImage,
  }) async {
    final uri = Uri.parse('$baseUrl/api/inspections/analyze');
    final request = http.MultipartRequest('POST', uri)
      ..fields['block_id'] = blockId
      ..fields['tree_number'] = treeNumber.toString()
      ..fields['scenario'] = scenario
      ..fields['device_id'] = deviceId;

    if (rgbImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'rgb_image',
          rgbImage.path,
          contentType: MediaType('image', 'jpeg'), // atau 'png' / 'webp'
        ),
      );
    }

    if (nirImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'nir_image',
          nirImage.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    final streamed = await request.send().timeout(const Duration(seconds: 20));
    final body = await streamed.stream.bytesToString();
    final json = jsonDecode(body) as Map<String, dynamic>;

    if (streamed.statusCode != 200) {
      throw BridgeException(
        statusCode: streamed.statusCode,
        errorCode: json['error_code']?.toString() ?? 'UNKNOWN_ERROR',
        message: json['message']?.toString() ?? 'Gagal memproses inspeksi',
      );
    }

    return json;
  }

  /// 3. Ambil riwayat inspeksi demo dari backend
  Future<List<dynamic>> getHistory() async {
    final uri = Uri.parse('$baseUrl/api/inspections/history');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return (json['items'] as List<dynamic>?) ?? [];
  }
}

class BridgeException implements Exception {
  final int statusCode;
  final String errorCode;
  final String message;

  BridgeException({
    required this.statusCode,
    required this.errorCode,
    required this.message,
  });

  @override
  String toString() => '[$statusCode] $errorCode: $message';
}
```

---

## 4. Mapping Response ke UI Flutter

Saat `analyzeInspection(...)` mengembalikan `200 OK`, tampilkan field berikut pada layar hasil:

| Bagian UI | Field JSON | Catatan Tampilan |
|---|---|---|
| **Badge Mode** | `data['mode']` | Selalu tampilkan label **`DEMO / SIMULATION`** |
| **Disclaimer** | `data['disclaimer']` | Wajib ditampilkan (`"SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN."`) |
| **Status / Diagnosis** | `data['diagnosis']` | Jika `null` (`SENSOR_FAULT`), tampilkan peringatan gangguan sensor, bukan penyakit |
| **Prioritas** | `data['recommendation']['priority']` | `LOW`, `MEDIUM`, `HIGH`, atau `HARDWARE_CHECK` |
| **Ringkasan Gemini** | `data['recommendation']['summary']` | Ringkasan simulasi dari Gemini |
| **Langkah Berikutnya** | `data['recommendation']['next_step']` | Aksi utama yang disarankan |
| **Daftar Rekomendasi** | `data['recommendation']['actions']` | List `String` untuk checklist di Flutter |
| **Penjelasan Agronomi** | `data['recommendation']['agronomic_explanation']` | Penjelasan korelasi sensor & citra |
| **Sensor pH & Telemetri** | `data['sensor_telemetry']['soil_ph']`, `voc_ppm`, `ndvi_raw` | `soil_ph` bernilai `null` saat `SENSOR_FAULT` |
| **Ringkasan Citra** | `data['image_analysis']['rgb']` | Berisi `width`, `height`, `size_bytes`, `sha256_short` |

---

## 5. Penanganan Error di Flutter

| HTTP Status | `error_code` | Tindakan di UI Flutter |
|---|---|---|
| `400` | `INVALID_PAYLOAD` / `INVALID_TREE_NUMBER` / `UNSUPPORTED_IMAGE_TYPE` | Tampilkan pesan validasi form atau format gambar (hanya JPEG/PNG/WebP <= 10MB) |
| `401` | `UNAUTHORIZED` | Token `UNO_Q_DEVICE_TOKEN` di `backend-system/.env` tidak cocok dengan `uno-q-gemini` |
| `502` | `ARDUINO_PROCESSING_FAILED` / `GEMINI_REQUEST_FAILED` | Tampilkan status gagal proses di UNO Q / Gemini, tawarkan tombol coba lagi |
| `503` | `UNO_Q_UNAVAILABLE` / `GEMINI_API_KEY_MISSING` | Tampilkan status perangkat UNO Q terputus / belum siap (jangan tampilkan hasil palsu) |
