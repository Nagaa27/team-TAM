const RECOMMENDATION_CATALOG = {
    HEALTHY: {
        priority: 'LOW',
        summary: 'Simulasi kondisi tanaman sehat. Tidak ada indikasi risiko penyakit.',
        actions: [
            'Lanjutkan pemantauan rutin sesuai jadwal blok (simulasi)',
            'Pertahankan pemupukan berimbang dan sanitasi piringan pohon'
        ],
        agronomic_explanation:
            'Simulasi menunjukkan pH tanah, indeks NDVI, dan emisi VOC berada dalam rentang normal tanpa anomali visual pada citra.'
    },
    GANODERMA_RISK: {
        priority: 'HIGH',
        summary: 'Simulasi risiko Ganoderma boninense terdeteksi. Perlu tinjauan agronomis.',
        actions: [
            'Tandai pohon dengan pita karantina untuk inspeksi visual agronomis (simulasi)',
            'Simulasikan evaluasi parit isolasi di sekitar zona perakaran',
            'Jadwalkan verifikasi lanjutan dan aplikasi Trichoderma harzianum (simulasi)'
        ],
        agronomic_explanation:
            'Simulasi menggabungkan pembacaan VOC tinggi, penurunan NDVI/kelembaban batang, serta pH tanah cenderung masam yang mengindikasikan stres pangkal batang.'
    },
    LEAF_SPOT: {
        priority: 'HIGH',
        summary: 'Simulasi risiko bercak daun (Curvularia). Perlu pemeriksaan tajuk.',
        actions: [
            'Periksa bercak nekrotik pada pelepah bagian bawah secara visual (simulasi)',
            'Simulasikan pemangkasan daun terinfeksi berat dan sanitasi blok',
            'Siapkan evaluasi penyemprotan fungisida kontak sesuai SOP kebun (simulasi)'
        ],
        agronomic_explanation:
            'Simulasi menunjukkan penurunan indeks vegetasi daun (NDVI) dengan VOC batang normal, mengarah pada stres permukaan daun.'
    },
    NUTRIENT_DEFICIENCY: {
        priority: 'MEDIUM',
        summary: 'Simulasi indikasi defisiensi hara dan pH tanah rendah.',
        actions: [
            'Lakukan pengecekan sampel tanah dan daun pada blok terkait (simulasi)',
            'Simulasikan koreksi pH tanah (dolomit) dan penyesuaian dosis pupuk Kalium/MOP',
            'Evaluasi ulang warna tajuk dalam 14 hari (simulasi)'
        ],
        agronomic_explanation:
            'Simulasi menunjukkan pH tanah rendah dan pergeseran reflektansi daun tanpa lonjakan VOC pangkal batang.'
    },
    SENSOR_FAULT: {
        priority: 'HARDWARE_CHECK',
        summary: 'Sensor perlu diperiksa. Tidak ada diagnosis penyakit yang dihitung.',
        actions: [
            'Periksa koneksi probe impedansi dan sensor pH pada perangkat UNO Q',
            'Lakukan kalibrasi ulang titik nol VOC dan white-balance kamera',
            'Ulangi pemindaian setelah status perangkat kembali normal'
        ],
        agronomic_explanation:
            'Data telemetri berada di luar batas wajar atau terputus sehingga hasil tidak dapat diinterpretasikan sebagai kondisi penyakit.'
    }
};

/**
 * Build a Flutter-ready recommendation payload from UNO Q output,
 * sensor telemetry (including soil_ph), and cleaned image metadata.
 */
function buildFlutterResponse({ unoQResult, sensorTelemetry, sensorSource, imageAnalysis, scenario }) {
    const template = RECOMMENDATION_CATALOG[scenario] || RECOMMENDATION_CATALOG.HEALTHY;
    const isFault = scenario === 'SENSOR_FAULT' || unoQResult.status === 'hardware_fault';

    return {
        status: unoQResult.status,
        mode: unoQResult.mode || 'DEMO',
        request_id: unoQResult.request_id,
        processed_by: `BACKEND-BRIDGE -> ${unoQResult.processed_by || 'UNO-Q-LOCAL-BRIDGE'}`,
        latency_ms: unoQResult.latency_ms,
        diagnosis: isFault ? null : unoQResult.diagnosis,
        evidence: unoQResult.evidence || [],
        sensor_telemetry: {
            ...sensorTelemetry,
            source: sensorSource
        },
        image_analysis: imageAnalysis,
        recommendation: {
            priority: template.priority,
            summary: template.summary,
            uno_q_note: unoQResult.recommended_action,
            actions: template.actions,
            agronomic_explanation: template.agronomic_explanation
        },
        recommended_action: unoQResult.recommended_action,
        disclaimer: unoQResult.disclaimer || 'SIMULATION ONLY. NOT A FIELD DIAGNOSIS.',
        context: unoQResult.context
    };
}

module.exports = {
    buildFlutterResponse,
    RECOMMENDATION_CATALOG
};
