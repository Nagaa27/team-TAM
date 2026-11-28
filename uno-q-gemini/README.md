# UNO Q + Gemini (demo)

**Catatan proyek:** Gunakan folder `uno-q-gemini`. Folder `uno-q-demo-backend` tidak digunakan.

Alur yang disiapkan:

```text
React -> backend tim -> HTTP UNO Q (Linux) -> Bridge -> STM32
                                                  <- nilai dari STM32
                        UNO Q (Linux) -> Gemini -> JSON
React <- backend tim <- respons JSON dari UNO Q
```

Backend tim mengirim satu permintaan dan menerima hasil melalui respons HTTP yang sama. Tidak ada endpoint callback atau penyimpanan di backend tim yang dibuat di sini; integrasi tersebut dikerjakan saat API backend tersedia.

**Hanya simulasi:** skenario dipilih pengirim, bukan didiagnosis dari sensor. Fungsi STM32 sekarang mengembalikan angka yang diterima tanpa mengubahnya, karena rumus dan spesifikasi sensor belum disepakati. Penjelasan Gemini tidak tervalidasi dan bukan diagnosis, dasar penanganan, atau ukuran confidence. Koneksi ke Gemini memerlukan internet dan dapat dikenai biaya.

## Isi

- `python/main.py`: menjalankan API pada Linux UNO Q dan memanggil STM32 melalui Bridge.
- `python/pipeline.py`: validasi, komunikasi Gemini, dan pembentukan respons.
- `python/http_service.py`: endpoint HTTP yang dipanggil backend.
- `sketch/sketch.ino`: fungsi pemrosesan sementara STM32.
- `app.yaml` dan `sketch/sketch.yaml`: konfigurasi Arduino App Lab.
- `server.js` dan `package.json`: prototipe Node.js lama, **bukan** implementasi untuk alur ini; jangan menjalankannya untuk integrasi ini.

## Persiapan UNO Q

**Catatan API key:** File `.env` di root workspace komputer tidak otomatis dibaca oleh aplikasi pada UNO Q. Gunakan `python/.env` di dalam aplikasi pada perangkat. Jangan membagikan API key atau memasukkannya ke Git; jika key terlanjur terekspos, cabut key tersebut di Google AI Studio dan buat yang baru.

