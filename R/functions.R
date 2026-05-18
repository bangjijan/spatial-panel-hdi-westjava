# =============================================================================
# R/functions.R
# Helper functions untuk Spatial Panel HDI Analysis
#
# Penulis: Muhammad Rafli Azizan
# Departemen Statistika, FSM, Universitas Diponegoro, 2026
# =============================================================================

#' Ekstrak Hasil Estimasi Model SPLM
#'
#' Mengekstrak koefisien, parameter spasial, goodness-of-fit, dan residual
#' dari objek model `spml` (package splm).
#'
#' @param model_fit   Objek hasil `spml()`
#' @param model_type  String: "sar" atau "sem"
#' @param pdata_obj   Objek `pdata.frame` yang digunakan untuk estimasi
#' @param y_name      Nama kolom variabel dependen (string)
#'
#' @return List berisi koefisien beta, parameter spasial, R², AIC, BIC,
#'         LogLik, residual, dan fitted values.
extract_splm_results <- function(model_fit, model_type, pdata_obj, y_name) {

  summ      <- summary(model_fit)
  coefs     <- coef(model_fit)
  is_sar    <- (model_type == "sar")
  coef_table <- summ$CoefTable

  # ---- Ekstrak Parameter Spasial ----
  spatial_val  <- NA
  spatial_se   <- NA
  spatial_pval <- NA

  if (is_sar) {
    # SAR: cari "rho" atau "lambda"
    rho_rows <- grep("^rho$|^lambda$", rownames(coef_table), ignore.case = TRUE)
    if (length(rho_rows) > 0) {
      spatial_val  <- coef_table[rho_rows[1], 1]
      spatial_se   <- coef_table[rho_rows[1], 2]
      spatial_pval <- coef_table[rho_rows[1], 4]
    }
  } else {
    # SEM: cari "lambda" atau "phi"
    lambda_rows <- grep("^lambda$|^phi$", rownames(coef_table), ignore.case = TRUE)
    if (length(lambda_rows) > 0) {
      spatial_val  <- coef_table[lambda_rows[1], 1]
      spatial_se   <- coef_table[lambda_rows[1], 2]
      spatial_pval <- coef_table[lambda_rows[1], 4]
    }
  }

  # ---- Ekstrak Koefisien Beta ----
  exclude_pattern <- "^rho$|^lambda$|^phi$"
  beta_rows <- grep(exclude_pattern, rownames(coef_table),
    ignore.case = TRUE, invert = TRUE)

  if (length(beta_rows) > 0) {
    beta_vals  <- coef_table[beta_rows, 1]
    beta_se    <- coef_table[beta_rows, 2]
    beta_pval  <- coef_table[beta_rows, 4]
    names(beta_vals) <- rownames(coef_table)[beta_rows]
  } else {
    beta_vals  <- numeric(0)
    beta_se    <- numeric(0)
    beta_pval  <- numeric(0)
  }

  # ---- Log-Likelihood & Information Criteria ----
  ll <- tryCatch({
    # Method 1: logLik()
    ll_val <- logLik(model_fit)
    if (!is.null(ll_val) && !is.na(ll_val)) return(as.numeric(ll_val))

    # Method 2: summary$logLik
    if (!is.null(summ$logLik)) {
      ll_s <- as.numeric(summ$logLik)
      if (!is.na(ll_s)) return(ll_s)
    }

    # Method 3: atribut objek
    for (attr_name in c("logLik", "ll", "log.likelihood", "loglik")) {
      ll_attr <- attr(model_fit, attr_name, exact = TRUE)
      if (!is.null(ll_attr)) {
        ll_num <- as.numeric(ll_attr)
        if (!is.na(ll_num)) return(ll_num)
      }
    }

    # Method 4: komponen $logLik
    if (!is.null(model_fit$logLik)) return(as.numeric(model_fit$logLik))

    return(NA)

  }, error = function(e) {
    message("LogLik extraction error: ", e$message)
    return(NA)
  })

  if (!is.na(ll)) {
    k       <- length(coefs)
    n       <- nrow(pdata_obj)
    aic_val <- -2 * ll + 2 * k
    bic_val <- -2 * ll + k * log(n)
  } else {
    aic_val <- NA
    bic_val <- NA
  }

  # ---- Hitung R² (Within dan Overall) ----
  y_vec     <- as.numeric(pdata_obj[[y_name]])
  resid_vec <- as.numeric(residuals(model_fit))

  rss <- sum(resid_vec^2, na.rm = TRUE)

  # Within R² (cocok untuk Fixed Effect Model)
  idx    <- index(pdata_obj)
  id_var <- as.character(idx[[1]])

  y_data       <- data.frame(id = id_var, y = y_vec)
  y_means      <- aggregate(y ~ id, data = y_data, FUN = mean)
  names(y_means) <- c("id", "y_mean")
  y_data       <- merge(y_data, y_means, by = "id")
  within_dev   <- y_data$y - y_data$y_mean
  within_tss   <- sum(within_dev^2, na.rm = TRUE)
  r2_within    <- 1 - (rss / within_tss)

  # Overall R² (untuk referensi)
  overall_tss  <- sum((y_vec - mean(y_vec, na.rm = TRUE))^2, na.rm = TRUE)
  r2_overall   <- 1 - (rss / overall_tss)

  # ---- Return ----
  list(
    beta         = beta_vals,
    beta_se      = beta_se,
    beta_pval    = beta_pval,
    spatial_param = as.numeric(spatial_val),
    spatial_type  = if (is_sar) "Rho — δ (SAR)" else "Lambda (SEM)",
    spatial_se    = as.numeric(spatial_se),
    spatial_pval  = as.numeric(spatial_pval),
    r2_within    = r2_within,
    r2_overall   = r2_overall,
    aic          = aic_val,
    bic          = bic_val,
    loglik       = ll,
    resid        = resid_vec,
    fitted       = y_vec - resid_vec,
    obj          = model_fit
  )
}


#' Hitung Log-Likelihood untuk Model PLM (secara manual)
#'
#' Digunakan karena `logLik()` pada beberapa versi `plm` tidak selalu tersedia.
#' Asumsi: error berdistribusi normal.
#'
#' @param plm_model Objek hasil `plm()`
#' @return Nilai log-likelihood (numeric), atau NA jika gagal.
calculate_plm_loglik <- function(plm_model) {
  tryCatch({
    resid  <- residuals(plm_model)
    n      <- length(resid)
    sigma2 <- sum(resid^2) / n
    ll     <- -0.5 * n * (log(2 * pi) + log(sigma2) + 1)
    return(ll)
  }, error = function(e) {
    message("Error calculating PLM LogLik: ", e$message)
    return(NA)
  })
}
