# Dokumentasi Implementasi Realisasi APBD

Dokumen ini menjelaskan cara mengambil dan menampilkan data Realisasi APBD per unit dari backend API.

## 1. Struktur Data & Endpoint

### Endpoint: `GET /realisasi_apbd.php`

Digunakan untuk mengambil daftar unit beserta total APBD mereka berdasarkan tahun dan jenis anggaran (periode).

**Parameter:**
- `tahun` (String, Required): Tahun anggaran (contoh: "2025")
- `periode` (String, Required): Jenis APBD (0 = Murni, 1 = Perubahan)
- `page` (Int, Optional): Halaman data (default: 1)
- `limit` (Int, Optional): Jumlah data per halaman (default: 20)

**Response Format:**

```json
{
    "success": true,
    "data": [
        {
            "kode_unit": "10101",
            "nama_unit": "DINAS PENDIDIKAN",
            "apbd": 798409345443.01,
            "apbd_formatted": "798.409.345.443,01",
            "unit_total": 450000000.00,
            "unit_total_formatted": "450.000.000,00"
        },
        ...
    ],
    "pagination": {
        "current_page": 1,
        "per_page": 20,
        "total_items": 45,
        "total_pages": 3
    }
}
```

## 2. Struktur Query Database

Query diperbarui untuk menghitung **Realisasi** berdasarkan tabel `ta_post`.

**Logika Realisasi:**
- Sumber: `ta_post`
- Filter: `kdunit` (Unit SKPD), `periode` (Tahun)
- Rumus: `SUM(nilai WHERE crit='D') - SUM(nilai WHERE crit='K')`
- Validasi: Jika hasil negatif, tampilkan 0.

```sql
SELECT 
    u.kode as kode_unit,
    u.deskripsi as nama_unit,
    COALESCE(SUM(a.jumlah), 0) as apbd,
    GREATEST(0, (
        SELECT COALESCE(SUM(CASE WHEN crit = 'D' THEN nilai ELSE 0 END), 0) - 
               COALESCE(SUM(CASE WHEN crit = 'K' THEN nilai ELSE 0 END), 0)
        FROM ta_post p
        WHERE p.kdunit = u.kode AND p.periode = :tahun
    )) as realisasi
FROM ta_unit u
LEFT JOIN ta_apbd a ON a.kdunit = u.kode
    AND a.periode = :tahun
    AND a.apbd = :periode
GROUP BY u.kode, u.deskripsi
ORDER BY u.kode
LIMIT :limit OFFSET :offset
```

## 3. Implementasi di Frontend (Mobile)

### Perubahan UI
- Label **"Total Unit"** diubah menjadi **"Realisasi"**.
- Nilai diambil dari field `unit_total` (yang sekarang berisi nilai realisasi) atau `unit_total_formatted`.

```dart
// Tampilan Baris Realisasi
Row(
  children: [
    const Expanded(
      child: Text(
        'Realisasi', // Label baru
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF2E7D32),
        ),
      ),
    ),
    Text(
      item.unitTotalFormatted,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Color(0xFF2E7D32),
      ),
    ),
  ],
),
```

## 4. Validasi & Error Handling

- **Nilai Negatif**: Query menggunakan `GREATEST(0, ...)` untuk memastikan nilai realisasi minimal 0.
- **Data Kosong**: `COALESCE` memastikan `NULL` dikonversi menjadi `0`.
- **Response Format**: Backend mengirimkan data dalam format JSON yang konsisten, dengan field `pagination` untuk mendukung infinite scroll.
