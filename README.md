# 🗺️ Spatial Panel HDI Analysis — West Java

> **Analisis Faktor-Faktor yang Memengaruhi Indeks Pembangunan Manusia (IPM) pada Kabupaten/Kota di Jawa Barat menggunakan Metode Spasial Data Panel Fixed Effect**

[![R](https://img.shields.io/badge/R-%3E%3D4.0-blue?logo=r)](https://www.r-project.org/)
[![Shiny](https://img.shields.io/badge/Shiny-Interactive%20App-brightgreen?logo=rstudio)](https://shiny.rstudio.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Status](https://img.shields.io/badge/Status-Published-success)]()

---

## 📖 Tentang Proyek

Aplikasi **R Shiny** interaktif untuk analisis ekonometrika spasial data panel, dikembangkan sebagai bagian dari penelitian skripsi di **Departemen Statistika, Fakultas Sains dan Matematika, Universitas Diponegoro (2026)**.

Penelitian ini menganalisis faktor-faktor yang memengaruhi **Indeks Pembangunan Manusia (IPM)** di **27 kabupaten/kota Jawa Barat** periode **2021–2024** menggunakan pendekatan **Spatial Autoregressive Fixed Effect Model (SAR FEM)**.

### 🎯 Hasil Utama
| Parameter | Nilai |
|-----------|-------|
| Model Terpilih | **SAR Fixed Effect Model** |
| R² (Within) | **98.99%** |
| Spatial Lag (δ) | **0.3344** (p < 0.05) |
| Variabel Dominan | **Aspek Pendidikan** (β = 2.4568) |

---

## ✨ Fitur Aplikasi

```
📊 Tab 1: Data & Bobot Spasial
   ├── Upload GeoJSON & Data Panel CSV
   ├── Visualisasi Peta Konektivitas Spasial
   └── Detail Struktur Ketetanggaan (Queen Contiguity)

📈 Tab 2: Statistik & Uji Prasyarat
   ├── Statistik Deskriptif
   ├── Uji Multikolinearitas (VIF)
   ├── Uji Global Moran's I
   ├── LM Test (SAR vs SEM)
   ├── Uji Chow, Hausman, Breusch-Pagan
   └── OLS Pooled Baseline

🔢 Tab 3: Estimasi Model Spasial
   ├── SAR (Spatial Autoregressive) & SEM (Spatial Error)
   ├── Fixed Effect & Random Effect
   ├── Koefisien, Parameter Spasial, AIC/BIC
   └── Likelihood Ratio Test

📉 Tab 4: Impact Measures
   ├── Direct Effect
   ├── Indirect Effect (Spillover)
   └── Total Effect

🔬 Tab 5: Diagnostik Residual
   ├── Uji Normalitas (Jarque-Bera)
   ├── Uji Homoskedastisitas (Breusch-Pagan)
   ├── Uji Independensi Spasial (Moran's I Residual)
   └── Q-Q Plot & Residual vs Fitted Plot
```

---

## 🚀 Cara Menjalankan Aplikasi

### 1. Prasyarat

Pastikan **R (≥ 4.0)** dan **RStudio** sudah terinstall di komputer Anda.

- Download R: https://cran.r-project.org/
- Download RStudio: https://posit.co/download/rstudio-desktop/

### 2. Clone Repository

```bash
git clone https://github.com/[USERNAME]/spatial-panel-hdi-westjava.git
cd spatial-panel-hdi-westjava
```

### 3. Install Package yang Dibutuhkan

Jalankan script instalasi di R/RStudio:

```r
source("requirements.R")
```

Atau install secara manual:

```r
install.packages(c(
  "shiny", "shinydashboard", "sf", "spdep",
  "plm", "splm", "DT", "dplyr", "ggplot2",
  "lmtest", "tseries", "car", "nortest"
))
```

### 4. Jalankan Aplikasi

```r
shiny::runApp("app.R")
```

Atau buka file `app.R` di RStudio dan klik tombol **"Run App"**.

---

## 📂 Struktur Repository

```
spatial-panel-hdi-westjava/
│
├── 📄 app.R                    # Aplikasi Shiny utama (UI + Server)
├── 📄 requirements.R           # Script instalasi package
├── 📄 README.md                # Dokumentasi proyek (file ini)
├── 📄 LICENSE                  # Lisensi MIT
├── 📄 .gitignore               # File yang diabaikan Git
│
├── 📁 R/
│   └── functions.R             # Fungsi-fungsi helper terpisah
│
├── 📁 data/
│   ├── README.md               # Panduan format data
│   └── sample/
│       ├── data_panel_sample.csv   # Contoh format data panel
│       └── jabar_sample.geojson    # Catatan: GeoJSON tidak disertakan*
│
└── 📁 docs/
    ├── methodology.md          # Penjelasan metodologi statistik
    └── user_guide.md           # Panduan penggunaan aplikasi
```

> **\*Catatan:** Data asli penelitian tidak disertakan dalam repository karena keterbatasan ukuran dan lisensi data BPS. Lihat `data/README.md` untuk panduan mendapatkan dan memformat data.

---

## 📋 Format Data yang Diperlukan

### File 1: Data Panel CSV

| Kolom | Tipe | Contoh | Keterangan |
|-------|------|--------|------------|
| `WILAYAH` | String | `KOTA BANDUNG` | Nama kabupaten/kota (UPPERCASE) |
| `TAHUN` | Integer | `2021` | Periode tahun |
| `IPM` | Numeric | `82.35` | Indeks Pembangunan Manusia |
| `PENGELUARAN` | Numeric | `14500.5` | Pengeluaran riil per kapita (ribu Rp) |
| `PENDIDIKAN` | Numeric | `78.2` | Indeks/aspek pendidikan |
| `RS` | Integer | `12` | Jumlah rumah sakit |
| `TPT` | Numeric | `7.5` | Tingkat Pengangguran Terbuka (%) |

### File 2: GeoJSON

- Format: `.geojson` atau `.json`
- Harus mengandung kolom nama wilayah yang cocok dengan CSV
- Sumber: BPS, Data Indonesia, atau GADM (https://gadm.org/)

---

## 🔬 Metodologi

### Alur Analisis

```
Data Panel + GeoJSON
        │
        ▼
Matriks Bobot Spasial (Queen Contiguity, W)
        │
        ▼
Uji Global Moran's I → Ada autokorelasi spasial?
        │ Ya
        ▼
Pemilihan Model Panel:
  ├── Uji Chow (FEM vs CEM)
  ├── Uji Hausman (FEM vs REM)
  └── Uji Breusch-Pagan (CEM vs REM)
        │
        ▼
Diagnostik Spasial:
  ├── LM Test Spatial Lag → SAR?
  └── LM Test Spatial Error → SEM?
        │
        ▼
Estimasi Model Terpilih (Maximum Likelihood)
        │
        ▼
Dekomposisi Impact Measures (Direct/Indirect/Total)
        │
        ▼
Uji Asumsi Residual (Normalitas, Homoskedastisitas, Independensi)
```

### Model Utama: SAR Fixed Effect

$$Y_{it} = \delta W Y_{it} + X_{it}\beta + \mu_i + \varepsilon_{it}$$

Di mana:
- $Y_{it}$ = IPM wilayah *i* pada periode *t*
- $\delta$ = Parameter spasial lag (Rho)
- $W$ = Matriks pembobot spasial (Queen Contiguity)
- $X_{it}$ = Variabel independen
- $\mu_i$ = Fixed effect individu
- $\varepsilon_{it}$ = Error term

Lihat [docs/methodology.md](docs/methodology.md) untuk penjelasan lengkap.

---

## 📦 Package R yang Digunakan

| Package | Fungsi |
|---------|--------|
| `shiny` | Framework web app interaktif |
| `shinydashboard` | Layout dashboard |
| `sf` | Membaca dan manipulasi data spasial (GeoJSON) |
| `spdep` | Matriks bobot spasial, Moran's I, `poly2nb` |
| `plm` | Model regresi data panel |
| `splm` | Model spasial panel (`spml`, `slmtest`) |
| `DT` | Tabel interaktif |
| `dplyr` | Manipulasi data |
| `ggplot2` | Visualisasi |
| `lmtest` | Uji Breusch-Pagan (`bptest`) |
| `tseries` | Uji Jarque-Bera |
| `car` | Uji VIF |
| `nortest` | Uji normalitas |

---

## 📚 Referensi

- Anselin, L. (1988). *Spatial Econometrics: Methods and Models*. Kluwer Academic Publishers.
- Elhorst, J. P. (2014). *Spatial Econometrics: From Cross-Sectional Data to Spatial Panels*. Springer.
- Capello, R. (2015). *Regional Economics* (2nd ed.). Routledge.
- BPS Provinsi Jawa Barat (2024). *Indeks Pembangunan Manusia Jawa Barat*.

---

## 👤 Penulis

**Muhammad Rafli Azizan**  
NIM: 24050121140183  
Departemen Statistika, Fakultas Sains dan Matematika  
Universitas Diponegoro, Semarang — 2026

**Pembimbing:**
- Dr. Yuciana Wilandari, S.Si., M.Si. (Pembimbing I)
- Sugito, S.Si., M.Si. (Pembimbing II)

---

## 📄 Lisensi

Proyek ini dilisensikan di bawah [MIT License](LICENSE).

Kode dapat digunakan bebas untuk keperluan pendidikan dan penelitian dengan menyertakan atribusi kepada penulis.

---

## 🙏 Sitasi

Jika Anda menggunakan kode atau metodologi dari repository ini dalam penelitian Anda, harap sitasi sebagai berikut:

```
Azizan, M. R. (2026). Analisis Faktor-Faktor yang Memengaruhi IPM pada 
Kabupaten/Kota di Jawa Barat dengan Metode Spasial Data Panel Fixed Effect 
[Skripsi, Universitas Diponegoro]. GitHub. 
https://github.com/bangjijan/spatial-panel-hdi-westjava
```

---

<p align="center">⭐ Jika repository ini membantu, berikan bintang ya!</p>