1. Hubungkan UNO Q ke internet lewat Wi-Fi agar dapat memasang dependensi dan mengakses Gemini. Komputer dan UNO Q harus satu jaringan jika menggunakan LAN. USB bisa digunakan untuk akses backend melalui ADB, tetapi USB saja belum tentu menyediakan internet untuk UNO Q.
2. Aplikasi `uno-q-gemini` dibuat di `/home/arduino/ArduinoApps/uno-q-gemini` pada perangkat yang terhubung. Buka aplikasi tersebut melalui Arduino App Lab. Jika menggunakan perangkat lain, buat aplikasi baru dan salin file Python, sketch, manifest serta daftar dependensi dari folder ini.
3. Pada perangkat, buat file `python/.env` di dalam aplikasi. Isinya:

   ```dotenv
   GEMINI_API_KEY=isi_kunci_gemini_sendiri
   DEVICE_API_TOKEN=isi_token_acak_yang_panjang
   GEMINI_MODEL=gemini-2.5-flash
   ```

  Dapatkan kunci melalui [Google AI Studio](https://aistudio.google.com/apikey). Buat token perangkat acak dan rahasiakan bersama kunci Gemini. File `.env` tidak boleh dimasukkan ke Git, diekspor, atau dibagikan. Backend membutuhkan token perangkat, **bukan** kunci Gemini. Anda dapat membuat file tersebut langsung di editor App Lab atau terminal perangkat, tanpa mengirim rahasia ke chat. Di terminal UNO Q, batasi akses file setelah membuatnya:

  ```bash
  chmod 600 /home/arduino/ArduinoApps/uno-q-gemini/python/.env
  ```
4. Di App Lab pilih aplikasi `uno-q-gemini` dan klik **Run**. App Lab mengunduh dependensi `python/requirements.txt`, mengompilasi dan memasang sketch, lalu menjalankan layanan. Memasang sketch akan menggantikan sketch STM32 yang sedang aktif; simpan pekerjaan lain terlebih dahulu.

Port aplikasi dideklarasikan sebagai `8081` pada `app.yaml`. Versi App Lab dan core pada perangkat yang saat ini terhubung lebih lama dari dokumentasi terbaru; bila kompilasi atau pemetaan port gagal, periksa log App Lab. Jangan menganggap status health membuktikan Bridge atau Gemini berfungsi.

## Akses dari backend

Melalui USB, pada PowerShell laptop dengan ADB terhubung:

```powershell
adb forward tcp:18081 tcp:8081
Invoke-RestMethod http://127.0.0.1:18081/api/health
```

Backend yang berjalan pada laptop yang sama menggunakan `http://127.0.0.1:18081`. Hapus penerusan ketika selesai dengan `adb forward --remove tcp:18081`. Jika backend berada di komputer lain, `localhost` menunjuk ke komputer itu sendiri, bukan ke UNO Q.

Untuk LAN gunakan `http://IP_UNO_Q:8081`; cari IP Wi-Fi melalui pengaturan App Lab atau `hostname -I` pada UNO Q. Pastikan port App Lab benar-benar dapat diakses dari backend. Ini hanya HTTP dan token tidak terenkripsi: gunakan USB atau jaringan tepercaya untuk demo. Untuk penggunaan nyata tambahkan HTTPS, pembatasan akses, dan pengelolaan rahasia yang sesuai; jangan publikasikan port langsung ke internet.

### Permintaan

`POST /api/analyze`, header `Content-Type: application/json` dan `X-Device-Token: <token perangkat>`. Contoh isi:

```json
{
  "request_id": "demo-001",
  "device_id": "UNOQ-DEMO-01",
  "block_id": "BLK-A01",
  "tree_number": 42,
  "scenario": "GANODERMA_RISK",
  "simulation": true,
  "sensor_telemetry": { "voc_ppm": 745.2, "ndvi_raw": 0.48 }
}
```

`scenario` menerima `HEALTHY`, `GANODERMA_RISK`, `LEAF_SPOT`, `NUTRIENT_DEFICIENCY`, atau `SENSOR_FAULT`. Masukkan minimal satu nilai dari `voc_ppm` (0-100000) dan `ndvi_raw` (-1 hingga 1); batas ini hanya validasi format demo, bukan ambang diagnosis. `tree_number` bilangan bulat positif dan `simulation` wajib `true`.

Contoh PowerShell, setelah token dimasukkan langsung oleh pengguna saat diminta:

```powershell
$token = Read-Host 'Token perangkat'
$body = @{ request_id='demo-001'; device_id='UNOQ-DEMO-01'; block_id='BLK-A01'; tree_number=42; scenario='GANODERMA_RISK'; simulation=$true; sensor_telemetry=@{ voc_ppm=745.2; ndvi_raw=0.48 } } | ConvertTo-Json
Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:18081/api/analyze' -Headers @{ 'X-Device-Token'=$token } -ContentType 'application/json' -Body $body
```

Contoh respons, teks Gemini dapat berbeda:

```json
{
  "status": "success",
  "mode": "DEMO",
  "simulation": true,
  "request_id": "demo-001",
  "context": { "device_id": "UNOQ-DEMO-01", "block_id": "BLK-A01", "tree_number": 42 },
  "scenario": "GANODERMA_RISK",
  "sensor_telemetry": { "voc_ppm": 745.2, "ndvi_raw": 0.48 },
  "processed_telemetry": { "voc_ppm": 745.2, "ndvi_raw": 0.48 },
  "result": { "summary": "Ringkasan simulasi.", "next_step": "Lakukan pemeriksaan visual." },
  "disclaimer": "SIMULASI SAJA. BUKAN DIAGNOSIS LAPANGAN."
}
```

Backend tim bertanggung jawab meneruskan hasil ini ke React dan menjaga penanda simulasi. Gunakan timeout yang cukup untuk Bridge dan Gemini. Jika respons bukan 200, jangan tampilkan sebagai hasil berhasil: `400 INVALID_PAYLOAD/INVALID_JSON`, `401 UNAUTHORIZED`, `503 GEMINI_API_KEY_MISSING`, atau `502 ARDUINO_PROCESSING_FAILED/GEMINI_REQUEST_FAILED`. Gemini dapat gagal karena jaringan, kunci, kuota, model, atau respons tidak valid.

## Tes tanpa perangkat dan tanpa kunci

Dari folder utama proyek di PowerShell:

```powershell
python -m unittest discover -s .\uno-q-gemini\python -p 'test_*.py' -v
```

Tes memakai pengganti Bridge dan Gemini; tes ini tidak membuktikan komunikasi fisik atau panggilan Gemini sungguhan. Saat kontrak backend dan rumus pemrosesan disepakati, sesuaikan endpoint/JSON serta fungsi di sketch dan tambahkan tes untuk aturan baru.