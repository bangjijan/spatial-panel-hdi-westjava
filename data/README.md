# 📦 Panduan Data

## Mengapa Data Asli Tidak Disertakan?

Data asli penelitian bersumber dari **Badan Pusat Statistik (BPS)** dan tunduk pada ketentuan penggunaan data BPS. Data tidak disertakan langsung dalam repository ini.

---

## Cara Mendapatkan Data

### Data Panel CSV
Data diperoleh dari publikasi BPS:
- **BPS Provinsi Jawa Barat**: https://jabar.bps.go.id
- **BPS Nasional — IPM**: https://www.bps.go.id/indicator/26/413/1/indeks-pembangunan-manusia.html

Variabel yang digunakan dalam penelitian:

| Variabel | Satuan | Sumber |
|----------|--------|--------|
| IPM (Indeks Pembangunan Manusia) | Indeks (0–100) | BPS Jabar |
| Pengeluaran Riil per Kapita | Ribu Rp/tahun | BPS Jabar |
| Aspek Pendidikan (Indeks Pendidikan) | Indeks (0–100) | BPS Jabar |
| Jumlah Rumah Sakit | Unit | Dinas Kesehatan Jabar / BPS |
| Tingkat Pengangguran Terbuka (TPT) | Persen (%) | BPS Jabar |

### Data GeoJSON (Peta Administratif)
- **GADM (Global Administrative Areas)**: https://gadm.org/download_country.html — pilih Indonesia, Level 2 (Kabupaten/Kota)
- **Ina-Geoportal (BIG)**: https://tanahair.indonesia.go.id
- **Data Indonesia**: https://data.humdata.org/dataset/indonesia-administrative-boundary-polygons-lines-and-places

---

## Format Data yang Diperlukan

### File CSV

Data panel harus dalam format **long format** (setiap baris = 1 wilayah × 1 tahun):

```
WILAYAH,TAHUN,IPM,PENGELUARAN,PENDIDIKAN,RS,TPT
KOTA BANDUNG,2021,80.31,14200.5,78.2,25,7.12
KOTA BANDUNG,2022,81.05,14800.3,79.1,26,6.98
...
KABUPATEN GARUT,2021,66.85,9500.2,61.4,8,9.34
```

**Aturan penting:**
- Nama wilayah harus **konsisten** antara CSV dan GeoJSON (case-insensitive, app akan auto-uppercase)
- Tidak boleh ada baris duplikat (wilayah × tahun yang sama)
- Pemisah desimal menggunakan titik (`.`), bukan koma

### File GeoJSON

File `.geojson` harus mengandung kolom nama wilayah yang dapat di-match dengan CSV. Contoh properti GeoJSON yang valid:

```json
{
  "type": "Feature",
  "properties": {
    "KABKOT": "KOTA BANDUNG",
    "PROVINSI": "JAWA BARAT"
  },
  "geometry": { ... }
}
```

---

## Contoh Data Sample

Lihat file `sample/data_panel_sample.csv` untuk contoh format data yang benar (data fiktif, hanya untuk demonstrasi format).

---

## Wilayah dalam Penelitian Ini

Penelitian ini mencakup **27 kabupaten/kota di Provinsi Jawa Barat**, periode **2021–2024**:

| No | Wilayah | No | Wilayah |
|----|---------|--|----|
| 1 | Kab. Bogor | 15 | Kab. Indramayu |
| 2 | Kab. Sukabumi | 16 | Kab. Majalengka |
| 3 | Kab. Cianjur | 17 | Kab. Sumedang |
| 4 | Kab. Bandung | 18 | Kab. Cirebon |
| 5 | Kab. Garut | 19 | Kab. Kuningan |
| 6 | Kab. Tasikmalaya | 20 | Kab. Bekasi |
| 7 | Kab. Ciamis | 21 | Kab. Karawang |
| 8 | Kab. Kuningan | 22 | Kab. Purwakarta |
| 9 | Kab. Cirebon | 23 | Kota Bogor |
| 10 | Kab. Majalengka | 24 | Kota Sukabumi |
| 11 | Kab. Sumedang | 25 | Kota Bandung |
| 12 | Kab. Indramayu | 26 | Kota Cirebon |
| 13 | Kab. Subang | 27 | Kota Depok |
| 14 | Kab. Purwakarta | | |
