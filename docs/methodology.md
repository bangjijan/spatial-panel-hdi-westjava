# 📐 Metodologi Statistik

Dokumen ini menjelaskan metodologi statistik yang digunakan dalam analisis spasial data panel IPM Jawa Barat.

---

## 1. Matriks Pembobot Spasial (W)

Digunakan **Queen Contiguity**: dua wilayah dianggap bertetangga jika berbagi sisi atau sudut batas administratif.

$$w_{ij} = \begin{cases} 1 & \text{jika wilayah } i \text{ dan } j \text{ bertetangga} \\ 0 & \text{lainnya} \end{cases}$$

Matriks W distandarisasi per baris (row-standardized) sehingga setiap baris berjumlah 1.

---

## 2. Uji Moran's I

Mengukur tingkat autokorelasi spasial global pada variabel Y.

$$I = \frac{n}{\sum_i \sum_j w_{ij}} \cdot \frac{\sum_i \sum_j w_{ij}(y_i - \bar{y})(y_j - \bar{y})}{\sum_i (y_i - \bar{y})^2}$$

- **I > 0**: autokorelasi spasial positif (wilayah serupa cenderung berdekatan)
- **I ≈ 0**: tidak ada autokorelasi
- **I < 0**: autokorelasi spasial negatif

---

## 3. Model Regresi Data Panel

### Common Effect Model (CEM / Pooled OLS)
$$Y_{it} = \alpha + X_{it}\beta + \varepsilon_{it}$$

### Fixed Effect Model (FEM / Within)
$$Y_{it} = \mu_i + X_{it}\beta + \varepsilon_{it}$$
Dimana $\mu_i$ adalah efek individu yang tidak teramati dan konstan terhadap waktu.

### Random Effect Model (REM)
$$Y_{it} = \alpha + X_{it}\beta + u_i + \varepsilon_{it}, \quad u_i \sim N(0, \sigma_u^2)$$

---

## 4. Trilogy Test (Pemilihan Model Panel)

| Uji | Hipotesis | Keputusan |
|-----|-----------|-----------|
| **Uji Chow** | H₀: CEM; H₁: FEM | Tolak H₀ → pilih FEM |
| **Uji Hausman** | H₀: REM; H₁: FEM | Tolak H₀ → pilih FEM |
| **Uji Breusch-Pagan** | H₀: CEM; H₁: REM | Tolak H₀ → pilih REM |

---

## 5. Uji Lagrange Multiplier (LM Test)

Memilih antara model SAR dan SEM:

- **LM-Lag** (SAR): uji apakah ada spatial lag yang signifikan pada Y
- **LM-Error** (SEM): uji apakah ada spatial error yang signifikan

---

## 6. Model Spasial Panel

### Spatial Autoregressive Model (SAR-FEM)

$$Y_{it} = \delta W Y_{it} + X_{it}\beta + \mu_i + \varepsilon_{it}$$

- $\delta$: parameter spatial lag (Rho) — mengukur besarnya dependensi spasial
- $W$: matriks pembobot spasial
- $\mu_i$: fixed effect individu
- $\varepsilon_{it} \sim N(0, \sigma^2 I)$

### Spatial Error Model (SEM-FEM)

$$Y_{it} = X_{it}\beta + \mu_i + u_{it}$$
$$u_{it} = \lambda W u_{it} + \varepsilon_{it}$$

- $\lambda$: parameter spatial error — mengukur autokorelasi di residual

---

## 7. Estimasi Maximum Likelihood (ML)

Parameter model spasial diestimasi dengan **Maximum Likelihood**. Fungsi log-likelihood untuk SAR-FEM:

$$\ln L = -\frac{nT}{2}\ln(2\pi\sigma^2) + T\ln|I_n - \delta W| - \frac{1}{2\sigma^2}\varepsilon^T\varepsilon$$

dimana $\varepsilon = (I_{nT} - \delta(I_T \otimes W))Y - X\hat{\beta}$

---

## 8. Impact Measures (Dekomposisi Efek Spasial)

Khusus untuk model SAR, efek suatu variabel $X_k$ terhadap $Y$ diuraikan menjadi:

$$\frac{\partial Y}{\partial X_k} = (I_n - \delta W)^{-1}\beta_k$$

| Efek | Definisi | Interpretasi |
|------|----------|--------------|
| **Direct Effect** | Diagonal rata-rata matriks $\frac{\partial Y}{\partial X_k}$ | Pengaruh $X_k$ terhadap $Y$ di wilayah yang sama |
| **Indirect Effect** | Off-diagonal rata-rata | Pengaruh $X_k$ terhadap $Y$ di wilayah tetangga (spillover) |
| **Total Effect** | Direct + Indirect | Total pengaruh agregat |

---

## 9. Goodness of Fit

### Within R² (untuk FEM)

$$R^2_{within} = 1 - \frac{RSS}{\text{Within TSS}}$$

dimana Within TSS $= \sum_i \sum_t (y_{it} - \bar{y}_i)^2$ menggunakan deviasi dari rata-rata individu.

### Akaike Information Criterion (AIC)

$$AIC = -2\ln L + 2k$$

### Bayesian Information Criterion (BIC)

$$BIC = -2\ln L + k\ln(nT)$$

---

## 10. Uji Asumsi Residual

| Uji | Asumsi | Package R |
|-----|--------|-----------|
| Jarque-Bera | Normalitas residual | `tseries` |
| Breusch-Pagan | Homoskedastisitas | `lmtest` |
| Moran's I (residual) | Independensi spasial residual | `spdep` |
| VIF | Tidak ada multikolinearitas | `car` |

---

## Referensi

- Anselin, L. (1988). *Spatial Econometrics: Methods and Models*. Kluwer.
- Elhorst, J. P. (2014). *Spatial Econometrics: From Cross-Sectional Data to Spatial Panels*. Springer.
- LeSage, J. & Pace, R. K. (2009). *Introduction to Spatial Econometrics*. CRC Press.
- Millo, G. & Piras, G. (2012). splm: Spatial Panel Data Models in R. *Journal of Statistical Software*, 47(1).
