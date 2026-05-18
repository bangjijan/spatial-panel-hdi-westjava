# =============================================================================
# requirements.R
# Script instalasi semua package R yang dibutuhkan
#
# Cara pakai: jalankan script ini SEKALI sebelum menjalankan app.R
#   source("requirements.R")
# =============================================================================

required_packages <- c(
  "shiny",          # Framework Shiny web app
  "shinydashboard", # Layout dashboard
  "sf",             # Simple Features — baca & manipulasi GeoJSON/shapefile
  "spdep",          # Spatial dependence: poly2nb, nb2listw, moran.test
  "plm",            # Panel Linear Models: plm, pdata.frame, phtest, pFtest
  "splm",           # Spatial Panel Models: spml, slmtest, impacts
  "DT",             # DataTables — tabel interaktif di Shiny
  "dplyr",          # Data manipulation
  "ggplot2",        # Visualisasi (opsional, untuk pengembangan)
  "lmtest",         # Breusch-Pagan test: bptest
  "tseries",        # Jarque-Bera test: jarque.bera.test
  "car",            # Variance Inflation Factor: vif
  "nortest"         # Additional normality tests
)

# Cek dan install package yang belum terinstall
new_packages <- required_packages[
  !(required_packages %in% installed.packages()[, "Package"])
]

if (length(new_packages) > 0) {
  cat("Menginstall", length(new_packages), "package baru:\n")
  cat(paste(" -", new_packages, collapse = "\n"), "\n\n")
  install.packages(new_packages, dependencies = TRUE)
} else {
  cat("✅ Semua package sudah terinstall!\n")
}

# Verifikasi
cat("\nVerifikasi instalasi:\n")
for (pkg in required_packages) {
  status <- if (requireNamespace(pkg, quietly = TRUE)) "✅" else "❌"
  cat(sprintf("  %s %s\n", status, pkg))
}
cat("\nJalankan app dengan: shiny::runApp('app.R')\n")
