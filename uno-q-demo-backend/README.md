# UNO Q Demo Backend

**Tidak digunakan:** Gunakan folder `../uno-q-gemini` untuk proyek ini; jangan jalankan backend demo di folder ini.

Backend Express dummy untuk presentasi. Backend berjalan pada Linux core QRB2210 di Arduino UNO Q dan menyediakan endpoint HTTP lokal. Tidak memerlukan TensorFlow atau cloud.

## Instalasi di UNO Q

```bash
cd uno-q-demo-backend
npm install
npm start
```

Server mendengarkan pada port `8080` di semua network interface.

## Pengujian

```bash
curl http://UNO-Q-IP:8080/api/health

curl -X POST http://UNO-Q-IP:8080/api/demo/analyze \
  -H "Content-Type: application/json" \
  -d '{"request_id":"demo-001","device_id":"UNOQ-DEMO-01","block_id":"BLK-A01","tree_number":42,"scenario":"GANODERMA_RISK","simulation":true,"sensor_telemetry":{"voc_ppm":745.2,"ndvi_raw":0.48}}'
```

## Skenario

- `HEALTHY`
- `GANODERMA_RISK`
- `LEAF_SPOT`
- `NUTRIENT_DEFICIENCY`
- `SENSOR_FAULT`

Semua hasil menggunakan data deterministik dan wajib diperlakukan sebagai simulasi.

## Integrasi STM32

Untuk presentasi, STM32 dapat mengirim salah satu nama skenario ke QRB2210 melalui mekanisme inter-core UNO Q. QRB2210 kemudian meneruskan skenario ke endpoint Express.

Untuk implementasi real:

1. STM32 membentuk payload sensor ringkas.
2. QRB2210 menerima dan memvalidasi payload.
3. QRB2210 menyimpan data sementara di memori atau SQLite.
4. Klien memanggil `/api/demo/analyze`.
5. Jangan mengirim citra mentah atau base64 melalui UART.

## Integrasi klien

Contoh Flutter dan web terdapat pada skill utama:

- `SKILL - uno-q-ffb-pipeline.txt`
