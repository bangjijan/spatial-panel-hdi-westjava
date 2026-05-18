# 📖 Panduan Penggunaan Aplikasi

Panduan langkah demi langkah menggunakan aplikasi **Spasial Data Panel**.

---

## Langkah 0: Persiapan Data

Siapkan dua file:
1. **File GeoJSON** (`.geojson`) — peta administratif wilayah analisis
2. **File CSV** (`.csv`) — data panel dalam format long (baris = wilayah × tahun)

> Lihat `data/README.md` untuk panduan format data lengkap.

---

## Langkah 1: Tab "Data & Bobot"

### A. Upload File
1. Klik **"1. Upload GeoJSON"** → pilih file `.geojson`
2. Klik **"2. Upload Data Panel"** → pilih file `.csv`

### B. Konfigurasi Key
Setelah file diupload, dua dropdown akan muncul:
- **Key Peta (Wilayah)**: kolom di GeoJSON yang berisi nama wilayah
- **Key CSV (Wilayah)**: kolom di CSV yang berisi nama wilayah

> ⚠️ Pastikan kedua kolom merujuk pada entitas yang sama (misal: nama kabupaten/kota)

### C. Pilih Kolom Tahun
Pilih kolom di CSV yang berisi informasi periode/tahun.

### D. Klik "Gabungkan Data"
Aplikasi akan:
- Menggabungkan data panel dengan geometri peta
- Menghapus duplikat secara otomatis
- Membuat **matriks bobot spasial Queen Contiguity**

✅ Jika berhasil, akan muncul notifikasi dengan informasi N (jumlah wilayah) dan T (jumlah periode).

### E. Verifikasi Output
- **Info Data**: cek N, T, dan total observasi
- **Tabel Preview**: lihat data gabungan
- **Peta Konektivitas**: visualisasi struktur ketetanggaan
- **Tabel Ketetanggaan**: daftar tetangga tiap wilayah

---

## Langkah 2: Tab "Statistik & Prasyarat"

### A. Pilih Variabel
- **Variabel Y**: variabel dependen (contoh: IPM)
- **Variabel X**: variabel independen, bisa pilih lebih dari satu
- **Variabel Tahun**: konfirmasi kolom tahun

### B. Baca Hasil Uji

| Output | Interpretasi |
|--------|-------------|
| **Statistik Deskriptif** | Gambaran umum distribusi data |
| **VIF** | VIF > 10 → masalah multikolinearitas |
| **Moran's I Global** | p-value < 0.05 → ada autokorelasi spasial |
| **Uji Chow** | p < 0.05 → FEM lebih baik dari CEM |
| **Uji Hausman** | p < 0.05 → FEM lebih baik dari REM |
| **Uji Breusch-Pagan** | p < 0.05 → REM lebih baik dari CEM |
| **LM Test (SAR/SEM)** | p < 0.05 → model spasial signifikan |

### Panduan Pemilihan Model
```
Uji Chow → tolak H₀?
    Ya → Uji Hausman → tolak H₀?
             Ya → gunakan FEM
             Tidak → gunakan REM
    Tidak → gunakan CEM
```

---

## Langkah 3: Tab "Estimasi Model"

### A. Pilih Model
- **SAR (Spatial Lag)**: jika LM-Lag lebih signifikan
- **SEM (Spatial Error)**: jika LM-Error lebih signifikan

### B. Pilih Efek
- **Fixed Effect**: jika Uji Hausman menolak H₀
- **Random Effect**: jika Uji Hausman tidak menolak H₀

### C. Klik "ESTIMASI MODEL"

### D. Baca Hasil

**Tab Koefisien:**
- Nilai koefisien β setiap variabel X
- Std. Error dan P-value
- Tanda `*` = signifikan pada α = 5%

**Tab Spasial:**
- Nilai Rho (δ) untuk SAR / Lambda untuk SEM
- Rho signifikan → ada dependensi spasial antar wilayah

**Tab Fit & LR Test:**
- R² Within: proporsi variasi Y yang dijelaskan model
- AIC/BIC: semakin kecil semakin baik (untuk perbandingan model)
- LR Test: p < 0.05 → model spasial secara signifikan lebih baik dari OLS

---

## Langkah 4: Tab "Dampak (Impacts)"

> ⚠️ Hanya valid untuk model **SAR**.

1. Klik tombol **"Hitung Dampak Spasial"**
2. Baca output:
   - **Direct Effect**: pengaruh X terhadap Y di wilayah sendiri
   - **Indirect Effect**: pengaruh X terhadap Y di wilayah tetangga (spatial spillover)
   - **Total Effect**: Direct + Indirect

---

## Langkah 5: Tab "Diagnostik Residual"

| Uji | H₀ | Keputusan (p > 0.05) |
|-----|-----|---------------------|
| **Jarque-Bera** | Residual normal | Asumsi normalitas terpenuhi |
| **Breusch-Pagan** | Homoskedastis | Asumsi homoskedastisitas terpenuhi |
| **Moran's I Residual** | Tidak ada autokorelasi spasial | Model sudah menangkap struktur spasial |

**Plot Q-Q**: titik mengikuti garis merah → residual normal  
**Plot Residual vs Fitted**: pola acak → homoskedastis

---

## Tips & Troubleshooting

| Masalah | Solusi |
|---------|--------|
| "Data gabungan kosong" | Cek konsistensi nama wilayah di GeoJSON dan CSV |
| VIF sangat besar (> 10) | Pertimbangkan menghapus salah satu variabel X yang berkorelasi |
| Moran Residual masih signifikan | Coba model spasial yang berbeda (SAR ↔ SEM) |
| LogLik = NA | AIC/BIC tetap tersedia untuk perbandingan model |
| Impact error | Pastikan model yang diestimasi adalah SAR, bukan SEM |
| Upload gagal | Pastikan ukuran file < 10 MB (batas default Shiny) |
