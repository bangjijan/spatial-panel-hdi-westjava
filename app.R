# =============================================================================
# SPATIAL PANEL DATA ANALYSIS — R SHINY APPLICATION
# =============================================================================
# Judul  : Analisis Faktor-Faktor yang Memengaruhi IPM
#          pada Kabupaten/Kota di Jawa Barat
#          dengan Metode Spasial Data Panel Fixed Effect
#
# Penulis: Muhammad Rafli Azizan (NIM: 24050121140183)
# Prodi  : Departemen Statistika, FSM, Universitas Diponegoro
# Tahun  : 2026
# =============================================================================

# --- LOAD LIBRARIES ---
library(shiny)
library(shinydashboard)
library(sf)
library(spdep)
library(plm)
library(splm)
library(DT)
library(dplyr)
library(ggplot2)
library(lmtest)
library(tseries)
library(car)
library(nortest)

# --- SOURCE HELPER FUNCTIONS ---
source("R/functions.R")

# =============================================================================
# UI
# =============================================================================
ui <- dashboardPage(
  skin = "red",
  dashboardHeader(title = "Spasial Data Panel"),

  dashboardSidebar(
    sidebarMenu(
      menuItem("1. Data & Bobot",         tabName = "tab_data",      icon = icon("database")),
      menuItem("2. Statistik & Prasyarat",tabName = "tab_prasyarat", icon = icon("chart-bar")),
      menuItem("3. Estimasi Model",       tabName = "tab_estimasi",  icon = icon("calculator")),
      menuItem("4. Dampak (Impacts)",     tabName = "tab_impact",    icon = icon("arrows-alt")),
      menuItem("5. Diagnostik Residual",  tabName = "tab_diagnostik",icon = icon("stethoscope"))
    )
  ),

  dashboardBody(
    tabItems(

      # -----------------------------------------------------------------------
      # TAB 1: DATA & BOBOT SPASIAL
      # -----------------------------------------------------------------------
      tabItem(tabName = "tab_data",
        fluidRow(
          box(title = "Upload Data", status = "primary", solidHeader = TRUE, width = 4,
            fileInput("geo_file", "1. Upload GeoJSON (.geojson)", accept = c(".geojson", ".json")),
            fileInput("csv_file", "2. Upload Data Panel (.csv)",  accept = ".csv"),
            uiOutput("ui_keys"),
            uiOutput("ui_time_merge"),
            actionButton("btn_merge", "Gabungkan Data (Auto-Clean)", class = "btn-primary btn-block")
          ),
          box(title = "Info Data", status = "primary", width = 8,
            verbatimTextOutput("out_data_info"),
            DTOutput("tbl_preview")
          )
        ),
        fluidRow(
          box(title = "Visualisasi Peta", width = 12,
            plotOutput("plot_map", height = "400px"))
        ),
        fluidRow(
          box(title = "Detail Struktur Ketetanggaan",
            status = "info", width = 12,
            DTOutput("tbl_neighbors"))
        )
      ),

      # -----------------------------------------------------------------------
      # TAB 2: STATISTIK & UJI PRASYARAT
      # -----------------------------------------------------------------------
      tabItem(tabName = "tab_prasyarat",
        fluidRow(
          box(title = "Pilih Variabel", status = "warning", width = 12,
            fluidRow(
              column(4, uiOutput("ui_y")),
              column(4, uiOutput("ui_x")),
              column(4, uiOutput("ui_time_var"))
            )
          )
        ),
        fluidRow(
          box(title = "Statistik Deskriptif", width = 12,
            tableOutput("tbl_deskriptif"))
        ),
        fluidRow(
          box(title = "Uji Multikolinieritas (VIF)", width = 6,
            tableOutput("tbl_vif")),
          box(title = "Uji Moran's I Global (Y)", width = 6,
            verbatimTextOutput("out_moran_global"))
        ),
        fluidRow(
          box(title = "LM Test (Pemilihan Model)",    width = 6, verbatimTextOutput("out_lm")),
          box(title = "Hausman Test (Pemilihan Efek)",width = 6, verbatimTextOutput("out_hausman")),
          box(title = "Uji Chow (FEM vs CEM)",        width = 6, verbatimTextOutput("out_chow")),
          box(title = "Uji Breusch-Pagan (CEM vs REM)",width = 6, verbatimTextOutput("out_bp_lm"))
        ),
        fluidRow(
          box(title = "OLS Pooled (Baseline)", width = 12,
            tableOutput("tbl_ols_pooled"))
        )
      ),

      # -----------------------------------------------------------------------
      # TAB 3: ESTIMASI MODEL
      # -----------------------------------------------------------------------
      tabItem(tabName = "tab_estimasi",
        fluidRow(
          box(title = "Konfigurasi Estimasi", status = "danger", solidHeader = TRUE, width = 4,
            selectInput("model_pick", "Model:",
              c("SAR (Spatial Lag)" = "sar", "SEM (Spatial Error)" = "sem")),
            selectInput("effect_pick", "Efek:",
              c("Fixed Effect" = "fixed", "Random Effect" = "random")),
            actionButton("btn_estimate", "ESTIMASI MODEL",
              class = "btn-danger btn-lg btn-block")
          ),
          box(title = "Hasil Estimasi", status = "primary", width = 8,
            tabsetPanel(
              tabPanel("Koefisien", tableOutput("tbl_coef")),
              tabPanel("Spasial",   tableOutput("tbl_spatial")),
              tabPanel("Fit & LR Test",
                tableOutput("tbl_gof"),
                hr(),
                verbatimTextOutput("out_lr_wald")
              )
            )
          )
        )
      ),

      # -----------------------------------------------------------------------
      # TAB 4: IMPACT MEASURES
      # -----------------------------------------------------------------------
      tabItem(tabName = "tab_impact",
        fluidRow(
          box(title = "Impact Measures (Direct/Indirect/Total)", width = 12,
            helpText("Hanya valid untuk model SAR. Pada SEM, Indirect Effect = 0."),
            actionButton("btn_impact", "Hitung Dampak Spasial", class = "btn-warning"),
            hr(),
            verbatimTextOutput("out_impacts")
          )
        )
      ),

      # -----------------------------------------------------------------------
      # TAB 5: DIAGNOSTIK RESIDUAL
      # -----------------------------------------------------------------------
      tabItem(tabName = "tab_diagnostik",
        fluidRow(
          box(title = "Normalitas (Jarque-Bera)",       width = 6, verbatimTextOutput("out_jb")),
          box(title = "Homoskedastisitas (Breusch-Pagan)", width = 6, verbatimTextOutput("out_bp"))
        ),
        fluidRow(
          box(title = "Independensi Spasial (Moran Residual)", width = 12,
            verbatimTextOutput("out_moran_resid"))
        ),
        fluidRow(
          box(title = "Plot Residual", width = 12,
            plotOutput("plot_qq_resid"))
        )
      )
    )
  )
)

# =============================================================================
# SERVER
# =============================================================================
server <- function(input, output, session) {

  options(shiny.maxRequestSize = 10 * 1024^2)

  # Reactive values untuk menyimpan state aplikasi
  rv <- reactiveValues(
    merged       = NULL,
    listw        = NULL,
    fit_res      = NULL,
    fit_obj      = NULL,
    ols_fit      = NULL,
    region_order = NULL,
    N_regions    = NULL,
    T_periods    = NULL,
    id_col       = NULL,
    time_col     = NULL
  )

  # ---------------------------------------------------------------------------
  # MERGE DATA (GeoJSON + CSV)
  # ---------------------------------------------------------------------------
  observeEvent(input$btn_merge, {
    req(input$geo_file, input$csv_file, input$key_geo, input$key_csv, input$time_col_merge)

    tryCatch({
      geo <- st_read(input$geo_file$datapath, quiet = TRUE)
      csv <- read.csv(input$csv_file$datapath, stringsAsFactors = FALSE)

      # Standardisasi key kolom
      geo[[input$key_geo]] <- trimws(toupper(as.character(geo[[input$key_geo]])))
      csv[[input$key_csv]] <- trimws(toupper(as.character(csv[[input$key_csv]])))

      # Merge data
      merged <- merge(geo, csv,
        by.x = input$key_geo, by.y = input$key_csv,
        all.x = FALSE, all.y = FALSE
      )
      if (nrow(merged) == 0) stop("Data gabungan kosong! Cek nama kolom wilayah.")

      rv$id_col   <- input$key_geo
      rv$time_col <- input$time_col_merge

      # Hapus duplikat
      df_check <- st_set_geometry(merged, NULL)
      is_dup <- duplicated(data.frame(
        id   = df_check[[input$key_geo]],
        time = df_check[[input$time_col_merge]]
      ))
      if (sum(is_dup) > 0) {
        merged <- merged[!is_dup, ]
        showNotification(paste("Dihapus", sum(is_dup), "baris duplikat."), type = "warning")
      }

      rv$merged <- merged

      # Urutan region yang konsisten
      unique_regions <- sort(unique(df_check[[input$key_geo]]))
      rv$region_order <- unique_regions
      rv$N_regions    <- length(unique_regions)
      rv$T_periods    <- length(unique(df_check[[input$time_col_merge]]))

      # Buat spatial weight matrix (Queen Contiguity)
      merged_ordered <- merged[order(merged[[input$key_geo]]), ]
      unique_geo     <- merged_ordered[!duplicated(merged_ordered[[input$key_geo]]), ]

      if (!identical(unique_geo[[input$key_geo]], rv$region_order)) {
        unique_geo <- unique_geo[match(rv$region_order, unique_geo[[input$key_geo]]), ]
      }

      if (any(st_is_empty(unique_geo))) stop("Ada geometri kosong di peta!")

      nb <- poly2nb(unique_geo, queen = TRUE)
      if (any(card(nb) == 0)) {
        showNotification(
          "Ada wilayah tanpa tetangga (island problem). Zero policy diaktifkan.",
          type = "warning"
        )
      }
      rv$listw <- nb2listw(nb, style = "W", zero.policy = TRUE)

      showNotification(
        paste0("✅ Data Berhasil! N=", rv$N_regions, ", T=", rv$T_periods,
               ", Total obs=", nrow(merged)),
        type = "message"
      )

    }, error = function(e) showNotification(paste("Error Merge:", e$message), type = "error"))
  })

  # ---------------------------------------------------------------------------
  # UI DINAMIS
  # ---------------------------------------------------------------------------
  output$ui_keys <- renderUI({
    req(input$geo_file, input$csv_file)
    geo <- st_read(input$geo_file$datapath, quiet = TRUE)
    csv <- read.csv(input$csv_file$datapath, nrows = 2)
    fluidRow(
      column(6, selectInput("key_geo", "Key Peta (Wilayah):", names(geo))),
      column(6, selectInput("key_csv", "Key CSV (Wilayah):",  names(csv)))
    )
  })

  output$ui_time_merge <- renderUI({
    req(input$csv_file)
    csv <- read.csv(input$csv_file$datapath, nrows = 2)
    selectInput("time_col_merge", "Pilih Kolom TAHUN:", choices = names(csv))
  })

  output$ui_y <- renderUI({
    req(rv$merged)
    selectInput("col_y", "Variabel Y (Dependen):",
      names(st_set_geometry(rv$merged, NULL)))
  })

  output$ui_x <- renderUI({
    req(rv$merged)
    selectInput("col_x", "Variabel X (Independen):",
      names(st_set_geometry(rv$merged, NULL)), multiple = TRUE)
  })

  output$ui_time_var <- renderUI({
    req(rv$merged, rv$time_col)
    selectInput("col_time", "Variabel Tahun:",
      names(st_set_geometry(rv$merged, NULL)), selected = rv$time_col)
  })

  # ---------------------------------------------------------------------------
  # OUTPUT TAB 1
  # ---------------------------------------------------------------------------
  output$out_data_info <- renderPrint({
    req(rv$merged, rv$N_regions, rv$T_periods)
    cat("Jumlah Wilayah (N)  :", rv$N_regions, "\n")
    cat("Jumlah Periode (T)  :", rv$T_periods, "\n")
    cat("Total Observasi (NxT):", nrow(rv$merged), "\n")
    cat("Urutan wilayah (5 pertama):",
      paste(head(rv$region_order, 5), collapse = ", "), "...\n")
  })

  output$tbl_preview <- renderDT({
    req(rv$merged)
    st_set_geometry(rv$merged, NULL)
  }, options = list(scrollX = TRUE, pageLength = 5))

  output$tbl_neighbors <- renderDT({
    req(rv$listw, rv$region_order)
    nb <- rv$listw$neighbours
    data.frame(
      No              = seq_along(rv$region_order),
      Wilayah         = rv$region_order,
      Jumlah_Tetangga = sapply(nb, length),
      Daftar_Tetangga = sapply(seq_along(nb), function(i) {
        if (length(nb[[i]]) > 0)
          paste(rv$region_order[nb[[i]]], collapse = ", ")
        else
          "Tidak ada (island)"
      })
    )
  }, options = list(scrollX = TRUE, pageLength = 10))

  output$plot_map <- renderPlot({
    req(rv$merged, rv$region_order, rv$listw)
    merged_ordered <- rv$merged[order(rv$merged[[rv$id_col]]), ]
    unique_geo     <- merged_ordered[!duplicated(merged_ordered[[rv$id_col]]), ]
    unique_geo     <- unique_geo[match(rv$region_order, unique_geo[[rv$id_col]]), ]

    suppressWarnings({
      coords <- st_coordinates(st_centroid(unique_geo))
    })

    plot(st_geometry(unique_geo), col = "#f0f0f0", border = "gray40",
      main = "Peta Konektivitas Spasial (Queen Contiguity)")
    plot(rv$listw, coords, add = TRUE, col = "red", pch = 19, cex = 0.6)
  })

  # ---------------------------------------------------------------------------
  # FUNGSI PERSIAPAN DATA
  # ---------------------------------------------------------------------------
  prepare_clean_df <- reactive({
    req(rv$merged, input$col_y, input$col_x, input$col_time, rv$id_col)

    df        <- st_set_geometry(rv$merged, NULL)
    cols_need <- c(rv$id_col, input$col_time, input$col_y, input$col_x)
    df_subset <- df[, cols_need, drop = FALSE]

    # Konversi ke numerik (handle koma sebagai desimal)
    for (v in c(input$col_y, input$col_x)) {
      if (is.character(df_subset[[v]]))
        df_subset[[v]] <- gsub(",", ".", df_subset[[v]])
      df_subset[[v]] <- suppressWarnings(as.numeric(df_subset[[v]]))
    }

    df_clean <- na.omit(df_subset)
    if (nrow(df_clean) == 0) stop("Semua data NA! Cek format angka di CSV.")

    df_clean <- df_clean[order(df_clean[[rv$id_col]], df_clean[[input$col_time]]), ]
    pdata    <- pdata.frame(df_clean, index = c(rv$id_col, input$col_time))

    list(df = df_clean, pdata = pdata)
  })

  # ---------------------------------------------------------------------------
  # OUTPUT TAB 2: PRASYARAT
  # ---------------------------------------------------------------------------
  output$tbl_deskriptif <- renderTable({
    data_obj <- prepare_clean_df()
    cols     <- c(input$col_y, input$col_x)
    stats    <- do.call(rbind, lapply(data_obj$df[, cols, drop = FALSE], function(x) {
      data.frame(
        Mean   = mean(x, na.rm = TRUE),
        Median = median(x, na.rm = TRUE),
        Min    = min(x, na.rm = TRUE),
        Max    = max(x, na.rm = TRUE),
        SD     = sd(x, na.rm = TRUE)
      )
    }))
    stats$Variabel <- rownames(stats)
    stats[, c(6, 1, 2, 3, 4, 5)]
  })

  output$tbl_vif <- renderTable({
    req(input$col_x)
    if (length(input$col_x) < 2)
      return(data.frame(Info = "Butuh minimal 2 variabel X untuk menghitung VIF"))

    data_obj <- prepare_clean_df()
    form     <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))
    vif_val  <- tryCatch(vif(lm(form, data = data_obj$df)), error = function(e) NULL)

    if (is.null(vif_val))
      return(data.frame(Info = "VIF gagal — kemungkinan ada korelasi sempurna"))
    data.frame(Variabel = names(vif_val), VIF = as.numeric(vif_val))
  })

  output$out_moran_global <- renderPrint({
    req(rv$listw, rv$region_order, rv$id_col)
    data_obj <- prepare_clean_df()
    df       <- data_obj$df

    y_agg  <- aggregate(df[[input$col_y]],
      by = list(Region = df[[rv$id_col]]), FUN = mean, na.rm = TRUE)
    names(y_agg) <- c("Region", "Y_Mean")

    y_vec  <- y_agg$Y_Mean[match(rv$region_order, y_agg$Region)]
    na_cnt <- sum(is.na(y_vec))

    if (na_cnt > 0) {
      cat("WARNING:", na_cnt, "wilayah tanpa data Y.\n\n")
      valid_idx    <- !is.na(y_vec)
      listw_subset <- subset(rv$listw, subset = valid_idx, zero.policy = TRUE)
      print(moran.test(y_vec[valid_idx], listw_subset, zero.policy = TRUE))
    } else {
      cat("Moran Global Test — N =", length(y_vec), "\n\n")
      print(moran.test(y_vec, rv$listw, zero.policy = TRUE))
    }
  })

  output$out_lm <- renderPrint({
    req(rv$listw)
    data_obj <- prepare_clean_df()
    form     <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))

    cat("LM Test for Spatial Lag (SAR):\n")
    print(slmtest(form, data = data_obj$pdata, listw = rv$listw,
      test = "lml", model = "within"))

    cat("\n\nLM Test for Spatial Error (SEM):\n")
    print(slmtest(form, data = data_obj$pdata, listw = rv$listw,
      test = "lme", model = "within"))
  })

  output$out_hausman <- renderPrint({
    data_obj <- prepare_clean_df()
    form     <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))
    fe_model <- plm(form, data = data_obj$pdata, model = "within")
    re_model <- plm(form, data = data_obj$pdata, model = "random")
    phtest(fe_model, re_model)
  })

  output$out_chow <- renderPrint({
    req(input$col_y, input$col_x)
    data_obj <- prepare_clean_df()
    form     <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))
    pooled   <- plm(form, data = data_obj$pdata, model = "pooling")
    within   <- plm(form, data = data_obj$pdata, model = "within")
    cat("Uji Chow (Fixed Effect vs Common Effect):\n\n")
    print(pFtest(within, pooled))
  })

  output$out_bp_lm <- renderPrint({
    req(input$col_y, input$col_x)
    data_obj <- prepare_clean_df()
    form     <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))
    cat("Breusch-Pagan LM Test (Random Effects):\n\n")
    print(plmtest(form, data = data_obj$pdata, type = "bp"))
  })

  output$tbl_ols_pooled <- renderTable({
    req(input$col_y, input$col_x)
    data_obj  <- prepare_clean_df()
    form      <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))
    ols_model <- plm(form, data = data_obj$pdata, model = "pooling")
    summ      <- summary(ols_model)
    ct        <- summ$coefficients
    data.frame(
      Variabel  = rownames(ct),
      Koefisien = ct[, 1],
      Std_Error = ct[, 2],
      t_stat    = ct[, 3],
      p_value   = ct[, 4]
    )
  })

  # ---------------------------------------------------------------------------
  # OUTPUT TAB 3: ESTIMASI MODEL SPASIAL
  # ---------------------------------------------------------------------------
  observeEvent(input$btn_estimate, {
    req(rv$listw)
    data_obj <- prepare_clean_df()
    form     <- as.formula(paste(input$col_y, "~", paste(input$col_x, collapse = "+")))
    is_sar   <- (input$model_pick == "sar")
    eff      <- if (input$effect_pick == "fixed") "within" else "random"

    tryCatch({
      fit <- spml(
        formula       = form,
        data          = data_obj$pdata,
        listw         = rv$listw,
        model         = eff,
        effect        = "individual",
        lag           = is_sar,
        spatial.error = if (is_sar) "none" else "b"
      )

      rv$ols_fit <- plm(form, data = data_obj$pdata, model = eff, effect = "individual")
      rv$fit_res <- extract_splm_results(fit, input$model_pick, data_obj$pdata, input$col_y)
      rv$fit_obj <- fit

      showNotification("✅ Estimasi Berhasil!", type = "message")

    }, error = function(e) {
      showNotification(paste("Error Estimasi:", e$message), type = "error")
    })
  })

  output$tbl_coef <- renderTable({
    req(rv$fit_res)
    res <- rv$fit_res
    data.frame(
      Variabel  = names(res$beta),
      Koefisien = res$beta,
      Std.Error = res$beta_se,
      P.Value   = res$beta_pval,
      Sig       = ifelse(res$beta_pval < 0.001, "***",
                  ifelse(res$beta_pval < 0.01,  "**",
                  ifelse(res$beta_pval < 0.05,  "*",
                  ifelse(res$beta_pval < 0.1,   ".",  ""))))
    )
  }, digits = 4)

  output$tbl_spatial <- renderTable({
    req(rv$fit_res)
    res <- rv$fit_res
    data.frame(
      Parameter = res$spatial_type,
      Koefisien = res$spatial_param,
      Std.Error = res$spatial_se,
      P.Value   = res$spatial_pval,
      Sig       = ifelse(!is.na(res$spatial_pval) && res$spatial_pval < 0.05, "*", "")
    )
  }, digits = 4)

  output$tbl_gof <- renderTable({
    req(rv$fit_res)
    data.frame(
      Indikator = c("R² (Within)", "R² (Overall — Referensi)", "AIC", "BIC", "Log-Likelihood"),
      Nilai     = c(rv$fit_res$r2_within, rv$fit_res$r2_overall,
                    rv$fit_res$aic, rv$fit_res$bic, rv$fit_res$loglik)
    )
  }, digits = 4)

  output$out_lr_wald <- renderPrint({
    req(rv$fit_res, rv$ols_fit)
    ll_spat <- rv$fit_res$loglik
    ll_ols  <- calculate_plm_loglik(rv$ols_fit)

    cat("Log-Likelihood Values:\n")
    cat("  Spatial Model :", ifelse(is.na(ll_spat), "NA", round(ll_spat, 4)), "\n")
    cat("  OLS Model     :", ifelse(is.na(ll_ols),  "NA", round(ll_ols,  4)), "\n\n")

    if (!is.na(ll_ols) && !is.na(ll_spat)) {
      lr_stat <- 2 * (ll_spat - ll_ols)
      lr_p    <- pchisq(lr_stat, df = 1, lower.tail = FALSE)
      cat("Likelihood Ratio Test (Spatial vs Non-Spatial):\n")
      cat("  LR Statistic :", round(lr_stat, 4), "\n")
      cat("  P-Value      :", format.pval(lr_p), "\n")
      cat("  Kesimpulan   :",
        ifelse(lr_p < 0.05,
          "Model spasial LEBIH BAIK (tolak H0)",
          "Tidak ada perbedaan signifikan"), "\n")
    } else {
      cat("LR Test tidak tersedia. Gunakan AIC/BIC untuk perbandingan model.\n")
    }
  })

  # ---------------------------------------------------------------------------
  # OUTPUT TAB 4: IMPACT MEASURES
  # ---------------------------------------------------------------------------
  observeEvent(input$btn_impact, {
    output$out_impacts <- renderPrint({
      req(rv$fit_obj, rv$listw, rv$T_periods)

      if (input$model_pick == "sem") {
        cat("Model SEM: Tidak ada Direct/Indirect Effect.\n")
        cat("SEM hanya menangkap autokorelasi spasial di error term (Lambda).\n")
      } else {
        tryCatch({
          cat("Menghitung Spatial Impacts (Direct, Indirect, Total)...\n")
          cat("N =", rv$N_regions, ", T =", rv$T_periods, "\n\n")
          imp <- impacts(rv$fit_obj, listw = rv$listw, time = rv$T_periods, R = 100)
          print(summary(imp, zstats = TRUE))
        }, error = function(e) {
          cat("ERROR saat hitung impact:\n", e$message, "\n\n")
          cat("Pastikan model yang diestimasi adalah SAR.\n")
        })
      }
    })
  })

  # ---------------------------------------------------------------------------
  # OUTPUT TAB 5: DIAGNOSTIK RESIDUAL
  # ---------------------------------------------------------------------------
  output$out_jb <- renderPrint({
    req(rv$fit_res)
    resid <- rv$fit_res$resid
    n     <- length(resid)
    m     <- mean(resid)
    skew  <- sum((resid - m)^3 / n) / (sum((resid - m)^2 / n))^(3/2)
    kurt  <- sum((resid - m)^4 / n) / (sum((resid - m)^2 / n))^2

    cat("=== UJI NORMALITAS (JARQUE-BERA) ===\n\n")
    cat("Skewness :", round(skew, 4), "\n")
    cat("Kurtosis :", round(kurt, 4), "\n\n")
    print(jarque.bera.test(resid))
  })

  output$out_bp <- renderPrint({
    req(rv$fit_res)
    resid  <- rv$fit_res$resid
    fitted <- rv$fit_res$fitted

    if (length(resid) > 10 && length(fitted) > 10) {
      tryCatch(
        print(bptest(lm(resid ~ fitted))),
        error = function(e) cat("BP Test Error:", e$message)
      )
    } else {
      cat("Data terlalu sedikit untuk BP Test (butuh > 10 obs)")
    }
  })

  output$out_moran_resid <- renderPrint({
    req(rv$fit_res, rv$listw, rv$region_order, rv$id_col)
    resid <- rv$fit_res$resid

    tryCatch({
      model_data <- rv$fit_res$obj$model
      req(!is.null(model_data))

      idx    <- if (inherits(model_data, "pdata.frame")) index(model_data)
                else attr(model_data, "index")
      idx_id <- as.character(idx[[1]])

      resid_df  <- data.frame(Region = idx_id, Resid = resid, stringsAsFactors = FALSE)
      resid_agg <- aggregate(Resid ~ Region, data = resid_df, FUN = mean, na.rm = TRUE)
      resid_vec <- resid_agg$Resid[match(rv$region_order, resid_agg$Region)]

      valid_idx <- !is.na(resid_vec)
      na_cnt    <- sum(!valid_idx)

      cat("Moran I Test pada Residual\n")
      cat("Jumlah wilayah valid:", sum(valid_idx), "dari", rv$N_regions, "\n")
      if (na_cnt > 0) cat("WARNING:", na_cnt, "wilayah dengan residual NA.\n")
      cat("\n")

      if (sum(valid_idx) >= 4) {
        listw_sub <- subset(rv$listw, subset = valid_idx, zero.policy = TRUE)
        print(moran.test(resid_vec[valid_idx], listw_sub, zero.policy = TRUE))
      } else {
        cat("Data terlalu sedikit untuk Moran Test.")
      }

    }, error = function(e) {
      cat("ERROR Moran Residual:", e$message, "\n")
    })
  })

  output$plot_qq_resid <- renderPlot({
    req(rv$fit_res)
    resid  <- rv$fit_res$resid
    fitted <- rv$fit_res$fitted

    par(mfrow = c(1, 2))

    # Q-Q Plot
    qqnorm(resid, main = "Q-Q Plot Residual", pch = 19, col = rgb(0, 0, 0.8, 0.5))
    qqline(resid, col = "red", lwd = 2)

    # Residual vs Fitted
    plot(fitted, resid,
      main = "Residual vs Fitted Values",
      xlab = "Fitted Values", ylab = "Residuals",
      pch = 19, col = rgb(0, 0, 0, 0.3))
    abline(h = 0, col = "red", lwd = 2, lty = 2)

    if (length(fitted) > 10) {
      lo     <- loess(resid ~ fitted)
      fs     <- sort(fitted)
      lines(fs, predict(lo, fs), col = "blue", lwd = 2)
    }
  })
}

# =============================================================================
# LAUNCH APP
# =============================================================================
shinyApp(ui, server)
